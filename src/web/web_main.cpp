#include "indexed_png.h"
#include "course_catalog.h"
#include "module_services.h"
#include "scene_ids.h"
#include "scene_runner.h"
#include "setup_config.h"
#include "touch_layout.h"
#include "web_input.h"
#include "web_world.h"

#include <emscripten.h>
#include <emscripten/bind.h>
#include <emscripten/console.h>
#include <emscripten/val.h>

#include <png.h>

#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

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

TouchLayout touch{web_controls};

// Seven numbers for each part to draw, see drawControls in controls.js.
void draw_controls()
{
    std::vector<int> parts;
    for (const auto& s : touch.sprites())
        parts.insert(parts.end(), {s.control, s.area.x, s.area.y, s.area.width, s.area.height, s.pressed, s.over_picture});
    emscripten::val::module_property("drawControls")(emscripten::val::array(parts));
}

std::unique_ptr<WebWorld> world; // null for the pictures of the DOS game
std::string world_renderer;

struct Game {
    ModuleResources front{front_get_scene()}, selection{selection_get_scene()}, road{road_get_scene()};
    NativeServices services{"/"};
    SceneRunner runner{services, [this](std::string_view name) -> ModuleResources& {
        return name == "road" ? road : name == "selection" ? selection : front;
    }, "front"};
    std::uint32_t scene = UINT32_MAX;
    bool driving = false;

    Game()
    {
        services.set_track_loader(load_track);
        if (world) services.use_world_screen(*world, world_renderer);
    }

    void scene_changed()
    {
        scene = runner.scene_id();
        const auto course = runner.state().course;
        // Fetch the race music while the player looks at the course introduction.
        if (scene == WRF_SCENE_PRERACE && course >= 1 && course <= WRF_COURSE_COUNT)
            load_track(course_tracks[course - 1]);
        emscripten::val::module_property("sceneChanged")(scene);
    }

    // The pause menu and the result use the menu buttons, as on Android.
    void follow_race()
    {
        const bool now_driving = scene == WRF_SCENE_ROAD && !services.race_menu_open();
        if (driving == now_driving) return;
        driving = now_driving;
        std::uint8_t cfg[SETUP_SIZE];
        const bool bound = driving && setup_load(&services.host(), cfg) == 0;
        web_controls.use_bindings(bound ? cfg + SETUP_BINDINGS : nullptr);
        touch.set_driving(driving);
    }
};

std::unique_ptr<Game> game;

void frame()
{
    const double start = emscripten_get_now();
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
        game->follow_race();
        web_play_rumble();
        if (touch.take_changed()) draw_controls();
        if (world) emscripten::val::module_property("frameDone")(emscripten_get_now() - start);
    } catch (const std::exception& error) {
        emscripten_cancel_main_loop();
        emscripten::val::module_property("gameFailed")(std::string(error.what()));
    }
}

// Returns false if the browser cannot use the renderer. The game then starts with the usual one.
bool start(const std::string& renderer, int course)
{
    if (!renderer.empty()) {
        try {
            world = std::make_unique<WebWorld>();
            world_renderer = renderer;
        } catch (const std::exception& error) {
            emscripten_console_warn(error.what());
        }
    }
    web_install_keyboard();
    if (course >= 1 && course <= WRF_COURSE_COUNT) {
        wrf_state_v2 state{};
        state.course = static_cast<std::uint32_t>(course);
        state.lap_limit = course_info[course - 1].lap_limit;
        for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
            const unsigned id = (i + 1) % WRF_RACER_COUNT;
            state.grid[i] = {id, id == 0, id == 0};
        }
        state.driver_name[0] = 'Y';
        state.driver_name[1] = 'O';
        state.driver_name[2] = 'U';
        state.grid_ready = 1;
        game = std::make_unique<Game>();
        game->runner.start_at(WRF_SCENE_ROAD, state);
        load_track(course_tracks[course - 1]);
    }
    emscripten_set_main_loop(frame, 0, false);
    return renderer.empty() || world;
}

void track_ready(unsigned number)
{
    if (game) game->services.track_ready(number);
}

indexed_png sheet{};

void open_sheet(const std::string& bytes)
{
    sheet = {};
    if (!indexed_png_decode(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size(), sheet))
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
    if (!png_image_write_to_file(&image, path.c_str(), 0, sheet.pixels.data() + y * sheet.width + x,
                                 static_cast<png_int_32>(sheet.width), sheet.palette))
        throw std::runtime_error(path + ": " + image.message);
}

} // namespace

EMSCRIPTEN_BINDINGS(world_rally)
{
    emscripten::function("start", +[](const std::string& renderer, int course) { return start(renderer, course); });
    emscripten::function("setAction", +[](int action, bool pressed) { web_controls.set_action(action, pressed); });
    // Sizes and places are in canvas pixels, dp of them to a CSS pixel.
    emscripten::function("setScreen", +[](int width, int height, float dp, int x, int y, int w, int h) {
        touch.set_screen({width, height, 0, 0, 0, 0, dp, {x, y, w, h}});
        draw_controls(); // resizing the canvas has cleared it
    });
    emscripten::function("touchDown", +[](int finger, float x, float y, double time) {
        web_touch_used();
        touch.down(finger, x, y, time);
    });
    emscripten::function("touchMove", +[](int finger, float x, float y, double time) { touch.move(finger, x, y, time); });
    emscripten::function("touchUp", +[](int finger) { touch.up(finger); });
    emscripten::function("releaseTouches", +[] { touch.release_all(); });
    emscripten::function("steering", +[] { return web_controls.steering(); }); // read by the tests
    emscripten::function("releaseKeys", +[] { web_controls.release_keys(); });
    emscripten::function("openSheet", &open_sheet);
    emscripten::function("saveTile", &save_tile);
    emscripten::function("trackReady", &track_ready);
}
