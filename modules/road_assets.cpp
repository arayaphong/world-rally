#include "road.h"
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

Bytes read_asset(const wrf_host_v1& host, const std::string& path)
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

std::vector<Image> indexed_frames(const Bytes& bytes, unsigned count, unsigned base, unsigned header)
{
    require(bytes.size() >= base && count <= (base - 4) / 4, "incomplete MAW directory");
    std::vector<Image> frames;
    for (unsigned i = 0; i < count; ++i)
        frames.push_back(image_at(bytes, size_t(base) + le32(bytes.data() + i * 4 + 4), header));
    return frames;
}

Bytes decode_cod(const wrf_host_v1& host, const char* path, unsigned w, unsigned h, unsigned count)
{
    Bytes data = read_asset(host, path), raster(size_t(w) * h * count);
    require(front_font_decode(data.data(), data.size(), raster.data(), w, h, count) == 1, path);
    return raster;
}
}

const Segment& Course::segment_at(int index) const
{
    int n = int(rows.size());
    return rows[(index % n + n) % n];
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

void Course::load(const wrf_host_v1& host)
{
    auto setup = read_asset(host, "WorldRal/SETUP/SETUP.CFG");
    require(setup.size() == 68, "invalid SETUP.CFG");
    music_volume = setup[10];
    effects_enabled = setup[1] && setup[11];
    std::copy_n(setup.begin() + 13, 6, bindings.begin());
    auto blox = read_asset(host, "wrf/BACK/BLOX00.RAW");
    ground = image_at(blox, 0, 800);
    require(ground.w == 640 && ground.h == 512, "invalid Scotland ground tiles");
    for (size_t i = 0; i < palette.size(); ++i) {
        uint8_t c = blox[32+i];
        palette[i] = (c & 0xfc) | (c >> 6);
    }
    sky = image_at(read_asset(host,"wrf/BACK/SKY00AP2.RAW"), 0, 800);
    skyline = image_at(read_asset(host,"wrf/BACK/SKY00AP1.RAW"), 0, 800);
    body = motion_frames(read_asset(host,"wrf/DATA/CARS.MAW"), true);
    for (int i = 0; i < cars; ++i)
        driver[i] = motion_frames(read_asset(host,"wrf/DATA/HERO"+std::to_string(i)+"A.MAW"), false);
    objects = indexed_frames(read_asset(host,"wrf/OBJS/OBJS00.MAW"), 29, 120, 800);
    textures = indexed_frames(read_asset(host,"wrf/TEXT/TEXT00.MAW"), 20, 408, 72);
    font8 = decode_cod(host, "wrf/DATA/FONT8X82.COD", 8, 8, 99);
    lap_digits = decode_cod(host, "wrf/DATA/FONT8X16.COD", 8, 16, 11);
    speed_digits = decode_cod(host, "wrf/DATA/SPD16X16.COD", 16, 16, 11);
    icons = decode_cod(host, "wrf/DATA/FNT32X32.COD", 32, 32, 22);
    font16 = decode_cod(host, "wrf/DATA/FON16X16.COD", 16, 16, 43);
    outline = decode_cod(host, "wrf/MAP/LEVEL00.COD", 96, 96, 1);

    auto scenery = read_asset(host, "wrf/MAP/LEVEL00.OBJ");
    size_t start = 0;
    for (;;) {
        std::vector<Object> group;
        while (start + 2 <= scenery.size() && le16(scenery.data() + start) != 0xffff) {
            require(start + 8 <= scenery.size(), "truncated scenery record");
            const auto* p = scenery.data() + start;
            unsigned id = le16(p);
            require(id < objects.size() || (id >= 0x1000 && id < 0x1020), "unknown Scotland object");
            int depth = int16_t(le16(p+6));
            require(depth >= 0 && depth < section, "invalid scenery depth");
            group.push_back({id, int16_t(le16(p+2)) - 400, int16_t(le16(p+4)), depth});
            start += 8;
        }
        groups.push_back(std::move(group));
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
