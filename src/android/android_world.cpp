#include "android_world.h"

#include "touch_layout.h"

#include <cstddef>
#include <utility>
#include <vector>

namespace {

constexpr std::size_t rgba_bytes = 4;

struct ModelCache {
    std::vector<wrf_world_vertex> triangles;
    std::vector<wrf_world_line> lines;
    std::vector<std::uint8_t> ground, things;
    wrf_world_textures textures{};
    bool loaded = false;
};

ModelCache cache;

} // namespace

bool android_world_frame = false;
int android_world_clear_color = -1;

AndroidWorld::AndroidWorld(std::function<std::pair<int, int>()> size) : surface_size(std::move(size))
{
    if (cache.loaded) upload();
}

AndroidWorld::~AndroidWorld() = default;

void AndroidWorld::load(const wrf_world_model& model, const wrf_world_textures& pictures)
{
    cache.triangles.assign(model.triangles, model.triangles + model.triangle_vertex_count);
    cache.lines.assign(model.lines, model.lines + model.line_count);
    cache.textures = pictures;
    const auto keep = [](std::vector<std::uint8_t>& kept, const std::uint8_t*& pixels, std::size_t bytes) {
        kept.assign(pixels, pixels + (pixels ? bytes : 0));
        if (pixels) pixels = kept.data();
    };
    const std::size_t ground_pixels = std::size_t{cache.textures.ground_width} * cache.textures.ground_height *
                                      cache.textures.ground_count * cache.textures.ground_shades;
    keep(cache.ground, cache.textures.ground, ground_pixels * rgba_bytes);
    keep(cache.things, cache.textures.things,
         std::size_t{cache.textures.things_width} * cache.textures.things_height * rgba_bytes);
    cache.loaded = true;
    upload();
}

void AndroidWorld::upload()
{
    const wrf_world_model model{cache.triangles.data(), static_cast<std::uint32_t>(cache.triangles.size()),
                               cache.lines.data(), static_cast<std::uint32_t>(cache.lines.size())};
    world.load(model, cache.textures);
}

void AndroidWorld::draw(const wrf_world_picture& picture)
{
    last_picture = picture;
    has_last_picture = true;
    draw_saved();
}

void AndroidWorld::draw_saved()
{
    if (!has_last_picture) return;
    const wrf_world_picture& picture = last_picture;
    const auto [width, height] = surface_size();
    const auto shown = picture_area(width, height);
    const int bottom = height - shown.y - shown.height;
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    glDisable(GL_SCISSOR_TEST);
    glClearColor(0, 0, 0, 1);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glEnable(GL_SCISSOR_TEST);
    glScissor(shown.x, bottom, shown.width, shown.height);
    android_world_clear_color = picture.see_through;
    world.draw(picture, shown.width, shown.height, shown.x, bottom);
    glDisable(GL_SCISSOR_TEST);
    android_world_frame = true;
}
