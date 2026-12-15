#include "road.h"
#include "road_course_config.h"
#include "road_walls.h"
#include "setup_keys.h"
#include "indexed_png.h"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <sstream>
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

Bytes read_asset(const wrf_host_v2& host, const std::string& path)
{
    Bytes result;
    std::array<uint8_t, 65536> chunk;
    for (;;) {
        uint32_t count = 0;
        require(!host.read_resource(host.context, path.c_str(), result.size(), chunk.data(),
                                    chunk.size(), &count), path);
        require(count <= chunk.size() && result.size() + count <= 2 * 1024 * 1024, path);
        result.insert(result.end(), chunk.begin(), chunk.begin() + count);
        if (count == 0) return result;
    }
}

Image load_png(const wrf_host_v2& host, const std::string& path, std::array<uint8_t, 768>* palette = nullptr)
{
    const Bytes bytes = read_asset(host, path);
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

struct ObjectBounds {
    int left, top, right, bottom, half_depth;
    bool bump;
};

std::vector<std::vector<ObjectBounds>> load_object_contacts(const wrf_host_v2& host, const char* path, size_t count)
{
    const Bytes bytes = read_asset(host, path);
    std::istringstream input(std::string(bytes.begin(), bytes.end()));
    std::vector<std::vector<ObjectBounds>> table(count);
    std::string line;
    while (std::getline(input, line)) {
        if (line.empty() || line[0] == '#') continue;
        std::istringstream row(line);
        size_t id = 0;
        int bump = 0, half_depth = 0, left = 0, top = 0, right = 0, bottom = 0;
        require(bool(row >> id >> bump >> half_depth >> left >> top >> right >> bottom),
                "invalid object contact row");
        std::string trailing;
        require(!(row >> trailing), "unexpected trailing token in contact row");
        require(id < count && (bump == 0 || bump == 1) && left <= right && top <= bottom,
                "invalid object contact bounds");
        table[id].push_back({left, top, right, bottom, half_depth, bump != 0});
    }
    return table;
}

std::vector<ObjectBounds> wall_bounds(const Wall& wall)
{
    // ROAD +0x293d2 builds contact bounds from the same vertices used to draw.
    const auto& [first, second, third, fourth] = wall.v;
    if (first.x == second.x && first.x == third.x && first.x == fourth.x)
        return {{first.x - 4, std::min(first.y + 16, 0), third.x + 4, third.y,
                 std::abs(first.z - second.z) / 2, false}};
    if (first.y == second.y && first.y == third.y && first.y == fourth.y) return {};
    if (first.z == second.z && first.z == third.z && first.z == fourth.z)
        return {{first.x, std::min(first.y + 48, 0), third.x, third.y, 4, false}};
    return {};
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
}

const Segment& Course::segment_at(int index) const
{
    int n = int(rows.size());
    return rows[(index % n + n) % n];
}

Surface Course::surface_at(const Segment& segment, double lateral) const
{
    unsigned id = segment.surface[lateral < -400 ? 0 : lateral > 400 ? 2 : 1] / 2;
    return surfaces[id < surfaces.size() ? id : 1];
}

double Course::elevation_at(double position) const
{
    int index = int(std::floor(position / section));
    double fraction = position / section - index;
    return segment_at(index).elevation * (1 - fraction) + segment_at(index+1).elevation * fraction;
}

double Course::heading_at(double position) const
{
    int index = int(std::floor(position / section));
    int a = segment_at(index).heading, b = segment_at(index+1).heading;
    double turn = std::remainder(double(b-a), 11520.0);
    return (a + turn * (position / section - index)) * (6.283185307179586 / 11520.0);
}

void Course::load(const wrf_host_v2& host, const CourseConfig& config)
{
    name = config.name;
    music_track = config.music_track;
    surfaces = config.surfaces;
    walls.assign(config.walls, config.walls + config.wall_count);

    auto setup = read_asset(host, "data/SETUP/SETUP.CFG");
    require(setup.size() == 68, "invalid SETUP.CFG");
    graphics_mode = std::min<unsigned>(setup[59], 3);
    auto sine = read_asset(host, "assets/DATA/SIN512.BIN");
    require(sine.size() == 1280, "invalid road view sine table");
    for (size_t i = 0; i < view_sine.size(); ++i)
        view_sine[i] = int16_t(le16(sine.data() + 2 * i));
    music_volume = setup[10];
    steering_view = setup[60];
    textured = setup[63] != 0;
    dust_enabled = setup[64] != 0;
    effects_enabled = setup[1] && setup[11];
    std::transform(setup.begin() + 13, setup.begin() + 13 + bindings.size(), bindings.begin(), setup_key);
    ground = load_png(host, config.ground_png, &palette);
    require(ground.w == config.ground_w && ground.h == config.ground_h, name + ": invalid ground tiles");
    sky = load_png(host, config.sky_png);
    skyline = load_png(host, config.skyline_png);
    require(sky.w == width && skyline.w == width && sky.h == config.sky_h && skyline.h == config.skyline_h,
            name + ": invalid sky dimensions");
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
    std::vector<std::vector<ObjectBounds>> object_contacts =
        load_object_contacts(host, config.object_contacts_path, objects.size());
    std::vector<std::vector<ObjectBounds>> wall_contacts;
    wall_contacts.reserve(walls.size());
    for (const auto& wall : walls) wall_contacts.push_back(wall_bounds(wall));
    // +0x343d8 retains the preceding object size until its longer dimension shrinks by four.
    object_sizes.clear();
    for (const Image& image : objects) {
        auto& sizes = object_sizes.emplace_back();
        std::array<int, 2> previous{int(image.w), int(image.h)};
        for (int z = 64; z <= 2624; z += 4) {
            const std::array<int, 2> next{std::max(1, int(image.w)*64/z), std::max(1, int(image.h)*64/z)};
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
    if (dust_enabled) {
        load_tyre_sprites(host, "assets/DATA/DUST.png", 176, 51, tyre_sprites[0]);
        load_tyre_sprites(host, "assets/DATA/DUST2.png", 152, 40, tyre_sprites[1]);
    }

    auto scenery = read_asset(host, config.obj_path);
    size_t start = 0;
    for (;;) {
        std::vector<Object> group;
        std::vector<Obstacle> contacts;
        while (start + 2 <= scenery.size() && le16(scenery.data() + start) != 0xffff) {
            require(start + 8 <= scenery.size(), "truncated scenery record");
            const auto* p = scenery.data() + start;
            unsigned id = le16(p);
            require(id < objects.size() || (id >= 0x1000 && id - 0x1000 < walls.size()),
                    name + ": unknown scenery object");
            int depth = int16_t(le16(p+6));
            require(depth >= 0 && depth < section, "invalid scenery depth");
            const Object object{id, int16_t(le16(p+2)) - 400, int16_t(le16(p+4)), depth};
            group.push_back(object);
            const auto& bounds = id < 0x1000 ? object_contacts[id] : wall_contacts[id - 0x1000];
            for (const auto& box : bounds) {
                contacts.push_back({id, object.x + box.left, object.y + box.top,
                                    object.x + box.right, object.y + box.bottom,
                                    object.z - box.half_depth, object.z + box.half_depth, box.bump});
                obstacle_reach = std::max(obstacle_reach, box.half_depth);
            }
            start += 8;
        }
        groups.push_back(std::move(group));
        obstacles.push_back(std::move(contacts));
        require(start + 4 <= scenery.size() && groups.size() <= 256, "unterminated object groups");
        start += 2;
        if (le16(scenery.data() + start) == 0xffff) break;
    }
    auto map = read_asset(host, config.map_path);
    require(map.size() >= 16 && map.size() % 14 == 2 && le16(map.data()+map.size()-2) == 0xffff,
            "incomplete course");
    for (size_t offset = 0; offset + 14 <= map.size(); offset += 14) {
        auto* p = map.data() + offset;
        Segment s{le16(p), int16_t(le16(p+2)), {le16(p+4),le16(p+6),le16(p+8)}, int16_t(le16(p+10))};
        require(s.group < groups.size() && *std::max_element(s.surface.begin(),s.surface.end()) < 16,
                name + ": invalid course row");
        rows.push_back(s);
    }
    minimap_positions = read_asset(host, config.pos_path);
    require(minimap_positions.size() >= rows.size() * 2, "truncated minimap points");
}
}
