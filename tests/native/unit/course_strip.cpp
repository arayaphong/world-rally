// A course laid out as one straight road: its copies on both sides of the start line, and the camera that bends it.
#include "3d/course_strip.h"
#include "3d/strip_camera.h"
#include "3d/strip_parts.h"
#include "fake_host.h"
#include "require.h"
#include "world_view.h"
#include <algorithm>
#include <cmath>
#include <stdexcept>

using road::CourseStrip, road::section;

namespace {
constexpr int rows = 100, length = rows * section;
const road::Wall wall{};

road::CourseLook hills()
{
    road::CourseLook course;
    for (int i = 0; i < rows; ++i) course.rows.push_back({.elevation = i * 7 % 50, .surface = {unsigned(i), 1, 2}});
    course.things = {{5, nullptr, -420, 30, 16}, {0, &wall, 10, -8, 50 * section + 32}, {6, nullptr, 420, 0, length - 1}};
    return course;
}

long count(const CourseStrip& strip, unsigned id)
{
    return std::ranges::count(strip.things, id, &road::StripThing::id);
}

void check_copies()
{
    const auto course = hills();
    const CourseStrip strip(course);
    require(strip.row_count == rows && strip.surface.size() == rows + 1 + CourseStrip::rows_after && strip.elevation.size() == strip.surface.size() + 1,
            "one row before, the course and the rows of a whole view after it");
    require(CourseStrip::rows_after * section > road::view_distance, "no end in sight");
    require(strip.elevation_at_row(-1) == strip.elevation_at_row(rows - 1), "the last row comes before the first one");
    for (int i = 0; i <= CourseStrip::rows_after; ++i) require(strip.elevation_at_row(rows + i) == strip.elevation_at_row(i), "the first rows again");
    require(strip.surface[1] == course.rows[0].surface && strip.surface[1 + rows + 3] == course.rows[3].surface, "their surfaces");

    require(count(strip, 5) == 2 && count(strip, 0) == 1 && count(strip, 6) == 2, "things near the line stand there twice");
    const auto& first = *std::ranges::find(strip.things, 5u, &road::StripThing::id);
    require(first.place.lateral == -420 && first.place.distance == 16 && first.place.height == 7 * 16 / 64.f - 30, "a place below the road");
    const auto last = std::ranges::min_element(strip.things, {}, [](const auto& thing) { return thing.place.distance; });
    require(last->id == 6 && last->place.distance == -1, "the last thing just before the line");
    require(std::ranges::find(strip.things, &wall, &road::StripThing::wall)->place.height == strip.elevation_at_row(50) / 2 + strip.elevation_at_row(51) / 2 + 8, "a wall");

    // A course shorter than the view.
    road::CourseLook small{.level = {}, .rows = {{10, {}}, {20, {}}, {30, {}}}, .things = {{5, nullptr, 0, 0, 100}}};
    const CourseStrip loop(small);
    require(loop.elevation_at_row(3 * 14 + 1) == 20 && count(loop, 5) == 1 + (CourseStrip::rows_after * section - 101) / 192 + 1, "many laps in one view");
    small.rows.clear();
    require(error_of<std::runtime_error>([&] { CourseStrip{small}; }) == "the course has no rows", "no course");
}

void check_shadows()
{
    const CourseStrip strip(hills());
    const auto shown = [&](float up) {
        const road::StripThing thing{5, nullptr, {100, strip.elevation_at_row(3) + up, 3 * section}};
        return road::StandingModel(strip, thing).on_ground({7, -20, 32});
    };
    const float ground = strip.elevation_at_row(3) / 2 + strip.elevation_at_row(4) / 2;
    const auto near = shown(30), high = shown(80);
    require(near.lateral == 107 && near.distance == 3 * section + 32 && std::abs(near.height - ground - 1) < 1e-3, "a shadow follows the ground");
    require(std::abs(high.height - ground - (80 - road::object_drop - 20)) < 1e-3, "that of a thing on a wall stays there");
}

void check_camera()
{
    const CourseStrip strip(hills());
    road::WorldView view;
    view.camera = {.x = 12, .y = 99, .slope = 640};
    view.first_row = rows - 1;
    view.passed = 40;
    for (std::size_t i = 0; i < view.bend.size(); ++i) view.bend[i] = static_cast<std::int16_t>(i / 4);
    const road::StripCamera camera(view);
    require(camera.depth_of(length) == 88, "the start line lies ahead");
    const auto point = camera.project({-30, 9, length + 40});
    require(point.depth == 128 && std::abs(point.column() - (160 + (-30 + 12 + 32) / 2.f)) < 1e-4, "bent to the right");
    require(std::abs(point.row() - (100 + (90 + 640 * 64 / 65536.f) / 2)) < 1e-4, "below the horizon");

    // The same place after the line, seen from the start of the course.
    view.first_row = 0;
    view.passed = 0;
    const road::StripCamera after(view);
    view.first_row = rows;
    const road::StripCamera before(view);
    for (const float distance : {0.f, 100.f, 2500.f}) {
        const auto a = after.project({50, 5, distance}), b = before.project({50, 5, distance + length});
        require(a.x == b.x && a.y == b.y && a.depth == b.depth, "no jump over the line");
    }

    road::ClipPoint a{0, 10, 0}, b{100, 20, 100};
    require(road::cut_to_depths(a, b, 25, 50) && a.x == 25 && a.y == 12.5f && a.depth == 25 && b.x == 50 && b.depth == 50, "a line cut at both ends");
    a = {0, 0, 80}, b = {40, 0, 40};
    require(road::cut_to_depths(a, b, 60, 200) && a.x == 0 && b.depth == 60 && b.x == 20, "a line that comes nearer");
    require(!road::cut_to_depths(a, b, 90, 200) && !road::cut_to_depths(a, b, 1, 60), "a line out of sight");
}
}  // namespace

int main()
{
    check_copies();
    check_shadows();
    check_camera();
}
