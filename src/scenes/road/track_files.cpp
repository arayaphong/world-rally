#include "track_files.h"
#include "json_reader.h"
#include "road_course_config.h"
#include "setup.h"
#include <algorithm>
#include <array>
#include <charconv>
#include <cstdlib>
#include <format>
#include <limits>
#include <new>
#include <optional>
#include <ranges>
#include <stdexcept>
#include <string>
#include <system_error>
#include <utility>

namespace road {
namespace {
constexpr std::size_t max_groups = 256, max_props = 256;
constexpr int surface_codes = 32, longest_line = 2048;

void require(bool condition, const char* problem)
{
    if (!condition) throw std::runtime_error(problem);
}

// Read a file and name it in the error if it is damaged.
template <class Parse>
auto parse_file(const wrf::Host& host, const std::string& path, Parse parse)
{
    const wrf::Bytes file = host.read(path);
    try {
        return parse(std::string_view(reinterpret_cast<const char*>(file.data()), file.size()));
    } catch (const std::bad_alloc&) {
        throw;
    } catch (const std::exception& error) {
        throw std::runtime_error(std::format("{}: {}", path, error.what()));
    }
}

// The line must hold this many whole numbers and nothing else.
template <std::size_t Count>
std::array<int, Count> parse_numbers(std::string_view line)
{
    constexpr std::string_view blank = " \t\r\v\f";
    const auto skip_blanks = [&] { line.remove_prefix(std::min(line.find_first_not_of(blank), line.size())); };
    std::array<int, Count> numbers{};
    for (int& number : numbers) {
        skip_blanks();
        const auto [rest, error] = std::from_chars(line.data(), line.data() + line.size(), number);
        require(error == std::errc{}, "a line lacks a number");
        line.remove_prefix(static_cast<std::size_t>(rest - line.data()));
    }
    skip_blanks();
    require(line.empty(), "a line goes on after its last number");
    return numbers;
}

template <class Table>
auto& element(Table& table, int id)
{
    require(id >= 0 && std::cmp_less(id, table.size()), "a line names an object that the course lacks");
    return table[static_cast<std::size_t>(id)];
}

// The space around the origin of a wall in which it stops a car. ROAD +0x293d2 builds it from the corners
// that it draws. A sloped or flat wall stops nothing.
std::optional<Obstacle> wall_bounds(const Wall& wall, unsigned id)
{
    const auto& [first, second, third, fourth] = wall.v;
    const auto same = [&](int Vertex::*axis) {
        return first.*axis == second.*axis && first.*axis == third.*axis && first.*axis == fourth.*axis;
    };
    if (same(&Vertex::x)) {
        const int half = std::abs(first.z - second.z) / 2;
        return Obstacle{id, first.x - 4, std::min(first.y + 16, 0), third.x + 4, third.y, -half, half, ObjectKind::wall};
    }
    if (!same(&Vertex::y) && same(&Vertex::z))
        return Obstacle{id, first.x, std::min(first.y + 48, 0), third.x, third.y, -4, 4, ObjectKind::wall};
    return std::nullopt;
}

Obstacle moved(Obstacle bounds, const Object& object)
{
    bounds.left += object.x, bounds.right += object.x;
    bounds.top += object.y, bounds.bottom += object.y;
    bounds.near += object.z, bounds.far += object.z;
    return bounds;
}

// Collects the objects of one group after the other.
class SceneryBuilder {
public:
    SceneryBuilder(std::span<const ObjectDescriptor> table, std::span<const Wall> walls) : table_(table), walls_(walls) {}

    std::size_t groups() const { return scenery_.objects.size(); }
    void begin_group()
    {
        scenery_.objects.emplace_back();
        scenery_.props.emplace_back();
        scenery_.obstacles.emplace_back();
        scenery_.decks.emplace_back();
    }

    void add(Object object)
    {
        if (object.id < table_.size()) {
            add_sprite(object, table_[object.id]);
        } else {
            scenery_.objects.back().push_back(object);
            const auto bounds = wall_bounds(walls_[object.id - first_wall_id], object.id);
            if (bounds) add_obstacle(moved(*bounds, object), bounds->far);
        }
    }

    Scenery finish() && { return std::move(scenery_); }

private:
    std::span<const ObjectDescriptor> table_;
    std::span<const Wall> walls_;
    Scenery scenery_;

    void add_sprite(Object object, const ObjectDescriptor& type)
    {
        if (type.kind == ObjectKind::drifting_prop || type.kind == ObjectKind::breakable_prop) {
            scenery_.props.back().push_back(object);
            return;
        }
        if (type.kind == ObjectKind::low_launch) object.y += 200;
        scenery_.objects.back().push_back(object);
        const int half = type.depth / 2;
        for (const ObjectBox& box : type.boxes) {
            if (type.kind == ObjectKind::deck) scenery_.decks.back().push_back({object.x, object.y, object.z, box.left, box.right});
            else add_obstacle(moved({object.id, box.left, box.top, box.right, box.bottom, -half, half, type.kind}, object), half);
        }
    }

    void add_obstacle(const Obstacle& obstacle, int half)
    {
        scenery_.obstacles.back().push_back(obstacle);
        scenery_.obstacle_reach = std::max(scenery_.obstacle_reach, half);
    }
};

Segment read_row(wrf::JsonReader& json)
{
    constexpr int lowest = std::numeric_limits<std::int16_t>::min(), highest = std::numeric_limits<std::int16_t>::max();
    Segment row{};
    json.members<7>({"group", "height", "surface", "heading", "rival_line", "rival_jump", "minimap"}, [&](std::size_t member) {
        switch (member) {
        case 0: row.group = static_cast<unsigned>(json.integer(0, max_groups - 1)); break;
        case 1: row.elevation = json.integer(lowest, highest); break;
        case 2: std::ranges::copy(json.integers<3>(0, surface_codes - 1), row.surface.begin()); break;
        case 3: row.heading = json.integer(lowest, highest); break;
        case 4: row.recovery_lateral = json.integer(-longest_line, longest_line - 1); break;
        case 5: row.ai_jump = json.boolean(); break;
        default: row.minimap = json.integers<2>(0, 255);
        }
    });
    return row;
}

// An object has the number of its picture or of its wall, and its place: sideways, height, along the row.
Object read_object(wrf::JsonReader& json, std::size_t picture_count, std::size_t wall_count)
{
    constexpr int lowest = std::numeric_limits<std::int16_t>::min(), highest = std::numeric_limits<std::int16_t>::max();
    std::optional<unsigned> id;
    std::optional<std::array<int, 3>> place;
    json.object([&](std::string_view key) {
        if (key == "at" && !place) {
            place = json.integers<3>(lowest, highest);
        } else if ((key == "object" || key == "wall") && !id) {
            const bool wall = key == "wall";
            const int count = static_cast<int>(wall ? wall_count : picture_count);
            id = static_cast<unsigned>(json.integer(0, count - 1)) + (wall ? first_wall_id : 0);
        } else {
            json.fail(std::format("\"{}\" does not belong here", key));
        }
    });
    if (!id || !place) json.fail("an object without a number or a place");
    const auto [x, y, z] = *place;
    if (z < 0 || z >= section) json.fail("an object lies outside its row");
    return {*id, x, y, z};
}

Scenery read_scenery(wrf::JsonReader& json, std::span<const ObjectDescriptor> table, std::span<const Wall> walls)
{
    SceneryBuilder builder(table, walls);
    json.array([&] {
        if (builder.groups() == max_groups) json.fail("too many groups of objects");
        builder.begin_group();
        json.array([&] { builder.add(read_object(json, table.size(), walls.size())); });
    });
    return std::move(builder).finish();
}

// The props of the whole course, each at its place along the road.
std::vector<MovingObject> place_props(std::span<const Segment> rows, std::span<const std::vector<Object>> props)
{
    std::vector<MovingObject> placed;
    for (std::size_t row = 0; row < rows.size(); ++row)
        for (const Object& prop : props[rows[row].group]) {
            if (placed.size() == max_props) return placed;
            placed.push_back({.id = prop.id, .lateral = prop.x, .height = prop.y,
                              .distance = static_cast<int>(row) * section + prop.z});
        }
    return placed;
}
}  // namespace

std::vector<ObjectDescriptor> parse_object_table(std::string_view text, std::size_t object_count)
{
    std::vector<ObjectDescriptor> table(object_count);
    for (const auto part : std::views::split(text, '\n')) {
        const std::string_view line(part.begin(), part.end());
        if (line.empty() || line.front() == '#') continue;
        if (line.front() == 'H') {
            const auto [id, sprite_height, sound] = parse_numbers<3>(line.substr(1));
            require(sprite_height > 0 && sound >= 0 && sound <= 15, "an object with an impossible height or sound");
            auto& object = element(table, id);
            object.sprite_height = sprite_height;
            object.sound = static_cast<std::uint8_t>(sound);
        } else {
            const auto [id, kind, param, depth, left, top, right, bottom] = parse_numbers<8>(line);
            require(kind >= 0 && kind <= static_cast<int>(ObjectKind::low_launch) && left <= right,
                    "an object of an unknown kind or shape");
            auto& object = element(table, id);
            object.kind = static_cast<ObjectKind>(kind);
            object.param = static_cast<std::uint8_t>(param);
            object.depth = depth;
            object.boxes.push_back({left, top, right, bottom});
        }
    }
    return table;
}

CourseFile parse_course(std::string_view text, std::span<const ObjectDescriptor> table, std::span<const Wall> walls)
{
    CourseFile course;
    wrf::JsonReader json(text);
    json.members<3>({"version", "rows", "groups"}, [&](std::size_t member) {
        switch (member) {
        case 0:
            if (json.integer(0, 1'000'000) != 1) json.fail("this game reads only version 1");
            break;
        case 1: json.array([&] { course.rows.push_back(read_row(json)); }); break;
        default: course.scenery = read_scenery(json, table, walls);
        }
    });
    json.finish();
    require(!course.rows.empty(), "a course without a road");
    require(std::ranges::max(course.rows, {}, &Segment::group).group < course.scenery.objects.size(),
            "a row with an unknown group of objects");
    return course;
}

TrackData load_track(const wrf::Host& host, const CourseConfig& config)
{
    TrackData track;
    track.name = config.name;
    track.course_id = config.id;
    track.ai = config.ai;
    track.surfaces = config.surfaces;
    track.walls = config.walls;
    track.setup = wrf::Setup::load(host);

    track.object_descriptors = parse_file(host, std::format("assets/OBJS/OBJS{}_contacts.txt", config.level), [&](std::string_view text) {
        return parse_object_table(text, config.object_count);
    });
    auto [rows, scenery] = parse_file(host, std::format("assets/MAP/LEVEL{}.json", config.level), [&](std::string_view text) {
        return parse_course(text, track.object_descriptors, track.walls);
    });
    track.rows = std::move(rows);
    track.initial_moving = place_props(track.rows, scenery.props);
    track.groups = std::move(scenery.objects);
    track.obstacles = std::move(scenery.obstacles);
    track.decks = std::move(scenery.decks);
    track.obstacle_reach = scenery.obstacle_reach;
    return track;
}

}  // namespace road
