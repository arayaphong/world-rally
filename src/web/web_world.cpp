#include "web_world.h"

#include <emscripten/console.h>
#include <emscripten/html5.h>
#include <emscripten/val.h>

#include <algorithm>
#include <array>
#include <stdexcept>
#include <string_view>
#include <utility>

namespace {

constexpr const char *canvas = "#world", *screen = "#screen";
int see_through = -1;

// Whether the browser has no graphics card for this and draws by itself, if it tells.
bool is_software(int context)
{
    constexpr GLenum unmasked_renderer = 0x9246; // from WEBGL_debug_renderer_info
    if (!emscripten_webgl_enable_extension(context, "WEBGL_debug_renderer_info")) return false;
    const auto* text = reinterpret_cast<const char*>(glGetString(unmasked_renderer));
    const std::string_view name = text ? text : "";
    return std::ranges::any_of(std::array{"SwiftShader", "llvmpipe", "Basic Render"}, [&](const char* program) { return name.contains(program); });
}

} // namespace

int web_take_see_through() { return std::exchange(see_through, -1); }

WebWorld::WebWorld()
{
    EmscriptenWebGLContextAttributes wanted;
    emscripten_webgl_init_context_attributes(&wanted);
    wanted.majorVersion = 2;
    wanted.alpha = false;
    wanted.depth = true;
    wanted.antialias = true;
    wanted.powerPreference = EM_WEBGL_POWER_PREFERENCE_HIGH_PERFORMANCE;
    context = static_cast<int>(emscripten_webgl_create_context(canvas, &wanted));
    if (context <= 0) throw std::runtime_error("the browser has no WebGL 2");
    emscripten_webgl_make_context_current(context);
    try {
        world.emplace(is_software(context));
    } catch (...) {
        emscripten_webgl_destroy_context(context);
        throw;
    }
    emscripten_set_webglcontextlost_callback(canvas, this, false, lost);
    emscripten_set_webglcontextrestored_callback(canvas, this, false, restored);
}

WebWorld::~WebWorld()
{
    emscripten_set_webglcontextlost_callback(canvas, nullptr, false, nullptr);
    emscripten_set_webglcontextrestored_callback(canvas, nullptr, false, nullptr);
    emscripten_webgl_make_context_current(context);
    world.reset();
    emscripten_webgl_destroy_context(context);
}

void WebWorld::load(const wrf_world_model& model, const wrf_world_textures& pictures)
{
    triangles.assign(model.triangles, model.triangles + model.triangle_vertex_count);
    lines.assign(model.lines, model.lines + model.line_count);
    textures = pictures;
    const auto keep = [](std::vector<std::uint8_t>& kept, const std::uint8_t*& pixels, std::size_t count) {
        kept.assign(pixels, pixels + (pixels ? count * 4 : 0));
        if (pixels) pixels = kept.data();
    };
    keep(ground, textures.ground, std::size_t{textures.ground_width} * textures.ground_height * textures.ground_count * textures.ground_shades);
    keep(things, textures.things, std::size_t{textures.things_width} * textures.things_height);
    load_kept();
}

void WebWorld::load_kept()
{
    if (!world) return;
    emscripten_webgl_make_context_current(context);
    world->load({triangles.data(), static_cast<std::uint32_t>(triangles.size()), lines.data(), static_cast<std::uint32_t>(lines.size())}, textures);
}

bool WebWorld::lost(int, const void*, void* self)
{
    static_cast<WebWorld*>(self)->world.reset();
    return true; // ask for it back
}

bool WebWorld::restored(int, const void*, void* self)
{
    auto& that = *static_cast<WebWorld*>(self);
    try {
        emscripten_webgl_make_context_current(that.context);
        that.world.emplace(is_software(that.context));
        that.load_kept();
    } catch (const std::exception& error) {
        that.world.reset();
        emscripten_console_error(error.what());
    }
    return true;
}

void WebWorld::draw(const wrf_world_picture& picture)
{
    see_through = picture.see_through;
    if (!world) return; // the canvas keeps its last picture, or is black, until the card comes back
    // As sharp as the canvas that the player sees.
    int width = 0, height = 0, old_width = 0, old_height = 0;
    emscripten_get_canvas_element_size(screen, &width, &height);
    emscripten_get_canvas_element_size(canvas, &old_width, &old_height);
    if (width != old_width || height != old_height) emscripten_set_canvas_element_size(canvas, width, height);
    emscripten_webgl_make_context_current(context);
    const auto time_card = emscripten::val::module_property("timeCard");
    time_card(true);
    world->draw(picture, width, height);
    time_card(false);
}
