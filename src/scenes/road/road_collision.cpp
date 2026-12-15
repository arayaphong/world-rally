#include "road_collision.h"
#include "road_sim_physics.h"
#include <algorithm>
#include <cmath>
#include <limits>
#include <optional>
#include <utility>

namespace road {
namespace {
struct Crossing {
    double time = -std::numeric_limits<double>::infinity();
    double exit = 1;
    double boundary{};
    bool side{};
};

bool clip_axis(double from, double to, double low, double high, bool side, Crossing& crossing)
{
    if (from == to) return from > low && from < high;
    double enter = (low - from) / (to - from);
    double leave = (high - from) / (to - from);
    if (enter > leave) std::swap(enter, leave);
    if (enter > crossing.time) {
        crossing.time = enter;
        crossing.boundary = to > from ? low : high;
        crossing.side = side;
    }
    crossing.exit = std::min(crossing.exit, leave);
    return crossing.time < crossing.exit && crossing.exit > 0;
}

struct TrackHit {
    const Obstacle* object{};
    Crossing crossing{1, 1};
};

TrackHit track_hit(const Course& course, Position from, Position to, bool& on_bump)
{
    TrackHit hit;
    double first_bump = 1;
    const int first_row = int(std::floor((from.progress - course.obstacle_reach) / section));
    const int last_row = int(std::floor((to.progress + kCarLength + course.obstacle_reach) / section));
    for (int row = first_row; row <= last_row; ++row) {
        for (const auto& object : course.obstacles[course.segment_at(row).group]) {
            const double near = row * section + object.near;
            const double far = row * section + object.far;
            Crossing crossing;
            if (!clip_axis(from.lateral, to.lateral, object.left - kCarHalfWidth,
                           object.right + kCarHalfWidth, true, crossing) ||
                !clip_axis(from.progress, to.progress, near - kCarLength, far, false, crossing))
                continue;

            const double time = std::max(0., crossing.time);
            const double car_progress = from.progress + (to.progress - from.progress) * time;
            const double car_bottom = course.elevation_at((near + far) / 2) - course.elevation_at(car_progress);
            if (car_bottom < object.top || car_bottom - kCarHeight > object.bottom) continue;
            if (object.bump) {
                first_bump = std::min(first_bump, time);
            } else if (crossing.time >= 0 && crossing.time < hit.crossing.time) {
                hit = {&object, crossing};
            }
        }
    }
    on_bump |= first_bump < hit.crossing.time;
    return hit;
}

std::optional<unsigned> resolve_track(const Course& course, Position from, Car& car,
                                      bool& blocked_ahead, bool& on_bump)
{
    Position to{car.lateral, car.progress};
    std::optional<unsigned> contact;
    blocked_ahead = false;
    // After the first hit the remaining motion is along one axis. Check that
    // movement too, so steering along a wall can still hit a front obstacle.
    for (int axis = 0; axis < 2; ++axis) {
        const auto [object, crossing] = track_hit(course, from, to, on_bump);
        if (!object) break;
        contact = object->id;
        if (crossing.side) {
            from = {crossing.boundary, from.progress + (to.progress - from.progress) * crossing.time};
            to.lateral = from.lateral;
            car.speed -= car.speed / 16;
        } else {
            from = {from.lateral + (to.lateral - from.lateral) * crossing.time, crossing.boundary};
            to.progress = from.progress;
            car.speed /= 4;
            blocked_ahead = true;
        }
    }
    car.lateral = to.lateral;
    car.progress = to.progress;
    return contact;
}

bool resolve_car(const Course& course, Position start, Car& driver, Position other_start, Car& other)
{
    const double length = course.length();
    const double gap = std::remainder(start.progress - other_start.progress, length);
    const double end_gap = gap + (driver.progress - start.progress) - (other.progress - other_start.progress);
    Crossing crossing;
    if (!clip_axis(start.lateral - other_start.lateral, driver.lateral - other.lateral,
                   -2 * kCarHalfWidth, 2 * kCarHalfWidth, true, crossing) ||
        !clip_axis(gap, end_gap, -kCarLength, kCarLength, false, crossing) ||
        crossing.time < 0)
        return false;

    if (std::abs(course.elevation_at(driver.progress) - course.elevation_at(other.progress)) > kCarHeight)
        return false;
    if (crossing.side) {
        const double correction = crossing.boundary - (driver.lateral - other.lateral);
        driver.lateral = std::clamp(driver.lateral + correction / 2,
                                    -double(kLateralLimit), double(kLateralLimit));
        other.lateral = driver.lateral - crossing.boundary;
        driver.speed -= driver.speed / 8;
        other.speed -= other.speed / 8;
    } else {
        const bool driver_behind = crossing.boundary < 0;
        Car& behind = driver_behind ? driver : other;
        Car& ahead = driver_behind ? other : driver;
        behind.progress -= std::abs(end_gap - crossing.boundary);
        const uint32_t closing_speed = behind.speed - std::min(behind.speed, ahead.speed);
        behind.speed = std::min(behind.speed, ahead.speed) * 3 / 4;
        ahead.speed += closing_speed / 4;
    }
    return true;
}
}  // namespace

const Car* resolve_collisions(Race& race, const std::array<Position, cars>& previous,
                              uint32_t speed_before_contact)
{
    Car& driver = race.field[race.player];
    bool bump = false;
    auto contact = resolve_track(race.course, previous[race.player], driver,
                                 race.collision.blocked_ahead, bump);
    if (bump && !race.collision.on_bump && !contact && driver.speed >= 0x28000) {
        driver.speed -= driver.speed / 8;
        RaceEvent ev{};
        ev.kind = RaceEventKind::bump;
        ev.tick = race.ticks;
        ev.distance = driver.progress;
        race.events.push_back(ev);
    }
    race.collision.on_bump = bump;

    const Car* other_car = nullptr;
    for (int i = 0; i < cars; ++i) {
        if (i != race.player && resolve_car(race.course, previous[race.player], driver,
                                            previous[i], race.field[i])) {
            contact = 0x2000u + unsigned(race.field[i].id);
            other_car = &race.field[i];
        }
    }
    if (contact && contact != race.collision.last_contact) {
        RaceEvent ev{};
        ev.kind = RaceEventKind::track_contact;
        ev.tick = race.ticks;
        ev.id = *contact;
        ev.distance = driver.progress;
        ev.lateral = driver.lateral;
        ev.speed_before = speed_before_contact;
        ev.speed_after = driver.speed;
        race.events.push_back(ev);
    }
    race.collision.last_contact = contact;
    return other_car;
}

void record_car_impact(Race& race, const Car* other_car, uint32_t speed_before_contact)
{
    if (!other_car) return;
    const bool started = !race.car_impact;
    if (started) race.car_impact = CarImpact{race.ticks};
    if (speed_before_contact) {
        const Car& driver = race.field[race.player];
        // ROAD projects the midpoint in the near-car plane and keeps an animation in progress.
        const double elevation =
            (race.course.elevation_at(driver.progress) + race.course.elevation_at(other_car->progress)) / 2;
        race.car_impact->x = (width - CarImpact::size) / 2 + race.camera.x +
                             int(std::floor((driver.lateral + other_car->lateral) / 2));
        race.car_impact->y = 87 + race.camera.y - int(std::floor(elevation)) - kCarHeight / 2;
        race.car_impact->visible = true;
    }
    if (started) {
        RaceEvent ev{};
        ev.kind = RaceEventKind::car_impact;
        ev.tick = race.ticks;
        ev.x = race.car_impact->x;
        ev.y = race.car_impact->y;
        ev.flag = race.car_impact->visible;
        race.events.push_back(ev);
    }
}

}  // namespace road
