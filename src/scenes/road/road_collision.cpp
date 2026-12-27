#include "road_collision.h"
#include "road_crossing.h"
#include "road_sim_physics.h"
#include "road_weapons.h"

#include <algorithm>
#include <cmath>
#include <limits>
#include <optional>

namespace road {
namespace {

constexpr std::uint32_t bump_speed = 0x28000;
constexpr int longest_contact = 16; // ticks, then the car is put back on the road
constexpr unsigned car_contact_id = 0x2000; // The number of a car follows.

// Give each obstacle on the path of a car, until the visitor returns false.
template <typename Wanted, typename Visit>
void visit_obstacles(const TrackData& track, const Car& car, Position from, Position to, Edges edges, Wanted wanted,
                     Visit visit)
{
    const auto [low, high] = std::minmax(from.progress, to.progress);
    const int first_row = row_of(low - track.obstacle_reach);
    const int last_row = row_of(high + car_length + track.obstacle_reach);
    for (int row = first_row; row <= last_row; ++row) {
        const auto& obstacles = track.obstacles[track.segment_at(row).group];
        for (std::size_t i = 0; i < obstacles.size(); ++i) {
            const Obstacle& obstacle = obstacles[i];
            if (!wanted(obstacle.kind)) continue;
            const double near = row * section + obstacle.near;
            const double far = row * section + obstacle.far;
            Crossing crossing;
            if (!cross_axis(from.lateral, to.lateral, obstacle.left - car_half_width, obstacle.right + car_half_width,
                            true, crossing, edges) ||
                !cross_axis(from.progress, to.progress, near - car_length, far, false, crossing, edges))
                continue;
            const double car_bottom = track.elevation_at((near + far) / 2) - from_fixed(car.effective_height());
            if (car_reaches(car_bottom, obstacle.top, obstacle.bottom) && !visit(obstacle, crossing, row, i)) return;
        }
    }
}

struct TrackHit {
    const Obstacle* object{};
    Crossing crossing{1, 1};
};

TrackHit first_block(const TrackData& track, const Car& car, Position from, Position to)
{
    TrackHit hit;
    const auto blocks = [](ObjectKind kind) { return kind == ObjectKind::solid || kind == ObjectKind::wall; };
    visit_obstacles(track, car, from, to, Edges::outside, blocks,
                    [&](const Obstacle& object, const Crossing& crossing, int, std::size_t) {
                        if (crossing.time >= 0 && crossing.time < hit.crossing.time) hit = {&object, crossing};
                        return true;
                    });
    return hit;
}

// Anything but a bonus box. A solid object in front of a bump keeps the car off the bump.
const Obstacle* first_touched(const TrackData& track, const Car& car, Position from)
{
    const Obstacle* first{};
    double first_time = std::numeric_limits<double>::infinity();
    const auto not_a_bonus = [](ObjectKind kind) { return kind != ObjectKind::bonus_box; };
    visit_obstacles(track, car, from, {car.lateral, car.progress}, Edges::inside, not_a_bonus,
                    [&](const Obstacle& object, const Crossing& crossing, int, std::size_t) {
                        const double time = std::max(0., crossing.time);
                        // The first in the list wins when the times differ only by rounding.
                        if (time < first_time - 1e-9) {
                            first_time = time;
                            first = &object;
                        }
                        return true;
                    });
    return first;
}

void pick_up_bonus(RaceSimulation& sim, int index, Position from)
{
    const Car& car = sim.field[index];
    const auto is_bonus = [](ObjectKind kind) { return kind == ObjectKind::bonus_box; };
    visit_obstacles(sim.track, car, from, {car.lateral, car.progress}, Edges::inside, is_bonus,
                    [&](const Obstacle&, const Crossing&, int row, std::size_t i) {
                        return !try_pickup_bonus(sim, index, bonus_box_id(sim.track.wrap_row(row), i));
                    });
}

// Launch the car from a bump. A car that is launched passes the other obstacles in this tick.
bool launch_from_bump(RaceSimulation& sim, int index, Position from)
{
    Car& car = sim.field[index];
    const Obstacle* touched = first_touched(sim.track, car, from);
    const bool on_bump = touched && touched->kind == ObjectKind::bump;
    const bool on_low_bump = touched && touched->kind == ObjectKind::low_launch;
    const bool fast = car.speed >= bump_speed && !car.airborne();
    const bool launched = fast && on_bump && !car.contact.on_bump && car.edge_timer <= 0;
    const bool launched_low = fast && on_low_bump;
    if (launched || launched_low) {
        car.contact = {};
        car.height.pending_launch |= launched ? HeightFlag::launch : HeightFlag::low_launch;
    }
    car.contact.on_bump = on_bump;
    if (launched)
        sim.report({.kind = index == sim.player ? RaceEventKind::bump : RaceEventKind::rival_track_contact,
                    .id = touched->id, .distance = car.progress, .lateral = car.lateral, .victim = index,
                    .flag = true});
    return launched || launched_low;
}

// Stop the car at what is in its way, and give the number of the last thing that it hit.
std::optional<unsigned> stop_at_blocks(const TrackData& track, Position from, Car& car)
{
    Position to{car.lateral, car.progress};
    std::optional<unsigned> contact;
    car.contact.blocked_ahead = false;
    // After the first hit the remaining motion is along one axis. Check that
    // movement too, so steering along a wall can still hit a front obstacle.
    for (int axis = 0; axis < 2; ++axis) {
        const auto [object, crossing] = first_block(track, car, from, to);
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
            car.contact.blocked_ahead = true;
        }
    }
    car.lateral = to.lateral;
    car.progress = to.progress;
    return contact;
}

void resolve_blocks(RaceSimulation& sim, int index, Position from, std::uint32_t speed_before)
{
    Car& car = sim.field[index];
    const auto contact = stop_at_blocks(sim.track, from, car);
    if (!contact) {
        car.contact.ticks = 0;
    } else {
        if (++car.contact.ticks >= longest_contact) {
            car.height.flags |= HeightFlag::recover;
            car.contact.ticks = 0;
        }
        // The contacts of the player are told after those with the other cars.
        if (index != sim.player && contact != car.contact.last)
            sim.report({.kind = RaceEventKind::rival_track_contact, .id = *contact,
                        .distance = car.progress, .lateral = car.lateral,
                        .speed_before = speed_before, .speed_after = car.speed, .victim = index});
    }
    car.contact.last = contact;
}

void resolve_course(RaceSimulation& sim, int index, Position from, std::uint32_t speed_before)
{
    Car& car = sim.field[index];
    if (car.recovering()) {
        car.contact = {};
        return;
    }
    if (car.controls.is_human() || car.ai_base_pace > 0) pick_up_bonus(sim, index, from);
    if (!launch_from_bump(sim, index, from)) resolve_blocks(sim, index, from, speed_before);
}

// Each car gives way by half, and the second takes what the edge of the road leaves of the first.
void push_aside(Car& car, Car& other, double boundary)
{
    const double correction = boundary - (car.lateral - other.lateral);
    car.lateral = std::clamp(car.lateral + correction / 2, -double(kLateralLimit), double(kLateralLimit));
    other.lateral = car.lateral - boundary;
    for (Car* hit : {&car, &other})
        if (hit->items.protection_ticks <= 0) hit->speed -= hit->speed / 8;
}

void push_forward(Car& behind, Car& ahead, double overlap)
{
    behind.progress -= overlap;
    const std::uint32_t slower = std::min(behind.speed, ahead.speed);
    const std::uint32_t closing_speed = behind.speed - slower;
    const bool shield_behind = behind.items.protection_ticks > 0, shield_ahead = ahead.items.protection_ticks > 0;
    if (!shield_behind) behind.speed = shield_ahead ? 0 : slower * 3 / 4;
    if (!shield_ahead) ahead.speed = shield_behind ? ahead.speed >> 1 : ahead.speed + closing_speed / 4;
}

bool resolve_cars(const TrackData& track, Position start, Car& car, Position other_start, Car& other)
{
    // The path of the first car as the second one sees it.
    const double gap = track.shortest_way(other_start.progress, start.progress);
    const double end_gap = gap + (car.progress - start.progress) - (other.progress - other_start.progress);
    Crossing crossing;
    if (!cross_axis(start.lateral - other_start.lateral, car.lateral - other.lateral,
                    -2 * car_half_width, 2 * car_half_width, true, crossing) ||
        !cross_axis(gap, end_gap, -car_length, car_length, false, crossing) || crossing.time < 0)
        return false;
    if (from_fixed(std::abs(car.effective_height() - other.effective_height())) > car_height) return false;

    if (crossing.side) push_aside(car, other, crossing.boundary);
    else if (crossing.boundary < 0) push_forward(car, other, std::abs(end_gap - crossing.boundary));
    else push_forward(other, car, std::abs(end_gap - crossing.boundary));
    return true;
}

// The pairs of the player come first.
CollidingPairList resolve_field(RaceSimulation& sim, const Positions& previous)
{
    CollidingPairList pairs;
    const auto collide = [&](int a, int b) {
        if (sim.field[a].recovering() || sim.field[b].recovering() ||
            !resolve_cars(sim.track, previous[a], sim.field[a], previous[b], sim.field[b]))
            return false;
        pairs.push(a, b);
        return true;
    };
    for (int i = 0; i < cars; ++i)
        if (i != sim.player && collide(sim.player, i))
            sim.field[sim.player].contact.last = car_contact_id + static_cast<unsigned>(sim.field[i].id);
    for (int i = 0; i < cars; ++i)
        for (int j = i + 1; j < cars; ++j)
            if (i != sim.player && j != sim.player) collide(i, j);
    return pairs;
}

}  // namespace

CollidingPairList resolve_collisions(RaceSimulation& sim, const Positions& previous, const Speeds& speeds_before)
{
    Car& driver = sim.field[sim.player];
    const CarContact contact_before = driver.contact;
    // Sample after normal acceleration/braking, immediately before resolving hits.
    const std::uint32_t speed = driver.speed;
    const bool moving = speed != 0 && !driver.recovering();

    resolve_moving_contacts(sim);
    for (int i = 0; i < cars; ++i) resolve_course(sim, i, previous[i], speeds_before[i]);
    const auto pairs = resolve_field(sim, previous);

    const bool new_contact = driver.contact.last != contact_before.last;
    if (driver.recovering()) {
        driver.contact.last.reset();
    } else if (driver.contact.last && new_contact) {
        sim.report({.kind = RaceEventKind::track_contact, .id = *driver.contact.last,
                    .distance = driver.progress, .lateral = driver.lateral,
                    .speed_before = speed, .speed_after = driver.speed, .victim = sim.player});
    }
    // A front block retains 1/4 speed; forced recovery zeros it next tick.
    // Holding the throttle against the same stopped car isn't another impact.
    const bool stopped = driver.speed == 0 && (new_contact || speeds_before[sim.player] != 0);
    if (moving && !contact_before.blocked_ahead && (stopped || driver.contact.blocked_ahead || driver.recovering()))
        sim.report({.kind = RaceEventKind::collision_stop,
                    .speed_before = speed, .speed_after = driver.speed, .victim = sim.player});
    return pairs;
}

}  // namespace road
