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
            if (object.kind != ObjectKind::solid && object.kind != ObjectKind::wall) continue;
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
    ObjectKind best_kind = ObjectKind::none;
    unsigned best_id = 0;
    for (int row = first_row; row <= last_row; ++row) {
        for (const auto& object : track.obstacles[track.segment_at(row).group]) {
            if (object.kind == ObjectKind::bonus_box) continue;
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
    bump_hit = (best_kind == ObjectKind::bump);
    low_launch_hit = (best_kind == ObjectKind::low_launch);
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
            if (!obj.alive || std::holds_alternative<Fragment>(obj.state) ||
                std::holds_alternative<ExplosionFx>(obj.state) || obj.id >= desc_count)
                continue;
            if (obj.owner_car == i && obj.spawn_grace_ticks > 0)
                continue;
            const ObjectDescriptor& desc = sim.track.object_descriptors[obj.id];
            if (desc.kind != ObjectKind::drifting_prop &&
                desc.kind != ObjectKind::breakable_prop &&
                desc.kind != ObjectKind::weapon_hazard)
                continue;
            if (desc.kind != ObjectKind::weapon_hazard && std::holds_alternative<ShatterPending>(obj.state))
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
            const auto previous_launch = c.pending_launch;
            const auto previous_reverse = c.items.reverse_ticks;
            const WeaponHazardSpec* hazard_spec = nullptr;
            bool emit_contact = true;
            if (desc.kind == ObjectKind::drifting_prop) {
                if (c.items.protection_ticks <= 0 && c.speed >= 0x18000u)
                    c.pending_launch |= HeightFlag::launch;
                obj.owner_car = static_cast<int8_t>(i);
                obj.spawn_grace_ticks = kDefaultSpawnGraceTicks;
                obj.state = DriftingProp{
                    int32_t(c.steer * 40.0 * 65536.0),
                    int32_t(c.speed) * 70,
                    0,
                    0,
                };
            } else if (desc.kind == ObjectKind::breakable_prop) {
                if (c.items.protection_ticks <= 0)
                    c.pending_launch |= HeightFlag::launch;
                obj.owner_car = static_cast<int8_t>(i);
                obj.state = ShatterPending{desc.param, int32_t(c.speed)};
            } else {
                hazard_spec = find_weapon_hazard_spec(static_cast<WeaponHazardParam>(desc.param));
                const HazardContactAction action =
                    hazard_spec ? hazard_spec->action : HazardContactAction::none;
                switch (action) {
                case HazardContactAction::shatter_and_recover:
                    obj.state = ShatterPending{0, int32_t(c.speed >> 1)};
                    if (c.items.protection_ticks <= 0) {
                        c.height_flags |= HeightFlag::recover;
                        record_weapon_hit(sim.field, obj.owner_car, i);
                    }
                    break;
                case HazardContactAction::homing_threshold_recover:
                    emit_contact = false;
                    if (const auto* homing = std::get_if<HomingProjectile>(&obj.state)) {
                        const int32_t threshold = homing->initial_gap >> 1;
                        if (homing->gap <= threshold) {
                            emit_contact = true;
                            if (c.items.protection_ticks <= 0) {
                                c.height_flags |= HeightFlag::recover;
                                record_weapon_hit(sim.field, obj.owner_car, i);
                            }
                        }
                    }
                    break;
                case HazardContactAction::trigger_reverse_steer:
                    if (auto* mine = std::get_if<WaveMine>(&obj.state))
                        mine->triggered = true;
                    if (c.items.protection_ticks <= 0) {
                        c.items.reverse_ticks = hazard_spec->duration_ticks;
                        record_weapon_hit(sim.field, obj.owner_car, i);
                    }
                    break;
                case HazardContactAction::none:
                    emit_contact = false;
                    break;
                }
            }
            if (emit_contact) {
                RaceEvent ev{};
                ev.kind = RaceEventKind::moving_contact;
                ev.tick = sim.race.ticks;
                ev.id = obj.id;
                ev.distance = obj.distance;
                ev.lateral = obj.lateral;
                ev.attacker = obj.owner_car;
                ev.victim = static_cast<int8_t>(i);
                ev.penalized = c.recovering() || c.pending_launch != previous_launch ||
                               c.items.reverse_ticks > previous_reverse;
                ev.flag = (desc.kind == ObjectKind::breakable_prop ||
                           (hazard_spec && hazard_spec->shatter_event_flag));
                sim.events.push_back(ev);
            }
            break;
        }
    }
}

void resolve_bonus_pickup(RaceSimulation& sim, int car_index, Position from)
{
    Car& driver = sim.field[car_index];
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
            if (object.kind != ObjectKind::bonus_box) continue;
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
            if (try_pickup_bonus(sim, car_index, box_uid))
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
        if (driver.items.protection_ticks <= 0) driver.speed -= driver.speed / 8;
        if (other.items.protection_ticks <= 0) other.speed -= other.speed / 8;
    } else {
        const bool driver_behind = crossing.boundary < 0;
        Car& behind = driver_behind ? driver : other;
        Car& ahead = driver_behind ? other : driver;
        behind.progress -= std::abs(end_gap - crossing.boundary);
        const uint32_t behind_speed = behind.speed;
        const uint32_t ahead_speed = ahead.speed;
        const uint32_t closing_speed = behind_speed - std::min(behind_speed, ahead_speed);
        if (behind.items.protection_ticks <= 0) {
            behind.speed = ahead.items.protection_ticks > 0 ? 0u : (std::min(behind_speed, ahead_speed) * 3 / 4);
        }
        if (ahead.items.protection_ticks <= 0) {
            ahead.speed = behind.items.protection_ticks > 0 ? (ahead_speed >> 1) : (ahead_speed + closing_speed / 4);
        }
    }
    return true;
}
}  // namespace

CollidingPairList resolve_collisions(RaceSimulation& sim, const std::array<Position, cars>& previous,
                                     const std::array<uint32_t, cars>& speeds_before)
{
    Car& driver = sim.field[sim.player];
    const auto previous_contact = driver.contact.last;
    const bool was_blocked = driver.contact.blocked_ahead;
    // Sample after normal acceleration/braking, immediately before resolving hits.
    const uint32_t player_speed = driver.speed;
    const bool moving = player_speed != 0 && !driver.recovering();
    resolve_moving_contacts(sim);

    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        if (car.recovering()) {
            car.contact = {};
            continue;
        }
        if (car.controls.is_human() || car.ai_base_pace > 0)
            resolve_bonus_pickup(sim, i, previous[i]);

        bool bump = false, low_launch = false;
        unsigned trigger_id = 0;
        scan_first_trigger(sim.track, car, previous[i], bump, low_launch, trigger_id);
        const bool triggered_bump =
            bump && !car.contact.on_bump && car.edge_timer <= 0 &&
            car.speed >= 0x28000 && !car.airborne();
        const bool triggered_low =
            low_launch && car.speed >= 0x28000 && !car.airborne();
        if (triggered_bump || triggered_low) {
            car.contact = {};
            car.pending_launch |= triggered_bump ? HeightFlag::launch : HeightFlag::low_launch;
        }
        car.contact.on_bump = bump;
        if (triggered_bump) {
            RaceEvent ev{};
            ev.kind = (i == sim.player) ? RaceEventKind::bump : RaceEventKind::rival_track_contact;
            ev.tick = sim.race.ticks;
            ev.id = trigger_id;
            ev.distance = car.progress;
            ev.lateral = car.lateral;
            ev.victim = static_cast<int8_t>(i);
            ev.flag = true;
            sim.events.push_back(ev);
        } else if (!triggered_low) {
            std::optional<unsigned> track_contact =
                resolve_track(sim.track, previous[i], car, car.contact.blocked_ahead);
            if (track_contact) {
                if (++car.contact.ticks >= 16) {
                    car.height_flags |= HeightFlag::recover;
                    car.contact.ticks = 0;
                }
                if (i != sim.player && track_contact != car.contact.last) {
                    RaceEvent ev{};
                    ev.kind = RaceEventKind::rival_track_contact;
                    ev.tick = sim.race.ticks;
                    ev.id = *track_contact;
                    ev.distance = car.progress;
                    ev.lateral = car.lateral;
                    ev.speed_before = speeds_before[i];
                    ev.speed_after = car.speed;
                    ev.victim = static_cast<int8_t>(i);
                    sim.events.push_back(ev);
                }
            } else {
                car.contact.ticks = 0;
            }
            car.contact.last = track_contact;
        }
    }

    CollidingPairList colliding_pairs{};
    std::optional<unsigned> player_contact = driver.contact.last;
    if (!driver.recovering()) {
        for (int i = 0; i < cars; ++i) {
            if (i != sim.player && !sim.field[i].recovering() &&
                resolve_car(sim.track, previous[sim.player], driver, previous[i], sim.field[i])) {
                player_contact = 0x2000u + unsigned(sim.field[i].id);
                colliding_pairs.push(sim.player, i);
            }
        }
    } else {
        driver.contact.last.reset();
    }

    for (int i = 0; i < cars; ++i) {
        if (i == sim.player || sim.field[i].recovering()) continue;
        for (int j = i + 1; j < cars; ++j) {
            if (j == sim.player || sim.field[j].recovering()) continue;
            if (resolve_car(sim.track, previous[i], sim.field[i], previous[j], sim.field[j])) {
                colliding_pairs.push(i, j);
            }
        }
    }

    if (!driver.recovering()) {
        if (player_contact && player_contact != previous_contact) {
            RaceEvent ev{};
            ev.kind = RaceEventKind::track_contact;
            ev.tick = sim.race.ticks;
            ev.id = *player_contact;
            ev.distance = driver.progress;
            ev.lateral = driver.lateral;
            ev.speed_before = player_speed;
            ev.speed_after = driver.speed;
            ev.victim = static_cast<int8_t>(sim.player);
            sim.events.push_back(ev);
        }
        driver.contact.last = player_contact;
    }
    // A front block retains 1/4 speed; forced recovery zeros it next tick.
    // Holding the throttle against the same stopped car isn't another impact.
    const bool stopped = driver.speed == 0 && (player_contact != previous_contact || speeds_before[sim.player] != 0);
    if (moving && !was_blocked && (stopped || driver.contact.blocked_ahead || driver.recovering())) {
        RaceEvent ev{};
        ev.kind = RaceEventKind::collision_stop;
        ev.tick = sim.race.ticks;
        ev.victim = static_cast<int8_t>(sim.player);
        ev.speed_before = player_speed;
        ev.speed_after = driver.speed;
        sim.events.push_back(ev);
    }
    return colliding_pairs;
}

void record_car_impacts(RaceSimulation& sim, const CollidingPairList& pairs,
                        const std::array<uint32_t, cars>& speeds_before)
{
    const double track_len = double(sim.track.length());
    for (size_t k = 0; k < pairs.count; ++k) {
        const auto [a, b] = pairs.pairs[k];
        CarImpact* slot = nullptr;
        for (CarImpact& candidate : sim.car_impacts) {
            if (candidate.active && candidate.car_a == a && candidate.car_b == b) {
                slot = &candidate;
                break;
            }
        }
        const bool started = (slot == nullptr);
        if (started) {
            for (CarImpact& candidate : sim.car_impacts) {
                if (!candidate.active) {
                    slot = &candidate;
                    break;
                }
            }
            if (!slot) {
                slot = &*std::min_element(
                    sim.car_impacts.begin(), sim.car_impacts.end(),
                    [](const CarImpact& lhs, const CarImpact& rhs) { return lhs.start_tick < rhs.start_tick; });
            }
            *slot = CarImpact{};
            slot->start_tick = sim.race.ticks;
            slot->car_a = a;
            slot->car_b = b;
            slot->active = true;
        }

        const Car& car_a = sim.field[a];
        const Car& car_b = sim.field[b];
        const double delta = track_len > 0.0 ? std::remainder(car_b.progress - car_a.progress, track_len)
                                             : (car_b.progress - car_a.progress);
        slot->progress = car_a.progress + 0.5 * delta;
        slot->lateral = 0.5 * (car_a.lateral + car_b.lateral);
        slot->height_fp = int32_t((int64_t(car_a.effective_height()) + int64_t(car_b.effective_height())) / 2);

        const bool involves_player = (a == sim.player || b == sim.player);
        const bool moving = involves_player ? (speeds_before[sim.player] > 0)
                                            : (speeds_before[a] > 0 || speeds_before[b] > 0);
        if (moving) {
            const double elevation =
                (sim.track.elevation_at(car_a.progress) + sim.track.elevation_at(car_b.progress)) / 2.0;
            slot->x = (width - CarImpact::size) / 2 + sim.camera.x + int(std::floor(slot->lateral));
            slot->y = 87 + sim.camera.y - int(std::floor(elevation)) - kCarHeight / 2;
            slot->visible = true;
        }

        if (started) {
            RaceEvent ev{};
            ev.kind = RaceEventKind::car_impact;
            ev.tick = sim.race.ticks;
            ev.x = slot->x;
            ev.y = slot->y;
            ev.distance = slot->progress;
            ev.lateral = slot->lateral;
            ev.attacker = static_cast<int8_t>(a);
            ev.victim = static_cast<int8_t>(b);
            ev.flag = slot->visible;
            sim.events.push_back(ev);
        }
    }
}

}  // namespace road
