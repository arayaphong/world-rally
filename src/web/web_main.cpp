#include "indexed_png.h"
#include "module_services.h"
#include "scene_ids.h"
#include "scene_runner.h"
#include "setup_config.h"
#include "web_input.h"

#include <emscripten.h>
#include <emscripten/bind.h>
#include <emscripten/val.h>

#include <png.h>

#include <memory>
#include <stdexcept>
#include <string>

extern "C" {
const wrf_scene_v3* front_get_scene(void);
const wrf_scene_v3* selection_get_scene(void);
const wrf_scene_v3* road_get_scene(void);
}

namespace {

constexpr unsigned course_tracks[WRF_COURSE_COUNT] = {
#define WRF_COURSE(symbol, code, objects, textures, music, ...) music,
#include "courses.def"
#undef WRF_COURSE
};

void load_track(unsigned number)
{
    emscripten::val::module_property("loadTrack")(number);
}

struct Game {
    ModuleResources front{front_get_scene()}, selection{selection_get_scene()}, road{road_get_scene()};
    NativeServices services{"/"};
    SceneRunner runner{services, [this](std::string_view name) -> ModuleResources& {
        return name == "road" ? road : name == "selection" ? selection : front;
    }, "front"};
    std::uint32_t scene = UINT32_MAX;

    Game() { services.set_track_loader(load_track); }

    void scene_changed()
    {
        scene = runner.scene_id();
        const bool race = scene == WRF_SCENE_ROAD;
        std::uint8_t cfg[SETUP_SIZE];
        web_controls.use_bindings(race && setup_load(&services.host(), cfg) == 0 ? cfg + SETUP_BINDINGS : nullptr);
        const auto course = runner.state().course;
        // Fetch the race music while the player looks at the course introduction.
        if (scene == WRF_SCENE_PRERACE && course >= 1 && course <= WRF_COURSE_COUNT)
            load_track(course_tracks[course - 1]);
        emscripten::val::module_property("sceneChanged")(scene);
    }
};

std::unique_ptr<Game> game;

void frame()
{
    try {
        if (!game) game = std::make_unique<Game>();
        web_poll_gamepad(gamepad_mode(game->runner.scene_id()));
        game->services.set_steering(web_controls.steering());
        if (!game->runner.step()) {
            // Quit has nowhere to return to in a page, so begin again from the intro.
            game.reset();
            return;
        }
        if (game->scene != game->runner.scene_id()) game->scene_changed();
    } catch (const std::exception& error) {
        emscripten_cancel_main_loop();
        emscripten::val::module_property("gameFailed")(std::string(error.what()));
    }
}

void start()
{
    web_install_keyboard();
    emscripten_set_main_loop(frame, 0, false);
}

void track_ready(unsigned number)
{
    if (game) game->services.track_ready(number);
}

indexed_png sheet{};

void open_sheet(const std::string& bytes)
{
    indexed_png_free(&sheet);
    sheet = {};
    if (!indexed_png_decode(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size(), &sheet))
        throw std::runtime_error("invalid sprite sheet");
}

// Write one image of the open sheet back as the file the scenes read.
void save_tile(unsigned x, unsigned y, unsigned width, unsigned height, const std::string& path)
{
    if (x + width > sheet.width || y + height > sheet.height)
        throw std::runtime_error("image outside its sheet: " + path);
    png_image image{};
    image.version = PNG_IMAGE_VERSION;
    image.width = width;
    image.height = height;
    image.format = PNG_FORMAT_RGB_COLORMAP;
    image.colormap_entries = 256;
    image.flags = PNG_IMAGE_FLAG_FAST;
    if (!png_image_write_to_file(&image, path.c_str(), 0, sheet.pixels + y * sheet.width + x,
                                 static_cast<png_int_32>(sheet.width), sheet.palette))
        throw std::runtime_error(path + ": " + image.message);
}

} // namespace

EMSCRIPTEN_BINDINGS(world_rally)
{
    emscripten::function("start", &start);
    emscripten::function("setAction", +[](int action, bool pressed) { web_controls.set_action(action, pressed); });
    emscripten::function("setSlider", +[](double position) { web_controls.set_slider(position); });
    emscripten::function("steering", +[] { return web_controls.steering(); }); // read by the tests
    emscripten::function("releaseKeys", +[] { web_controls.release_keys(); });
    emscripten::function("openSheet", &open_sheet);
    emscripten::function("saveTile", &save_tile);
    emscripten::function("trackReady", &track_ready);
}
