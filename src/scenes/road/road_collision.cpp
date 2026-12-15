#include "road_collision.h"
#include "road_sim_physics.h"
#include "road_weapons.h"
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

bool clip_axis(double from, double to, double low, double high, bool side, Crossing& crossing,
               bool inclusive = false)
{
    if (from == to) return inclusive ? (from >= low && from <= high) : (from > low && from < high);
    double enter = (low - from) / (to - from);
    double leave = (high - from) / (to - from);
    if (enter > leave) std::swap(enter, leave);
    if (enter > crossing.time) {
        crossing.time = enter;
        crossing.boundary = to > from ? low : high;
        crossing.side = side;
    }
    crossing.exit = std::min(crossing.exit, leave);
    return crossing.time <= crossing.exit && crossing.exit > 0;
}

struct TrackHit {
    const Obstacle* object{};
    Crossing crossing{1, 1};
};

TrackHit track_hit(const TrackData& track, const Car& car, Position from, Position to)
{
    TrackHit hit;
    const int first_row = int(std::floor((from.progress - track.obstacle_reach) / section));
    const int last_row = int(std::floor((to.progress + kCarLength + track.obstacle_reach) / section));
    for (int row = first_row; row <= last_row; ++row) {
        for (const auto& object : track.obstacles[track.segment_at(row).group]) {
            if (object.kind != 0 && object.kind != 1) continue;
            const double near = row * section + object.near;
            const double far = row * section + object.far;
            Crossing crossing;
            if (!clip_axis(from.lateral, to.lateral, object.left - kCarHalfWidth,
                           object.right + kCarHalfWidth, true, crossing) ||
                !clip_axis(from.progress, to.progress, near - kCarLength, far, false, crossing))
                continue;

            const double time = std::max(0., crossing.time);
            const double car_progress = from.progress + (to.progress - from.progress) * time;
            const double car_bottom = track.elevation_at((near + far) / 2) - (car.effective_height() / 65536.0);
            (void)car_progress;
            if (car_bottom < object.top || car_bottom - kCarHeight > object.bottom) continue;
            if (crossing.time >= 0 && crossing.time < hit.crossing.time)
                hit = {&object, crossing};
        }
    }
    return hit;
}

void scan_first_trigger(const TrackData& track, const Car& car, Position from,
                        bool& bump_hit, bool& low_launch_hit, unsigned& trigger_id)
{
    const double p0 = std::min(from.progress, car.progress);
    const double p1 = std::max(from.progress, car.progress);
    const int first_row = int(std::floor((p0 - track.obstacle_reach) / section));
    const int last_row = int(std::floor((p1 + kCarLength + track.obstacle_reach) / section));
    double best_time = std::numeric_limits<double>::infinity();
    uint8_t best_kind = 0xff;
    unsigned best_id = 0;
    for (int row = first_row; row <= last_row; ++row) {
        for (const auto& object : track.obstacles[track.segment_at(row).group]) {
            if (object.kind == 8) continue;
            const double near = row * section + object.near;
            const double far = row * section + object.far;
            Crossing crossing;
            if (!clip_axis(from.lateral, car.lateral, object.left - kCarHalfWidth,
                           object.right + kCarHalfWidth, true, crossing, true) ||
                !clip_axis(from.progress, car.progress, near - kCarLength, far, false, crossing, true))
                continue;
            const double t = std::max(0.0, crossing.time);
            const double car_bottom = track.elevation_at((near + far) / 2) - (car.effective_height() / 65536.0);
            if (car_bottom < object.top || car_bottom - kCarHeight > object.bottom)
                continue;
            if (t < best_time - 1e-9) {
                best_time = t;
                best_kind = object.kind;
                best_id = object.id;
            }
        }
    }
    bump_hit = (best_kind == 2);
    low_launch_hit = (best_kind == 9);
    trigger_id = best_id;
}

void resolve_moving_contacts(RaceSimulation& sim)
{
    const double len = sim.track.length();
    const size_t desc_count = sim.track.object_descriptors.size();
    for (int i = 0; i < cars; ++i) {
        Car& c = sim.field[i];
        if (c.recovering()) continue;
        for (MovingObject& obj : sim.moving_objects) {
            if (!obj.alive || obj.type == 2 || obj.type == 6 || obj.id >= desc_count)
                continue;
            const ObjectDescriptor& desc = sim.track.object_descriptors[obj.id];
            if (desc.kind != 4 && desc.kind != 5 && desc.kind != 7)
                continue;
            if (desc.kind != 7 && obj.type == 1)
                continue;
            const double rel = std::remainder(double(obj.distance) - std::floor(c.progress), len);
            if (rel < 0.0 || rel - desc.depth > kCarLength)
                continue;
            const double car_bottom = sim.track.elevation_at(obj.distance) - (c.effective_height() / 65536.0);
            bool hit = false;
            for (const ObjectBox& box : desc.boxes) {
                if (obj.lateral + box.left > c.lateral + kCarHalfWidth ||
                    obj.lateral + box.right < c.lateral - kCarHalfWidth)
                    continue;
                if (car_bottom < obj.height + box.top || car_bottom - kCarHeight > obj.height + box.bottom)
                    continue;
                hit = true;
                break;
            }
            if (!hit) continue;
            if (desc.kind == 4) {
                if (c.protection_ticks <= 0 && c.speed >= 0x18000u) c.pending_launch |= kFlagLaunch;
                obj.type = 0;
                obj.lateral_fraction = 0;
                obj.forward_fraction = 0;
                obj.lateral_motion = int32_t(c.steer * 40.0 * 65536.0);
                obj.forward_motion = int32_t(c.speed) * 70;
            } else if (desc.kind == 5) {
                if (c.protection_ticks <= 0) c.pending_launch |= kFlagLaunch;
                obj.type = 1;
                obj.param = desc.param;
                obj.lateral_motion = int32_t(c.speed);
            } else {
                if (desc.param == 0) {
                    obj.lateral_motion = int32_t(c.speed >> 1);
                    obj.type = 1;
                    obj.param = 0;
                    if (c.protection_ticks <= 0) c.height_flags |= kFlagRecover;
                } else if (desc.param == 1) {
                    const int32_t threshold = obj.lateral_motion >> 1;
                    if (obj.gap <= threshold && c.protection_ticks <= 0)
                        c.height_flags |= kFlagRecover;
                } else if (desc.param == 3) {
                    obj.param = 1;
                    if (c.protection_ticks <= 0) c.reverse_ticks = 0x13b;
                }
            }
            if (i == sim.player) {
                RaceEvent ev{};
                ev.kind = RaceEventKind::moving_contact;
                ev.tick = sim.ticks;
                ev.id = obj.id;
                ev.distance = obj.distance;
                ev.lateral = obj.lateral;
                ev.flag = (desc.kind == 5 || (desc.kind == 7 && desc.param == 0));
                sim.events.push_back(ev);
            }
            if (desc.kind == 4 || desc.kind == 5 || desc.kind == 7)
                break;
        }
    }
}

void resolve_bonus_pickup(RaceSimulation& sim, Position from)
{
    Car& driver = sim.field[sim.player];
    const TrackData& track = sim.track;
    const int n = int(track.rows.size());
    const double p0 = std::min(from.progress, driver.progress);
    const double p1 = std::max(from.progress, driver.progress);
    const int first_row = int(std::floor((p0 - track.obstacle_reach) / section));
    const int last_row = int(std::floor((p1 + kCarLength + track.obstacle_reach) / section));
    for (int row = first_row; row <= last_row; ++row) {
        const int row_wrapped = (row % n + n) % n;
        const auto& obs_list = track.obstacles[track.segment_at(row_wrapped).group];
        for (size_t idx = 0; idx < obs_list.size(); ++idx) {
            const auto& object = obs_list[idx];
            if (object.kind != 8) continue;
            const double near = row * section + object.near;
            const double far = row * section + object.far;
            Crossing crossing;
            if (!clip_axis(from.lateral, driver.lateral, object.left - kCarHalfWidth,
                           object.right + kCarHalfWidth, true, crossing, true) ||
                !clip_axis(from.progress, driver.progress, near - kCarLength, far, false, crossing, true))
                continue;
            const double car_bottom = track.elevation_at((near + far) / 2) - (driver.effective_height() / 65536.0);
            if (car_bottom < object.top || car_bottom - kCarHeight > object.bottom)
                continue;
            const uint32_t box_uid = (uint32_t(row_wrapped) << 16) | uint32_t(idx);
            if (try_pickup_bonus(sim, sim.player, box_uid))
                return;
        }
    }
}

std::optional<unsigned> resolve_track(const TrackData& track, Position from, Car& car,
                                      bool& blocked_ahead)
{
    Position to{car.lateral, car.progress};
    std::optional<unsigned> contact;
    blocked_ahead = false;
    // After the first hit the remaining motion is along one axis. Check that
    // movement too, so steering along a wall can still hit a front obstacle.
    for (int axis = 0; axis < 2; ++axis) {
        const auto [object, crossing] = track_hit(track, car, from, to);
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

bool resolve_car(const TrackData& track, Position start, Car& driver, Position other_start, Car& other)
{
    const double length = track.length();
    const double gap = std::remainder(start.progress - other_start.progress, length);
    const double end_gap = gap + (driver.progress - start.progress) - (other.progress - other_start.progress);
    Crossing crossing;
    if (!clip_axis(start.lateral - other_start.lateral, driver.lateral - other.lateral,
                   -2 * kCarHalfWidth, 2 * kCarHalfWidth, true, crossing) ||
        !clip_axis(gap, end_gap, -kCarLength, kCarLength, false, crossing) ||
        crossing.time < 0)
        return false;

    if (std::abs(driver.effective_height() - other.effective_height()) / 65536.0 > kCarHeight)
        return false;
    if (crossing.side) {
        const double correction = crossing.boundary - (driver.lateral - other.lateral);
        driver.lateral = std::clamp(driver.lateral + correction / 2,
                                    -double(kLateralLimit), double(kLateralLimit));
        other.lateral = driver.lateral - crossing.boundary;
        if (driver.protection_ticks <= 0) driver.speed -= driver.speed / 8;
        if (other.protection_ticks <= 0) other.speed -= other.speed / 8;
    } else {
        const bool driver_behind = crossing.boundary < 0;
        Car& behind = driver_behind ? driver : other;
        Car& ahead = driver_behind ? other : driver;
        behind.progress -= std::abs(end_gap - crossing.boundary);
        const uint32_t behind_speed = behind.speed;
        const uint32_t ahead_speed = ahead.speed;
        const uint32_t closing_speed = behind_speed - std::min(behind_speed, ahead_speed);
        if (behind.protection_ticks <= 0) {
            behind.speed = ahead.protection_ticks > 0 ? 0u : (std::min(behind_speed, ahead_speed) * 3 / 4);
        }
        if (ahead.protection_ticks <= 0) {
            ahead.speed = behind.protection_ticks > 0 ? (ahead_speed >> 1) : (ahead_speed + closing_speed / 4);
        }
    }
    return true;
}
}  // namespace

const Car* resolve_collisions(RaceSimulation& sim, const std::array<Position, cars>& previous,
                              uint32_t speed_before_contact)
{
    resolve_moving_contacts(sim);

    Car& driver = sim.field[sim.player];
    if (driver.recovering()) {
        sim.collision.blocked_ahead = false;
        sim.collision.on_bump = false;
        sim.collision.last_contact.reset();
        driver.contact_ticks = 0;
        return nullptr;
    }
    resolve_bonus_pickup(sim, previous[sim.player]);
    bool bump = false, low_launch = false;
    unsigned trigger_id = 0;
    scan_first_trigger(sim.track, driver, previous[sim.player], bump, low_launch, trigger_id);
    const bool triggered_bump =
        bump && !sim.collision.on_bump && driver.edge_timer <= 0 &&
        driver.speed >= 0x28000 && !driver.airborne();
    const bool triggered_low =
        low_launch && driver.speed >= 0x28000 && !driver.airborne();
    sim.collision.on_bump = bump;

    std::optional<unsigned> contact;
    if (triggered_bump) {
        driver.pending_launch |= kFlagLaunch;
        driver.contact_ticks = 0;
        RaceEvent ev{};
        ev.kind = RaceEventKind::bump;
        ev.tick = sim.ticks;
        ev.id = trigger_id;
        ev.distance = driver.progress;
        sim.events.push_back(ev);
    } else if (triggered_low) {
        driver.pending_launch |= kFlagLowLaunch;
        driver.contact_ticks = 0;
    } else {
        contact = resolve_track(sim.track, previous[sim.player], driver,
                                sim.collision.blocked_ahead);
        if (contact) {
            if (++driver.contact_ticks >= 16) {
                driver.height_flags |= kFlagRecover;
                driver.contact_ticks = 0;
            }
        } else {
            driver.contact_ticks = 0;
        }
    }

    const Car* other_car = nullptr;
    for (int i = 0; i < cars; ++i) {
        if (i != sim.player && !sim.field[i].recovering() &&
            resolve_car(sim.track, previous[sim.player], driver, previous[i], sim.field[i])) {
            contact = 0x2000u + unsigned(sim.field[i].id);
            other_car = &sim.field[i];
        }
    }
    for (int i = 0; i < cars; ++i) {
        if (i == sim.player || sim.field[i].recovering()) continue;
        for (int j = i + 1; j < cars; ++j) {
            if (j == sim.player || sim.field[j].recovering()) continue;
            resolve_car(sim.track, previous[i], sim.field[i], previous[j], sim.field[j]);
        }
    }
    if (contact && contact != sim.collision.last_contact) {
        RaceEvent ev{};
        ev.kind = RaceEventKind::track_contact;
        ev.tick = sim.ticks;
        ev.id = *contact;
        ev.distance = driver.progress;
        ev.lateral = driver.lateral;
        ev.speed_before = speed_before_contact;
        ev.speed_after = driver.speed;
        sim.events.push_back(ev);
    }
    sim.collision.last_contact = contact;
    return other_car;
}

void record_car_impact(RaceSimulation& sim, const Car* other_car, uint32_t speed_before_contact)
{
    if (!other_car) return;
    const bool started = !sim.car_impact;
    if (started) sim.car_impact = CarImpact{sim.ticks};
    if (speed_before_contact) {
        const Car& driver = sim.field[sim.player];
        // ROAD projects the midpoint in the near-car plane and keeps an animation in progress.
        const double elevation =
            (sim.track.elevation_at(driver.progress) + sim.track.elevation_at(other_car->progress)) / 2;
        sim.car_impact->x = (width - CarImpact::size) / 2 + sim.camera.x +
                            int(std::floor((driver.lateral + other_car->lateral) / 2));
        sim.car_impact->y = 87 + sim.camera.y - int(std::floor(elevation)) - kCarHeight / 2;
        sim.car_impact->visible = true;
    }
    if (started) {
        RaceEvent ev{};
        ev.kind = RaceEventKind::car_impact;
        ev.tick = sim.ticks;
        ev.x = sim.car_impact->x;
        ev.y = sim.car_impact->y;
        ev.flag = sim.car_impact->visible;
        sim.events.push_back(ev);
    }
}

}  // namespace road
