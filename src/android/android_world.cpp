#include "android_world.h"

#include <cstddef>
#include <utility>
#include <vector>

namespace {
struct ModelCache {
    std::vector<wrf_world_vertex> triangles;
    std::vector<wrf_world_line> lines;
    std::vector<std::uint8_t> ground, things;
    wrf_world_textures textures{};
    bool loaded = false;
};
ModelCache cache;
}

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
    const auto keep = [](std::vector<std::uint8_t>& kept, const std::uint8_t*& pixels, std::size_t count) {
        kept.assign(pixels, pixels + (pixels ? count : 0));
        if (pixels) pixels = kept.data();
    };
    keep(cache.ground, cache.textures.ground, std::size_t{cache.textures.ground_width} * cache.textures.ground_height * cache.textures.ground_count * cache.textures.ground_shades * 4);
    keep(cache.things, cache.textures.things, std::size_t{cache.textures.things_width} * cache.textures.things_height * 4);
    cache.loaded = true;
    upload();
}

void AndroidWorld::upload()
{
    world.load({cache.triangles.data(), static_cast<std::uint32_t>(cache.triangles.size()), cache.lines.data(), static_cast<std::uint32_t>(cache.lines.size())}, cache.textures);
}

void AndroidWorld::draw(const wrf_world_picture& picture)
{
    const auto [width, height] = surface_size();
    android_world_clear_color = picture.see_through;
    world.draw(picture, width, height);
    android_world_frame = true;
}
