#include "track_files.h"
#include "little_endian.h"
#include "road_course_config.h"
#include "setup.h"
#include <algorithm>
#include <array>
#include <bit>
#include <charconv>
#include <cstdlib>
#include <format>
#include <new>
#include <optional>
#include <ranges>
#include <stdexcept>
#include <string>
#include <system_error>
#include <utility>

namespace road {
namespace {
constexpr std::uint16_t end_mark = 0xffff; // after each group, after the last group and after the last row
constexpr std::size_t max_groups = 256, max_props = 256;
constexpr unsigned surface_codes = 32;
constexpr std::size_t object_bytes = 8, row_bytes = 14;

void require(bool condition, const char* problem)
{
    if (!condition) throw std::runtime_error(problem);
}

std::uint16_t word_at(std::span<const std::uint8_t> file, std::size_t at) { return wrf::load_le<std::uint16_t>(file, at); }
std::int16_t signed_word_at(std::span<const std::uint8_t> file, std::size_t at)
{
    return static_cast<std::int16_t>(word_at(file, at));
}

// Read a file and name it in the error if it is damaged.
template <class Parse>
auto parse_file(const wrf::Host& host, const char* path, Parse parse)
{
    const wrf::Bytes file = host.read(path);
    try {
        return parse(file);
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

Object parse_object(std::span<const std::uint8_t> file, std::size_t at)
{
    const Object object{word_at(file, at), signed_word_at(file, at + 2) - 400, signed_word_at(file, at + 4),
                        signed_word_at(file, at + 6)};
    require(object.z >= 0 && object.z < section, "an object lies outside its row");
    return object;
}

// Collects the objects of one group after the other.
class SceneryBuilder {
public:
    SceneryBuilder(std::span<const ObjectDescriptor> table, std::span<const Wall> walls) : table_(table), walls_(walls) {}

    void begin_group()
    {
        require(scenery_.objects.size() < max_groups, "too many groups of objects");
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
            require(object.id >= first_wall_id && object.id - first_wall_id < walls_.size(), "an object that the course lacks");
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

Scenery parse_scenery(std::span<const std::uint8_t> file, std::span<const ObjectDescriptor> table, std::span<const Wall> walls)
{
    SceneryBuilder builder(table, walls);
    std::size_t at = 0;
    do {
        builder.begin_group();
        for (; word_at(file, at) != end_mark; at += object_bytes) builder.add(parse_object(file, at));
        at += sizeof(end_mark);
    } while (word_at(file, at) != end_mark);
    return std::move(builder).finish();
}

std::vector<Segment> parse_rows(std::span<const std::uint8_t> file, std::size_t group_count)
{
    std::vector<Segment> rows;
    for (std::size_t at = 0; word_at(file, at) != end_mark; at += row_bytes) {
        // The line that rivals drive in twelve bits with a sign, and whether they jump here in the highest bit.
        const std::uint16_t line = word_at(file, at + 12);
        const Segment row{
            .group = word_at(file, at),
            .elevation = signed_word_at(file, at + 2),
            .surface = {word_at(file, at + 4), word_at(file, at + 6), word_at(file, at + 8)},
            .heading = signed_word_at(file, at + 10),
            .recovery_lateral = static_cast<std::int16_t>(line << 4) >> 4,
            .ai_jump = (line & 0x8000) != 0,
        };
        require(row.group < group_count, "a row with an unknown group of objects");
        require(std::ranges::max(row.surface) < surface_codes, "a row with an unknown surface");
        rows.push_back(row);
    }
    require(!rows.empty(), "a course without a road");
    return rows;
}

TrackData load_track(const wrf::Host& host, const CourseConfig& config)
{
    TrackData track;
    track.name = config.name;
    track.course_id = config.id;
    track.ai = config.ai;
    track.surfaces = config.surfaces;
    track.walls.assign(config.walls, config.walls + config.wall_count);

    track.setup = std::bit_cast<decltype(track.setup)>(wrf::Setup::load(host));
    track.steering_view = track.setup[SETUP_CAMERA];
    track.dust_enabled = track.setup[SETUP_DUST] != 0;

    track.object_descriptors = parse_file(host, config.object_contacts_path, [&](std::span<const std::uint8_t> file) {
        return parse_object_table({reinterpret_cast<const char*>(file.data()), file.size()}, config.object_count);
    });
    auto scenery = parse_file(host, config.obj_path, [&](std::span<const std::uint8_t> file) {
        return parse_scenery(file, track.object_descriptors, track.walls);
    });
    track.rows = parse_file(host, config.map_path, [&](std::span<const std::uint8_t> file) {
        return parse_rows(file, scenery.objects.size());
    });
    track.initial_moving = place_props(track.rows, scenery.props);
    track.groups = std::move(scenery.objects);
    track.obstacles = std::move(scenery.obstacles);
    track.decks = std::move(scenery.decks);
    track.obstacle_reach = scenery.obstacle_reach;
    return track;
}

}  // namespace road
