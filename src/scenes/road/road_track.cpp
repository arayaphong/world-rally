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

std::vector<ObjectDescriptor> load_object_contacts(const wrf_host_v2& host, const char* path, size_t count)
{
    const Bytes bytes = read_course_asset(host, path);
    std::istringstream input(std::string(bytes.begin(), bytes.end()));
    std::vector<ObjectDescriptor> table(count);
    std::string line;
    while (std::getline(input, line)) {
        if (line.empty() || line[0] == '#') continue;
        std::istringstream row(line);
        if (line[0] == 'H') {
            char tag = 0;
            size_t id = 0;
            int sprite_h = 0, sound = 0;
            require(bool(row >> tag >> id >> sprite_h >> sound) && id < count &&
                    sprite_h > 0 && sound >= 0 && sound <= 15,
                    "invalid object height row");
            std::string trailing;
            require(!(row >> trailing), "unexpected trailing token in height row");
            table[id].sprite_height = sprite_h;
            table[id].sound = uint8_t(sound);
            continue;
        }
        size_t id = 0;
        int kind = 0, param = 0, depth = 0, left = 0, top = 0, right = 0, bottom = 0;
        require(bool(row >> id >> kind >> param >> depth >> left >> top >> right >> bottom),
                "invalid object contact row");
        std::string trailing;
        require(!(row >> trailing), "unexpected trailing token in contact row");
        require(id < count && kind >= 0 && kind <= 9 && left <= right,
                "invalid object contact bounds");
        table[id].kind = static_cast<ObjectKind>(kind);
        table[id].param = uint8_t(param);
        table[id].depth = depth;
        table[id].boxes.push_back({left, top, right, bottom});
    }
    return table;
}

std::vector<Obstacle> wall_bounds(const Wall& wall, unsigned id)
{
    // ROAD +0x293d2 builds contact bounds from the same vertices used to draw.
    const auto& [first, second, third, fourth] = wall.v;
    if (first.x == second.x && first.x == third.x && first.x == fourth.x)
        return {{id, first.x - 4, std::min(first.y + 16, 0), third.x + 4, third.y,
                 0, std::abs(first.z - second.z) / 2, ObjectKind::wall}};
    if (first.y == second.y && first.y == third.y && first.y == fourth.y) return {};
    if (first.z == second.z && first.z == third.z && first.z == fourth.z)
        return {{id, first.x, std::min(first.y + 48, 0), third.x, third.y, 0, 4, ObjectKind::wall}};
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

Surface TrackData::surface_by_code(unsigned code) const
{
    unsigned id = code >> 1;
    if (id < surfaces.size()) return surfaces[id];
    if (id == 12) return void_surface();
    return surfaces[1];
}

Surface TrackData::surface_at(const Segment& segment, double lateral) const
{
    return surface_by_code(segment.surface[lateral < -400 ? 0 : lateral > 400 ? 2 : 1]);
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
    course_id = config.id;
    ai = config.ai;
    surfaces = config.surfaces;
    walls.assign(config.walls, config.walls + config.wall_count);
    groups.clear();
    obstacles.clear();
    decks.clear();
    object_descriptors.clear();
    initial_moving.clear();
    rows.clear();
    obstacle_reach = 0;
    sky_width = width;
    skyline_width = width;

    require(setup_load(&host, setup.data()) == 0, "cannot load " WRF_SETUP_PATH);
    steering_view = setup[SETUP_CAMERA];
    dust_enabled = setup[SETUP_DUST] != 0;

    object_descriptors = load_object_contacts(host, config.object_contacts_path, config.object_count);
    std::vector<std::vector<Obstacle>> wall_contacts;
    wall_contacts.reserve(walls.size());
    for (size_t wi = 0; wi < walls.size(); ++wi)
        wall_contacts.push_back(wall_bounds(walls[wi], unsigned(0x1000u + wi)));

    struct GroupMovingSeed { unsigned id; int x, y, z; };
    std::vector<std::vector<GroupMovingSeed>> group_moving;

    auto scenery = read_course_asset(host, config.obj_path);
    size_t start = 0;
    for (;;) {
        std::vector<Object> group;
        std::vector<Obstacle> contacts;
        std::vector<DeckPoint> group_decks;
        std::vector<GroupMovingSeed> moving_seeds;
        while (start + 2 <= scenery.size() && le16(scenery.data() + start) != 0xffff) {
            require(start + 8 <= scenery.size(), "truncated scenery record");
            const auto* p = scenery.data() + start;
            unsigned id = le16(p);
            require(id < config.object_count || (id >= 0x1000 && id - 0x1000 < walls.size()),
                    name + ": unknown scenery object");
            int depth = int16_t(le16(p + 6));
            require(depth >= 0 && depth < section, "invalid scenery depth");
            Object object{id, int16_t(le16(p + 2)) - 400, int16_t(le16(p + 4)), depth};
            if (id < 0x1000) {
                const auto& desc = object_descriptors[id];
                if (desc.kind == ObjectKind::drifting_prop || desc.kind == ObjectKind::breakable_prop) {
                    moving_seeds.push_back({id, object.x, object.y, object.z});
                    start += 8;
                    continue;
                }
                if (desc.kind == ObjectKind::low_launch) object.y += 200;
                group.push_back(object);
                if (desc.kind == ObjectKind::deck) {
                    for (const auto& box : desc.boxes)
                        group_decks.push_back({object.x, object.y, object.z, box.left, box.right});
                } else {
                    const int half = desc.depth / 2;
                    for (const auto& box : desc.boxes) {
                        contacts.push_back({id, object.x + box.left, object.y + box.top,
                                            object.x + box.right, object.y + box.bottom,
                                            object.z - half, object.z + half, desc.kind});
                        obstacle_reach = std::max(obstacle_reach, half);
                    }
                }
            } else {
                group.push_back(object);
                for (const auto& wb : wall_contacts[id - 0x1000]) {
                    const int half = wb.far;
                    contacts.push_back({id, object.x + wb.left, object.y + wb.top,
                                        object.x + wb.right, object.y + wb.bottom,
                                        object.z - half, object.z + half, wb.kind});
                    obstacle_reach = std::max(obstacle_reach, half);
                }
            }
            start += 8;
        }
        groups.push_back(std::move(group));
        obstacles.push_back(std::move(contacts));
        decks.push_back(std::move(group_decks));
        group_moving.push_back(std::move(moving_seeds));
        require(start + 4 <= scenery.size() && groups.size() <= 256, "unterminated object groups");
        start += 2;
        if (le16(scenery.data() + start) == 0xffff) break;
    }

    auto map = read_course_asset(host, config.map_path);
    require(map.size() >= 16, "incomplete course");
    bool terminated = false;
    for (size_t offset = 0; offset + 2 <= map.size(); offset += 14) {
        if (le16(map.data() + offset) == 0xffff) {
            terminated = true;
            break;
        }
        require(offset + 14 <= map.size(), "incomplete course");
        auto* p = map.data() + offset;
        const uint16_t ctrl = le16(p + 12);
        Segment s{le16(p), int16_t(le16(p + 2)), {le16(p + 4), le16(p + 6), le16(p + 8)},
                  int16_t(le16(p + 10)), int16_t(ctrl << 4) >> 4, (ctrl & 0x8000u) != 0};
        require(s.group < groups.size() && *std::max_element(s.surface.begin(), s.surface.end()) < 32,
                name + ": invalid course row");
        const int row_base = int(rows.size()) * section;
        for (const auto& seed : group_moving[s.group]) {
            if (initial_moving.size() < 256) {
                MovingObject mo{};
                mo.id = seed.id;
                mo.lateral = seed.x;
                mo.height = seed.y;
                mo.distance = row_base + seed.z;
                initial_moving.push_back(mo);
            }
        }
        rows.push_back(s);
    }
    require(terminated && !rows.empty(), "incomplete course");
}

}  // namespace road
