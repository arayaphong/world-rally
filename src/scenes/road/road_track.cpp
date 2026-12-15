#include "road.h"
#include "road_course_config.h"
#include "road_walls.h"
#include <algorithm>
#include <cmath>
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

struct ObjectBounds {
    int left, top, right, bottom, half_depth;
    bool bump;
};

std::vector<std::vector<ObjectBounds>> load_object_contacts(const wrf_host_v2& host, const char* path, size_t count)
{
    const Bytes bytes = read_course_asset(host, path);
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
}  // namespace

Bytes read_course_asset(const wrf_host_v2& host, const std::string& path)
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

const Segment& TrackData::segment_at(int index) const
{
    int n = int(rows.size());
    return rows[(index % n + n) % n];
}

Surface TrackData::surface_at(const Segment& segment, double lateral) const
{
    unsigned id = segment.surface[lateral < -400 ? 0 : lateral > 400 ? 2 : 1] / 2;
    return surfaces[id < surfaces.size() ? id : 1];
}

double TrackData::elevation_at(double position) const
{
    int index = int(std::floor(position / section));
    double fraction = position / section - index;
    return segment_at(index).elevation * (1 - fraction) + segment_at(index + 1).elevation * fraction;
}

double TrackData::heading_at(double position) const
{
    int index = int(std::floor(position / section));
    int a = segment_at(index).heading, b = segment_at(index + 1).heading;
    double turn = std::remainder(double(b - a), 11520.0);
    return (a + turn * (position / section - index)) * (6.283185307179586 / 11520.0);
}

void TrackData::load(const wrf_host_v2& host, const CourseConfig& config)
{
    name = config.name;
    surfaces = config.surfaces;
    walls.assign(config.walls, config.walls + config.wall_count);
    groups.clear();
    obstacles.clear();
    rows.clear();
    obstacle_reach = 0;
    sky_width = width;
    skyline_width = width;

    auto setup = read_course_asset(host, "data/SETUP/SETUP.CFG");
    require(setup.size() == 68, "invalid SETUP.CFG");
    steering_view = setup[60];
    dust_enabled = setup[64] != 0;

    std::vector<std::vector<ObjectBounds>> object_contacts =
        load_object_contacts(host, config.object_contacts_path, config.object_count);
    std::vector<std::vector<ObjectBounds>> wall_contacts;
    wall_contacts.reserve(walls.size());
    for (const auto& wall : walls) wall_contacts.push_back(wall_bounds(wall));

    auto scenery = read_course_asset(host, config.obj_path);
    size_t start = 0;
    for (;;) {
        std::vector<Object> group;
        std::vector<Obstacle> contacts;
        while (start + 2 <= scenery.size() && le16(scenery.data() + start) != 0xffff) {
            require(start + 8 <= scenery.size(), "truncated scenery record");
            const auto* p = scenery.data() + start;
            unsigned id = le16(p);
            require(id < config.object_count || (id >= 0x1000 && id - 0x1000 < walls.size()),
                    name + ": unknown scenery object");
            int depth = int16_t(le16(p + 6));
            require(depth >= 0 && depth < section, "invalid scenery depth");
            const Object object{id, int16_t(le16(p + 2)) - 400, int16_t(le16(p + 4)), depth};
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

    auto map = read_course_asset(host, config.map_path);
    require(map.size() >= 16 && map.size() % 14 == 2 && le16(map.data() + map.size() - 2) == 0xffff,
            "incomplete course");
    for (size_t offset = 0; offset + 14 <= map.size(); offset += 14) {
        auto* p = map.data() + offset;
        Segment s{le16(p), int16_t(le16(p + 2)), {le16(p + 4), le16(p + 6), le16(p + 8)}, int16_t(le16(p + 10))};
        require(s.group < groups.size() && *std::max_element(s.surface.begin(), s.surface.end()) < 16,
                name + ": invalid course row");
        rows.push_back(s);
    }
}

}  // namespace road
