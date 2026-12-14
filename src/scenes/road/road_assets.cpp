#include "road.h"
#include "road_walls.h"
#include "setup_keys.h"
extern "C" {
#include "front_font.h"
}
#include <algorithm>
#include <cmath>
#include <cstring>
#include <stdexcept>
#include <string>

namespace scotland {
namespace {
using Bytes = std::vector<uint8_t>;
uint16_t le16(const uint8_t* p) { return uint16_t(p[0] | unsigned(p[1]) << 8); }
uint16_t be16(const uint8_t* p) { return uint16_t(p[1] | unsigned(p[0]) << 8); }
uint32_t le32(const uint8_t* p) { return le16(p) | uint32_t(le16(p + 2)) << 16; }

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

Image image_at(const Bytes& bytes, size_t offset, unsigned header)
{
    size_t dim = header == 4 ? 0 : 8;
    require(offset <= bytes.size() && bytes.size() - offset >= header, "incomplete sprite header");
    if (header != 4)
        require(std::memcmp(bytes.data() + offset, "mhwanh", 6) == 0, "invalid indexed image signature");
    unsigned w = be16(bytes.data() + offset + dim), h = be16(bytes.data() + offset + dim + 2);
    size_t length = size_t(w) * h;
    require(w && h && length <= bytes.size() - offset - header, "truncated indexed pixels");
    auto start = bytes.begin() + offset + header;
    return {w, h, Bytes(start, start + length)};
}

std::vector<Image> motion_frames(const Bytes& bytes, bool is_body)
{
    std::vector<Image> frames;
    size_t offset = 0;
    while (offset < bytes.size()) {
        frames.push_back(image_at(bytes, offset, is_body ? 12 : 4));
        const Image& image = frames.back();
        offset += image.pixels.size() + (is_body ? 12 + 6 * image.h : 4);
    }
    require(offset == bytes.size() && frames.size() == 27, "expected 27 complete car poses");
    return frames;
}

// TYRES.OFF and ENGINES.OFF describe rectangles in each body pose, with two
// consecutive animation phases per rectangle in the .256 file (LE +0x437a9).
void apply_body_details(std::vector<Image>& frames, const Bytes& directory, const Bytes& pixels,
                        unsigned parts, unsigned phase)
{
    const size_t record_size = 4 + parts * 8;
    require(directory.size() == frames.size() * record_size, "invalid car detail directory");
    for (size_t i = 0; i < frames.size(); ++i) {
        auto& frame = frames[i];
        const uint8_t* record = directory.data() + i * record_size;
        size_t offset = le32(record);
        for (unsigned part = 0; part < parts; ++part) {
            const uint8_t* rect = record + 4 + part * 8;
            if (le32(rect) == UINT32_MAX) continue;
            unsigned x = le16(rect), y = le16(rect+2), w = le16(rect+4), h = le16(rect+6);
            size_t area = size_t(w)*h;
            require(x+w <= frame.w && y+h <= frame.h && offset <= pixels.size() &&
                    area <= (pixels.size()-offset)/2, "invalid car detail rectangle");
            for (unsigned dy = 0; dy < h; ++dy) {
                for (unsigned dx = 0; dx < w; ++dx) {
                    uint8_t& pixel = frame.pixels[(y+dy)*frame.w+x+dx];
                    // The original body span table defines the silhouette even after this patch.
                    if (pixel) pixel = uint8_t(pixels[offset+phase*area+dy*w+dx]+32);
                }
            }
            offset += 2*area;
        }
    }
}

std::vector<Image> indexed_frames(const Bytes& bytes, unsigned count, unsigned base, unsigned header)
{
    require(bytes.size() >= base && count <= (base - 4) / 4, "incomplete MAW directory");
    std::vector<Image> frames;
    for (unsigned i = 0; i < count; ++i)
        frames.push_back(image_at(bytes, size_t(base) + le32(bytes.data() + i * 4 + 4), header));
    return frames;
}

struct ObjectBounds {
    int left, top, right, bottom, half_depth;
    bool bump;
};

std::vector<ObjectBounds> object_bounds(const Bytes& bytes, unsigned id)
{
    // Indexed MAW sprite header: TANG, then a little-endian contact descriptor.
    // ROAD +0x4cde9 copies it into the table consulted by the race.
    size_t offset = 120 + size_t(le32(bytes.data() + id * 4 + 4));
    require(offset <= bytes.size() && bytes.size() - offset >= 72 &&
            std::memcmp(bytes.data() + offset + 32, "TANG", 4) == 0,
            "missing Scotland object contact descriptor");
    const auto* descriptor = bytes.data() + offset + 36;
    unsigned kind = le16(descriptor) >> 12;
    if (kind > 2) return {};

    int half_depth = le16(descriptor + 2) / 2;
    std::vector<ObjectBounds> bounds;
    for (const auto* box = descriptor + 4; box != descriptor + 36; box += 8) {
        int left = int16_t(le16(box)), top = int16_t(le16(box + 2));
        if (left == INT16_MIN && top == INT16_MIN) break;
        int right = int16_t(le16(box + 4)), bottom = int16_t(le16(box + 6));
        require(left <= right && top <= bottom, "invalid Scotland object contact bounds");
        bounds.push_back({left, top, right, bottom, half_depth, kind == 2});
    }
    return bounds;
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

Bytes decode_cod(const wrf_host_v2& host, const char* path, unsigned w, unsigned h, unsigned count)
{
    Bytes data = read_asset(host, path), raster(size_t(w) * h * count);
    require(front_font_decode(data.data(), data.size(), raster.data(), w, h, count) == 1, path);
    return raster;
}

void load_tyre_sprites(const wrf_host_v2& host, const char* path, unsigned w, unsigned h,
                       std::array<Image, 18>& frames)
{
    auto raster = decode_cod(host, path, w, h, frames.size());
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

Surface Segment::surface_at(double lateral) const
{
    unsigned id = surface[lateral < -400 ? 0 : lateral > 400 ? 2 : 1] / 2;
    // ROAD +0x59473 loads the Scotland table at +0x4d436 into the working table.
    if (id == 0) return {.625, TyreSpray::dust, 0};
    if (id == 6) return {.6875, TyreSpray::water, 14};
    if (id == 7) return {1., TyreSpray::water, 0};
    return {1., TyreSpray::dust, 0};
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

void Course::load(const wrf_host_v2& host)
{
    auto setup = read_asset(host, "WorldRal/SETUP/SETUP.CFG");
    require(setup.size() == 68, "invalid SETUP.CFG");
    graphics_mode = std::min<unsigned>(setup[59], 3);
    auto sine = read_asset(host, "wrf/DATA/SIN512.BIN");
    require(sine.size() == 1280, "invalid road view sine table");
    for (size_t i = 0; i < view_sine.size(); ++i)
        view_sine[i] = int16_t(le16(sine.data() + 2 * i));
    music_volume = setup[10];
    steering_view = setup[60];
    textured = setup[63] != 0;
    dust_enabled = setup[64] != 0;
    effects_enabled = setup[1] && setup[11];
    std::transform(setup.begin() + 13, setup.begin() + 13 + bindings.size(), bindings.begin(), setup_key);
    auto blox = read_asset(host, "wrf/BACK/BLOX00.RAW");
    ground = image_at(blox, 0, 800);
    require(ground.w == 640 && ground.h == 512, "invalid Scotland ground tiles");
    for (size_t i = 0; i < palette.size(); ++i) {
        uint8_t c = blox[32+i];
        palette[i] = (c & 0xfc) | (c >> 6);
    }
    auto sky_file = read_asset(host,"wrf/BACK/SKY00AP2.RAW");
    sky = image_at(sky_file, 0, 800);
    std::copy_n(sky_file.begin(), sky_header.size(), sky_header.begin());
    skyline = image_at(read_asset(host,"wrf/BACK/SKY00AP1.RAW"), 0, 800);
    require(sky.w == width && skyline.w == width && sky.h == 100 && skyline.h == 100,
            "invalid Scotland sky dimensions");
    body = motion_frames(read_asset(host,"wrf/DATA/CARS.MAW"), true);
    const Bytes tyres = read_asset(host, "wrf/DATA/TYRES.256");
    const Bytes tyre_parts = read_asset(host, "wrf/DATA/TYRES.OFF");
    const Bytes engines = read_asset(host, "wrf/DATA/ENGINES.256");
    const Bytes engine_parts = read_asset(host, "wrf/DATA/ENGINES.OFF");
    for (unsigned tyre = 0; tyre < 2; ++tyre) {
        auto& rolling = body_with_tyres[tyre];
        rolling = body;
        apply_body_details(rolling, tyre_parts, tyres, 4, tyre);
        for (unsigned phase = 0; phase < 2; ++phase) {
            auto& close = body_with_engine[2*tyre+phase];
            close = rolling;
            apply_body_details(close, engine_parts, engines, 1, phase);
        }
    }
    for (int i = 0; i < cars; ++i)
        driver[i] = motion_frames(read_asset(host,"wrf/DATA/HERO"+std::to_string(i)+"A.MAW"), false);
    const auto object_data = read_asset(host,"wrf/OBJS/OBJS00.MAW");
    objects = indexed_frames(object_data, 29, 120, 800);
    std::vector<std::vector<ObjectBounds>> object_contacts, wall_contacts;
    for (unsigned id = 0; id < objects.size(); ++id)
        object_contacts.push_back(object_bounds(object_data, id));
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
    textures = indexed_frames(read_asset(host,"wrf/TEXT/TEXT00.MAW"), 20, 408, 72);
    font8 = decode_cod(host, "wrf/DATA/FONT8X82.COD", 8, 8, 99);
    lap_digits = decode_cod(host, "wrf/DATA/FONT8X16.COD", 8, 16, 11);
    speed_digits = decode_cod(host, "wrf/DATA/SPD16X16.COD", 16, 16, 11);
    icons = decode_cod(host, "wrf/DATA/FNT32X32.COD", 32, 32, 22);
    font16 = decode_cod(host, "wrf/DATA/FON16X16.COD", 16, 16, 43);
    outline = decode_cod(host, "wrf/MAP/LEVEL00.COD", 96, 96, 1);
    impact_sprites = decode_cod(host, "wrf/DATA/IMPACT1.COD", CarImpact::size, CarImpact::size, CarImpact::frames);
    if (dust_enabled) {
        load_tyre_sprites(host, "wrf/DATA/DUST.COD", 176, 51, tyre_sprites[0]);
        load_tyre_sprites(host, "wrf/DATA/DUST2.COD", 152, 40, tyre_sprites[1]);
    }

    auto scenery = read_asset(host, "wrf/MAP/LEVEL00.OBJ");
    size_t start = 0;
    for (;;) {
        std::vector<Object> group;
        std::vector<Obstacle> contacts;
        while (start + 2 <= scenery.size() && le16(scenery.data() + start) != 0xffff) {
            require(start + 8 <= scenery.size(), "truncated scenery record");
            const auto* p = scenery.data() + start;
            unsigned id = le16(p);
            require(id < objects.size() || (id >= 0x1000 && id < 0x1020), "unknown Scotland object");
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
    auto map = read_asset(host, "wrf/MAP/LEVEL00.MAP");
    require(map.size() >= 16 && map.size() % 14 == 2 && le16(map.data()+map.size()-2) == 0xffff,
            "incomplete course");
    for (size_t offset = 0; offset + 14 <= map.size(); offset += 14) {
        auto* p = map.data() + offset;
        Segment s{le16(p), int16_t(le16(p+2)), {le16(p+4),le16(p+6),le16(p+8)}, int16_t(le16(p+10))};
        require(s.group < groups.size() && *std::max_element(s.surface.begin(),s.surface.end()) < 16,
                "invalid Scotland course row");
        rows.push_back(s);
    }
    minimap_positions = read_asset(host, "wrf/MAP/LEVEL00.POS");
    require(minimap_positions.size() >= rows.size() * 2, "truncated minimap points");
}
}
