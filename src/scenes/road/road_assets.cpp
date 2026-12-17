#include "road_render.h"
#include "road_course_config.h"
#include "setup_keys.h"
#include "indexed_png.h"
#include <algorithm>
#include <cstdio>
#include <stdexcept>
#include <string>

namespace road {
namespace {
using Bytes = std::vector<uint8_t>;
uint16_t le16(const uint8_t* p) { return uint16_t(p[0] | unsigned(p[1]) << 8); }

void require(bool condition, const std::string& why)
{
    if (!condition) throw std::runtime_error(why);
}

Image load_png(const wrf_host_v2& host, const std::string& path, std::array<uint8_t, 768>* palette = nullptr)
{
    const Bytes bytes = read_course_asset(host, path);
    indexed_png png{};
    require(indexed_png_decode(bytes.data(), bytes.size(), &png), "invalid indexed PNG " + path);
    struct Guard {
        indexed_png& ref;
        ~Guard() { indexed_png_free(&ref); }
    } guard{png};
    if (palette) {
        for (size_t i = 0; i < palette->size(); ++i) {
            uint8_t c = png.palette[i];
            (*palette)[i] = (c & 0xfc) | (c >> 6);
        }
    }
    return {png.width, png.height, Bytes(png.pixels, png.pixels + png.pixel_count)};
}

std::vector<Image> load_frames(const wrf_host_v2& host, const std::string& prefix, unsigned count)
{
    std::vector<Image> frames;
    frames.reserve(count);
    for (unsigned i = 0; i < count; ++i) {
        char suffix[16];
        std::snprintf(suffix, sizeof(suffix), "%02u.png", i);
        frames.push_back(load_png(host, prefix + suffix));
    }
    return frames;
}

Bytes load_strip(const wrf_host_v2& host, const char* path, unsigned w, unsigned h, unsigned count)
{
    Image image = load_png(host, path);
    require(image.w == w && image.h == h * count, path);
    return image.pixels;
}

void load_tyre_sprites(const wrf_host_v2& host, const char* path, unsigned w, unsigned h,
                       std::array<Image, 18>& frames)
{
    auto raster = load_strip(host, path, w, h, frames.size());
    auto start = raster.begin();
    for (auto& frame : frames) {
        auto end = start + w * h;
        frame = {w, h, Bytes(start, end)};
        start = end;
    }
}
}  // namespace

void CourseAssets::load(const wrf_host_v2& host, const CourseConfig& config, const TrackData& track)
{
    music_track = config.music_track;

    auto setup = read_course_asset(host, "data/SETUP/SETUP.CFG");
    require(setup.size() == 68, "invalid SETUP.CFG");
    graphics_mode = std::min<unsigned>(setup[59], 3);
    music_volume = setup[10];
    textured = setup[63] != 0;
    effects_enabled = setup[1] && setup[11];
    std::copy_n(setup.begin() + 13, binding_bytes.size(), binding_bytes.begin());
    std::transform(setup.begin() + 13, setup.begin() + 13 + bindings.size(), bindings.begin(), setup_key);

    auto sine = read_course_asset(host, "assets/DATA/SIN512.BIN");
    require(sine.size() == 1280, "invalid road view sine table");
    for (size_t i = 0; i < view_sine.size(); ++i)
        view_sine[i] = int16_t(le16(sine.data() + 2 * i));

    ground = load_png(host, config.ground_png, &palette);
    require(ground.w == config.ground_w && ground.h == config.ground_h, track.name + ": invalid ground tiles");
    sky = load_png(host, config.sky_png);
    skyline = load_png(host, config.skyline_png);
    require(sky.w == track.sky_width && skyline.w == track.skyline_width &&
            sky.h == config.sky_h && skyline.h == config.skyline_h,
            track.name + ": invalid sky dimensions");

    body = load_frames(host, "assets/DATA/CARS/base/", 27);
    for (unsigned tyre = 0; tyre < 2; ++tyre) {
        body_with_tyres[tyre] = load_frames(host, "assets/DATA/CARS/tyres" + std::to_string(tyre) + "/", 27);
        for (unsigned phase = 0; phase < 2; ++phase) {
            unsigned variant = 2 * tyre + phase;
            body_with_engine[variant] = load_frames(host, "assets/DATA/CARS/engine" + std::to_string(variant) + "/", 27);
        }
    }
    for (int i = 0; i < cars; ++i)
        driver[i] = load_frames(host, "assets/DATA/HERO" + std::to_string(i) + "/", 27);
    objects = load_frames(host, config.objects_prefix, config.object_count);
    require(objects.size() == config.object_count, track.name + ": unexpected object count");
    // +0x343d8 retains the preceding object size until its longer dimension shrinks by four.
    object_sizes.clear();
    for (const Image& image : objects) {
        auto& sizes = object_sizes.emplace_back();
        std::array<int, 2> previous{int(image.w), int(image.h)};
        for (int z = 64; z <= 2624; z += 4) {
            const std::array<int, 2> next{std::max(1, int(image.w) * 64 / z), std::max(1, int(image.h) * 64 / z)};
            int axis = next[0] >= next[1] ? 0 : 1;
            if (previous[axis] - next[axis] >= 4) previous = next;
            sizes.push_back(previous);
        }
    }
    textures = load_frames(host, config.textures_prefix, config.texture_count);
    font8 = load_strip(host, "assets/DATA/FONT8X82.png", 8, 8, 99);
    lap_digits = load_strip(host, "assets/DATA/FONT8X16.png", 8, 16, 11);
    speed_digits = load_strip(host, "assets/DATA/SPD16X16.png", 16, 16, 11);
    icons = load_strip(host, "assets/DATA/FNT32X32.png", 32, 32, 22);
    font16 = load_strip(host, "assets/DATA/FON16X16.png", 16, 16, 43);
    outline = load_strip(host, config.minimap_png, 96, 96, 1);
    impact_sprites = load_strip(host, "assets/DATA/IMPACT1.png", CarImpact::size, CarImpact::size, CarImpact::frames);
    for (int f = 0; f < CarImpact::frames; ++f) {
        const size_t span = size_t(CarImpact::size * CarImpact::size);
        const auto start = impact_sprites.begin() + ptrdiff_t(size_t(f) * span);
        impact_frames[size_t(f)] = {unsigned(CarImpact::size), unsigned(CarImpact::size), Bytes(start, start + ptrdiff_t(span))};
    }
    if (track.dust_enabled) {
        load_tyre_sprites(host, "assets/DATA/DUST.png", 176, 51, tyre_sprites[0]);
        load_tyre_sprites(host, "assets/DATA/DUST2.png", 152, 40, tyre_sprites[1]);
    }
    minimap_positions = read_course_asset(host, config.pos_path);
    require(minimap_positions.size() >= track.rows.size() * 2, "truncated minimap points");
}

}  // namespace road
