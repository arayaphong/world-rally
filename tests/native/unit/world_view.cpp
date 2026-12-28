// What the camera sees in a race: the cars, the bend of the road, the start line and the sparks between cars.
#include "require.h"
#include "road.h"
#include "road_collision.h"
#include "world_view.h"
#include <algorithm>
#include <cmath>
#include <cstdlib>

using road::view_of;

namespace {
constexpr int rows = 100, length = rows * road::section;

// A straight level course with one object in group 1 and one wall in group 2. The player stands at 640, and the
// rivals far behind.
struct Course {
    road::RaceSimulation sim;
    road::Wall wall{};

    Course()
    {
        auto& track = sim.track;
        track.rows.assign(rows, {.group = 0, .elevation = 0, .surface = {0, 2, 4}, .heading = 0});
        track.groups = {{}, {{5, -420, 0, 16}, {6, 420, -30, 16}}, {{road::first_wall_id, 10, 0, 32}}};
        track.walls = {&wall, 1};
        track.setup.dust = track.setup.road_mapping = 1;
        for (int i = 0; i < road::cars; ++i) {
            sim.field[i].id = 7 - i;
            sim.field[i].progress = 3500 + 10 * i;
        }
        sim.field[0].progress = 640;
        sim.camera.y = 99;
    }
};

void check_scenery()
{
    Course course;
    auto& track = course.sim.track;
    require(view_of(course.sim).scenery.empty(), "nothing beside the road");
    track.rows[12].group = 1;
    track.rows[20].group = 2;
    track.rows[40].group = 1; // 1,936 ahead
    track.rows[60].group = 1; // too far away
    auto view = view_of(course.sim);
    require(view.scenery.size() == 5, "what lies ahead");
    require(view.scenery[0].id == 6 && view.scenery[1].id == 5 && view.scenery[1].depth == 64 + 30 * 64 + 16,
            "from far to near, the first one of a row at the end");
    require(view.scenery[2].wall == &course.wall && view.scenery[2].id == 0 && view.scenery[2].lateral == 10, "a wall");
    require(!view.scenery[4].wall && view.scenery[4].depth == 64 + 2 * 64 + 16 && view.scenery[4].lateral == -420, "an object");

    // The course is a circle, and the start line lies in the middle of the picture.
    course.sim.field[0].progress = length - 10;
    track.rows[0].group = 1;
    track.rows[0].elevation = 640;
    view = view_of(course.sim);
    require(view.first_row == rows - 1 && view.passed == 54 && view.scenery.back().depth == 64 + 10 + 16, "an object behind the start line");
    require(view.row(0).elevation == 0 && view.row(1).elevation == 640 && view.row(2).elevation == 0, "rows go on after the last");
    require(view.elevation_at(64) == 540 && view.elevation_at(74) == 640 && view.elevation_at(64 + 10 + 32) == 320, "a hill");
    require(view.elevation_at(1) == 0 && view.elevation_at(road::view_distance + road::section - 1) == 0, "from the nearest to the farthest wall");
    require(view.row(0).surface == std::array{0u, 2u, 4u}, "surfaces");

    course.sim.field[0].progress = 2 * length + 70;
    require(view_of(course.sim).first_row == 1, "rows count from the start line in every lap");
    course.sim.field[0].progress = length - 10;

    course.sim.moving_objects = {{.id = 9, .lateral = 7, .height = -3, .distance = 30}, {.id = 8, .distance = 40, .alive = false},
                                 {.id = 8, .height = 0x3000, .distance = 40}, {.id = 8, .distance = length / 2}};
    view = view_of(course.sim);
    require(view.moving.size() == 1 && view.moving[0].id == 9 && view.moving[0].depth == 64 + 40 && view.moving[0].drop == -3, "a moving object");
}

void check_bend()
{
    Course course;
    auto& track = course.sim.track;
    auto view = view_of(course.sim);
    require(std::ranges::all_of(view.bend, [](int bent) { return bent == 0; }), "a straight road does not bend");
    for (int i = 0; i < rows; ++i) track.rows[i].heading = -8 * i;
    for (const int start : {640, 650, 703}) {
        course.sim.field[0].progress = start;
        course.sim.camera.yaw = 10 * road::fixed_one + (start - 640) * road::fixed_one / 64;
        view = view_of(course.sim);
        require(view.bend_at(64) == 0 && view.bend_at(1000) > 0 && view.bend_at(2500) > 2 * view.bend_at(1000), "a turn");
        require(view.bend_at(-5) == view.bend.front() && view.bend_at(9999) == view.bend.back(), "depths outside the picture");
    }
    // A turn of 10 units in each of 1,440 passes the full circle and goes on evenly.
    for (int i = 0; i < rows; ++i) track.rows[i].heading = 0;
    for (int i = 12; i < rows; ++i) track.rows[i].heading = -8 * 1435;
    course.sim.field[0].progress = 640;
    course.sim.camera.yaw = 0;
    view = view_of(course.sim);
    require(view.bend_at(2500) < 0 && view.bend_at(2500) > -500, "the shorter way around the circle");
}

void check_cars()
{
    Course course;
    auto& sim = course.sim;
    auto view = view_of(sim);
    require(view.cars.size() == 1 && view.cars[0].player && view.cars[0].driver == 7 && view.cars[0].depth == 64, "only the player");

    auto& rival = sim.field[3];
    rival.progress = 740;
    rival.lateral = -50.5;
    rival.height.base = 12 * road::fixed_one;
    rival.water_depth = 5 * road::fixed_one;
    rival.steer = -1;
    rival.steering_limit = 4;
    rival.alternate_color = true;
    rival.items.protection_ticks = 9;
    rival.spray = road::TyreSpray::water;
    sim.track.rows[12].elevation = 30;
    view = view_of(sim);
    require(view.cars.size() == 2, "a rival ahead");
    auto car = view.cars[1];
    require(!car.player && car.driver == 4 && car.depth == 164 && car.lateral == -50 && car.height == 12 * road::fixed_one, "its place");
    require(car.steering == -0.25 && car.rise == 30 && car.water == 5 && car.second_color && car.flashes &&
            car.spray == road::TyreSpray::water, "its state");
    sim.race.ticks = 1;
    require(!view_of(sim).cars[1].flashes, "every other tick");
    require(view_of(sim).ticks == 1, "the clock");
    sim.track.setup.dust = 0;
    require(view_of(sim).cars[1].spray == road::TyreSpray::none, "without dust");
    sim.track.setup.dust = 1;
    rival.height.grounded = false;
    car = view_of(sim).cars[1];
    require(car.water == 0 && car.spray == road::TyreSpray::none, "in the air");
    int named = 0;
    for (sim.camera.ticks = 0; sim.camera.ticks < 32; ++sim.camera.ticks) named += view_of(sim).cars[1].named;
    require(named > 16 && named < 32, "the name goes on and off");
    rival.recovery.blink = true;
    require(view_of(sim).cars.size() == 1, "a car that blinks");

    sim.field[0].steer = 0.8;
    require(view_of(sim).camera.tilt == 0, "a picture that does not turn");
    sim.track.setup.rotation = 200;
    require(view_of(sim).camera.rotation == 3 && view_of(sim).camera.tilt == 1, "a damaged setting turns as far as the highest one");
    require(road::tilt_of(1, 9) == 3 && road::tilt_of(3, -9) == -9 && road::tilt_of(3, -0.1) == -1, "the limits of the tilt");
    require(view_of(sim) == view_of(sim), "the same moment looks the same");
}

void check_impacts()
{
    Course course;
    auto& sim = course.sim;
    sim.camera.x = 20;
    sim.field[0].lateral = -10;
    sim.field[1].lateral = 30;
    sim.field[1].progress = 660;
    road::CollidingPairList pairs;
    pairs.push(0, 1);
    std::array<std::uint32_t, road::cars> speeds{};
    speeds[0] = 1000;
    road::record_car_impacts(sim, pairs, speeds);
    auto view = view_of(sim);
    require(view.impacts.size() == 1, "sparks");
    const auto first = view.impacts[0];
    require(first.player && first.age == 0 && first.x == 20 + 10 && first.y == 99, "their place before the camera");
    require(first.lateral == 10 && first.depth == 74 && first.front_depth == 64, "and on the road");

    // They stay where they were on the screen after the cars have parted.
    sim.camera.x = -300;
    sim.camera.y = 500;
    sim.field[0].lateral = 200;
    sim.race.ticks = 15;
    view = view_of(sim);
    require(view.impacts.size() == 1 && view.impacts[0].age == 15 && view.impacts[0].x == first.x && view.impacts[0].y == first.y,
            "sparks that remain");
    sim.race.ticks = 16;
    require(view_of(sim).impacts.empty(), "no longer than their time");
}
}  // namespace

int main()
{
    check_scenery();
    check_bend();
    check_cars();
    check_impacts();
}
