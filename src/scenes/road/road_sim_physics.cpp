#include "road_sim_physics.h"
#include "road_ai.h"
#include "road_collision.h"
#include <algorithm>
#include <cmath>
#include <limits>

extern "C" uint32_t road_next_speed(uint32_t, uint32_t, uint32_t, uint32_t);

namespace road {
namespace {
// ROAD object 1, +0x4ec38, eight car templates of 0x14c bytes.
constexpr CarTuning kTuning[cars] = {
    {458752, 1536, 688128, 12032, 0x100000, 70}, {491520, 1024, 671744, 11264, 0xeb000, 40},
    {458752, 1536, 688128, 12032, 0x100000, 70}, {475136,  848, 688128, 11008, 0xf8000,  1},
    {491520, 1024, 671744, 11264, 0xeb000,  40}, {532480,  768, 704512,  8704, 0xea800, 35},
    {475136,  848, 688128, 11008, 0xf8000,   1}, {524288,  768, 704512,  8704, 0xea800, 35},
};

constexpr int32_t kNoObstacle = std::numeric_limits<int32_t>::max();
constexpr int32_t kVoidAbyssThreshold = -220 * 65536; // 0xff240000

int32_t fixed_mul(int32_t a, int32_t b)
{
    return int32_t((int64_t(a) * int64_t(b)) >> 16);
}

int32_t arc_height(int32_t arc)
{
    return fixed_mul(arc, arc) >> 2;
}

void clear_height_offsets(Car& car)
{
    car.height_offset = 0;
    car.height_correction = 0;
}

void land_at(Car& car, int32_t h)
{
    car.height = h;
    clear_height_offsets(car);
}

void start_fall(Car& car, uint16_t bounces)
{
    car.bounces = bounces;
    car.arc_remaining = 0;
    car.height_flags = (car.height_flags | HeightFlag::descending) & ~HeightFlag::contact;
}

bool past_crest(const TrackData& track, const Car& car)
{
    const int row_idx = int(std::floor(car.progress / section));
    const Segment& row = track.segment_at(row_idx);
    const Segment& prev = track.segment_at(row_idx - 1);
    const Segment& prev2 = track.segment_at(row_idx - 2);
    if (prev.elevation <= prev2.elevation || prev.elevation <= row.elevation)
        return false;
    int elev = row.elevation;
    for (int i = 1; i <= 5; ++i) {
        const Segment& next = track.segment_at(row_idx + i);
        if (elev <= next.elevation)
            return car.speed >= 0x70000u;
        elev = next.elevation;
    }
    return false;
}

void emit_event(std::vector<RaceEvent>& events, RaceEventKind kind, int tick, const Car& car,
                bool flag = false)
{
    RaceEvent ev{};
    ev.kind = kind;
    ev.tick = tick;
    ev.distance = car.progress;
    ev.lateral = car.lateral;
    ev.flag = flag;
    events.push_back(ev);
}

void update_height_contact(const TrackData& track, Car& car, int tick, bool is_player,
                           std::vector<RaceEvent>& events)
{
    if (has_any_flag(car.prev_height_flags, HeightFlag::return_offset)) {
        car.height = car.ground_height;
        return;
    }
    const int32_t effective = car.effective_height();
    const int32_t obstacle = car.object_height;

    if (has_any_flag(car.height_flags, HeightFlag::descending)) {
        if (obstacle != kNoObstacle) {
            if (effective > obstacle)
                return;
            if (effective + 0x2e0000 >= obstacle) {
                car.height_flags |= HeightFlag::contact;
                land_at(car, obstacle);
                return;
            }
        }
        if (car.height_offset)
            car.height += (car.ground_height - car.height) >> 3;
        if (effective > car.ground_height)
            return;
        if (car.vertical_effect) {
            if (effective <= car.vertical_effect) {
                car.height_flags |= HeightFlag::recover | HeightFlag::return_offset;
                if (is_player)
                    emit_event(events, RaceEventKind::recovery_start, tick, car, true);
            }
            return;
        }
        car.height_flags |= HeightFlag::contact;
        land_at(car, car.ground_height);
        return;
    }

    if (has_any_flag(car.height_flags, HeightFlag::ascending)) {
        if (obstacle == kNoObstacle || effective + 0x3e0000 < obstacle)
            car.height += (car.ground_height - car.height) >> 2;
        else if (effective + 0x100000 <= obstacle)
            car.height_flags |= HeightFlag::contact;
        return;
    }

    if (obstacle != kNoObstacle && effective + 0x300000 >= obstacle) {
        if (effective - 0x300000 > obstacle) {
            start_fall(car, 4);
            return;
        }
        car.height = obstacle;
        return;
    }

    if (car.vertical_effect < 0 ||
        (effective > car.ground_height && effective - 0x4e0000 > car.ground_height)) {
        start_fall(car, 4);
    } else if (past_crest(track, car)) {
        start_fall(car, 2);
    } else {
        land_at(car, car.ground_height);
    }
}

void update_edge_rumble(Car& car, const Surface& ground_surf)
{
    if (ground_surf.edge_timer)
        car.edge_timer = int32_t(ground_surf.edge_timer);
    if (car.edge_timer <= 0) {
        car.edge_pulse = false;
        return;
    }
    if (car.lateral >= -380.0 && car.lateral <= 380.0)
        car.edge_timer = 0;
    --car.edge_timer;
    if (++car.edge_phase >= 3) {
        car.edge_phase = 0;
        car.edge_pulse = !car.edge_pulse;
    }
}

void begin_recovery(const TrackData& track, Car& car)
{
    int row_idx = int(std::floor(car.progress / section)) + 1;
    car.recovery_distance = 0x400000;
    const size_t limit = track.rows.size();
    for (size_t step = 0; step < limit; ++step) {
        const Segment& seg = track.segment_at(row_idx);
        if (track.surface_by_code(seg.surface[1]).type == 0)
            break;
        car.recovery_distance += 0x400000;
        ++row_idx;
    }
    car.recovery_delay = 80;
    car.recovery_cycle = 0;
    car.recovery_blink = false;
    car.boost_ticks = 0;
    car.reverse_ticks = 0;
    car.protection_ticks = 0;
    car.turn_drag = 0;
    car.turn_ticks = 0;
    car.turn_force = 0;
    car.lateral_adjustment = 0;
    car.lateral_target = 0;
    car.lateral_timer = 0;
    car.steering_fp = 0;
}

void move_recovering_car(const TrackData& track, Car& car)
{
    if (++car.recovery_cycle >= 8) {
        car.recovery_cycle = 0;
        car.recovery_blink = !car.recovery_blink;
    }
    const int32_t step_fp = std::min(car.recovery_distance >> 5, 4 << 16);
    car.progress += step_fp / 65536.0;
    car.recovery_distance -= step_fp;

    const double target_dist = car.progress + car.recovery_distance / 65536.0;
    const double target = double(track.segment_at(int(std::floor(target_dist / section))).recovery_lateral);
    if (car.lateral >= target - 2.0 && car.lateral <= target + 2.0 &&
        (car.recovery_distance >> 16) <= 0) {
        car.height_flags &= ~(HeightFlag::recover | HeightFlag::return_offset);
        car.recovery_blink = false;
        return;
    }
    car.lateral += (target - car.lateral) / 30.0;
}

void update_ramp_and_recovery(const TrackData& track, Car& car, const Surface& active,
                              uint32_t& flags, int tick, bool is_player,
                              std::vector<RaceEvent>& events)
{
    const uint32_t desired = uint32_t(active.water_depth) << 16;
    if (desired) {
        if (car.water_depth != desired) {
            flags &= ~kJump;
            if (!car.airborne()) {
                const uint32_t step = std::max<uint32_t>(car.speed >> 4, 0x4000u);
                car.water_depth = std::min(desired, car.water_depth + step);
            }
        }
    } else if (car.water_depth) {
        const uint32_t step = car.recovering() ? 0x10000u : (car.speed >> 2);
        car.water_depth = car.water_depth > step ? car.water_depth - step : 0u;
    }

    if (!car.recovering())
        return;

    if (!has_any_flag(car.prev_height_flags, HeightFlag::recover)) {
        begin_recovery(track, car);
        if (is_player && !has_any_flag(car.height_flags, HeightFlag::return_offset))
            emit_event(events, RaceEventKind::recovery_start, tick, car, false);
    }

    if (has_any_flag(car.height_flags, HeightFlag::return_offset)) {
        if (!has_any_flag(car.prev_height_flags, HeightFlag::return_offset)) {
            car.height_offset = 0;
            car.height_correction = -car.vertical_effect;
        }
        car.height_correction -= 2 << 16;
        if (car.height_correction <= 0)
            car.height_correction = 0;
        car.height_flags =
            (car.height_flags & ~(HeightFlag::ascending | HeightFlag::descending | HeightFlag::jump)) |
            HeightFlag::contact;
        car.arc_remaining = 0;
    }

    car.steer = 0;
    car.speed = 0;
    flags = 3;
    --car.recovery_delay;
    if (!car.airborne() && car.recovery_delay < 0)
        move_recovering_car(track, car);
}

void update_air_and_jump(Car& car, uint32_t flags, const Surface& active,
                         int tick, bool is_player, std::vector<RaceEvent>& events)
{
    constexpr int32_t kArcStep = 0x8000;
    const HeightFlag launch_flags = car.pending_launch;
    car.pending_launch = HeightFlag::none;

    if (has_any_flag(car.height_flags, HeightFlag::ascending)) {
        if (!has_any_flag(car.height_flags, HeightFlag::contact)) {
            car.height_offset = arc_height(car.arc_initial) - arc_height(car.arc_remaining);
            car.arc_remaining -= kArcStep;
        }
        if (has_any_flag(car.height_flags, HeightFlag::contact) || car.arc_remaining < 0) {
            car.arc_remaining = 0;
            car.height_flags =
                (car.height_flags & ~(HeightFlag::ascending | HeightFlag::contact)) | HeightFlag::descending;
        }
        return;
    }

    if ((car.height_flags & (HeightFlag::descending | HeightFlag::return_offset)) == HeightFlag::descending) {
        if (!has_any_flag(car.height_flags, HeightFlag::contact)) {
            car.height_correction = arc_height(car.arc_remaining);
            car.arc_remaining += kArcStep;
            return;
        }
        car.height_flags &= ~HeightFlag::descending;
        land_at(car, car.effective_height());
        if (is_player)
            emit_event(events, RaceEventKind::jump_land, tick, car);
        if (active.water_depth)
            car.bounces = 1;
        if (car.arc_remaining <= 0x180000 && car.bounces > 0)
            --car.bounces;
        if (!car.bounces) {
            car.height_flags |= HeightFlag::contact;
            return;
        }
        const int32_t half = car.arc_remaining >> 1;
        car.arc_initial = car.arc_remaining = half - (half >> 2);
        car.height_flags = (car.height_flags | HeightFlag::ascending) & ~HeightFlag::contact;
        return;
    }

    const HeightFlag launch = launch_flags & HeightFlag::launch_mask;
    const bool has_launch = has_any_flag(launch, HeightFlag::launch_mask);
    if ((has_launch || (flags & kJump)) && car.speed > 0) {
        const auto& spec = car_tuning(car.id);
        car.bounces = 3;
        const uint32_t top_ref = (is_player || car.ai_live_pace == 0) ? spec.top : car.ai_live_pace;
        const int32_t divisor = std::max<int32_t>(1, int32_t(top_ref >> 16));
        const uint32_t doubled = std::min(car.speed * 2u, top_ref);
        const int32_t ratio = int32_t(doubled / uint32_t(divisor));
        int32_t factor = int32_t(is_player ? spec.base_launch : kAiBaseLaunch);
        if (has_launch) {
            if (has_any_flag(launch, HeightFlag::low_launch) && !has_any_flag(launch, HeightFlag::launch)) {
                factor >>= 2;
            } else {
                car.speed >>= 1;
                factor >>= 1;
            }
        }
        clear_height_offsets(car);
        car.arc_initial = car.arc_remaining = fixed_mul(ratio, factor);
        car.height_flags = (car.height_flags | HeightFlag::ascending) & ~HeightFlag::contact;
        if (is_player)
            emit_event(events, RaceEventKind::jump_takeoff, tick, car, !has_launch);
    }
}

void update_surface_spray(const TrackData& track, Car& car)
{
    const auto& row = track.segment_at(int(std::floor(car.progress / section)));
    const Surface surface = track.surface_at(row, car.lateral);
    car.spray = TyreSpray::none;
    if (!track.dust_enabled || !car.speed || !car.grounded || car.recovering())
        return;
    // The original spray pulses for sixteen moving ticks and rests for four.
    if (car.spray_timer > 0) car.spray = surface.spray;
    if (--car.spray_timer <= -4) car.spray_timer = 16;
}

int32_t approach_zero_i32(int32_t value, int32_t step)
{
    if (value <= 0) {
        value += step;
        return value > 0 ? 0 : value;
    }
    value -= step;
    return value < 0 ? 0 : value;
}

void clear_turn_drag(Car& car)
{
    car.speed = car.speed > car.turn_drag ? (car.speed - car.turn_drag) : 0u;
    car.turn_drag = 0;
    car.turn_ticks = 0;
    car.turn_force = 0;
}

void update_player_steering(Car& car, uint32_t& flags, const CarTuning& spec,
                            const Surface& active, uint32_t limit_speed, uint32_t rate)
{
    const int32_t ratio = int32_t((int64_t(car.speed) << 16) / int32_t(spec.top));
    int32_t limit = int32_t(spec.turn);
    if (!(flags & kAccelerate)) {
        limit += limit >> 2;
    }
    car.turn_limit = limit;
    const int32_t inc = int32_t((int64_t(ratio) * int64_t(int32_t(spec.turn_rate))) >> 16);
    car.turn_increment = std::min<int32_t>(inc, int32_t(spec.turn_rate));

    if (car.speed < car.turn_drag) {
        car.turn_drag = car.speed;
    }

    const int surface_key = int(active.id & 0xffu) |
                            ((int(active.turn_drag_divisor) >> 12) << 8) |
                            ((int(active.turn_delay_factor) >> 12) << 20);
    if (car.prev_surface_key != surface_key) {
        car.lateral_adjustment = 0;
        car.lateral_target = 0;
        car.lateral_timer = 0;
        car.prev_surface_key = surface_key;
    }
    if (car.lateral_timer != 0) {
        car.lateral_timer = approach_zero_i32(car.lateral_timer, 0x10000);
        car.lateral_adjustment = car.lateral_target - car.steering_fp;
    } else if (car.lateral_adjustment != 0) {
        car.lateral_adjustment = approach_zero_i32(car.lateral_adjustment, 0x2000);
    }

    if (car.speed == 0) {
        car.steering_fp = 0;
        clear_turn_drag(car);
        car.steer = 0.0;
        car.prev_input_flags = flags;
        return;
    }

    uint32_t direction = flags & (kLeft | kRight);
    if (direction == (kLeft | kRight)) {
        flags &= ~(kLeft | kRight);
        direction = 0;
    }
    const int32_t step = std::max<int32_t>(0x51e, car.turn_increment);
    if (!direction) {
        clear_turn_drag(car);
        car.steering_fp = approach_zero_i32(car.steering_fp, step);
    } else {
        // Release the old steering lock before applying the opposite direction.
        if ((direction == kLeft && car.steering_fp > 0) ||
            (direction == kRight && car.steering_fp < 0)) {
            car.steering_fp = 0;
        }
        int32_t steering = car.steering_fp;
        int32_t steer_limit = car.turn_limit;
        bool past_limit = false;
        if (direction == kLeft) {
            steering -= step;
            steer_limit = -steer_limit;
            past_limit = steering < steer_limit;
        } else {
            steering += step;
            past_limit = steering > steer_limit;
        }
        if (past_limit) {
            steering = steer_limit;
        }
        const bool same_dir = (car.prev_input_flags & direction) != 0;
        if (past_limit && same_dir && int32_t(car.speed) >= int32_t(limit_speed) - 0x28000) {
            ++car.turn_ticks;
            const int16_t delay = int16_t(
                (int64_t(spec.base_turn_delay) * int64_t(active.turn_delay_factor)) >> 16);
            if (int16_t(car.turn_ticks) >= delay) {
                car.turn_force = -steering;
                const uint32_t scaled_rate = uint32_t(
                    (uint64_t(rate) << 16) / uint32_t(std::max<int32_t>(1, active.turn_drag_divisor)));
                const uint32_t max_drag = car.speed >> 2;
                car.turn_drag = std::min(car.turn_drag + scaled_rate, max_drag);
            }
        } else {
            clear_turn_drag(car);
        }
        if (!same_dir) {
            car.lateral_target = steering + car.lateral_adjustment;
            car.lateral_adjustment = 0;
            car.lateral_timer = int32_t(
                (int64_t(0x1e0000) * int64_t(active.turn_drag_divisor)) >> 16);
        }
        car.steering_fp = steering;
    }
    car.steer = double(car.steering_fp) / 65536.0;
    car.prev_input_flags = flags;
}
}  // namespace

const CarTuning& car_tuning(int driver_id)
{
    return kTuning[driver_id];
}

int steer_direction(uint32_t input)
{
    return int(bool(input & kRight)) - int(bool(input & kLeft));
}

void step_countdown_preview(RaceSimulation& sim)
{
    const auto& spec = car_tuning(sim.field[sim.player].id);
    sim.start_preview = road_next_speed(sim.start_preview, spec.rate, spec.top, sim.input);
}

void sample_ground(const TrackData& track, Car& car)
{
    const int32_t pos = int32_t(std::floor(car.progress));
    const int row_idx = int(std::floor(car.progress / section));
    const int rem = ((pos % section) + section) % section;
    const int current_h = track.segment_at(row_idx).elevation;
    const int before_h = track.segment_at(row_idx - 1).elevation;
    const int after_h = track.segment_at(row_idx + 1).elevation;

    const int32_t prev_slope = int32_t(uint32_t(current_h - before_h) << 24) / 64;
    const int32_t next_slope = int32_t(uint32_t(after_h - current_h) << 24) / 64;
    const int32_t slope_step = int32_t((uint32_t(next_slope) - uint32_t(prev_slope)) * uint32_t(rem)) / 64;
    car.ground_slope = int32_t(uint32_t(prev_slope) + uint32_t(slope_step)) >> 8;

    const int32_t current_fp = int32_t(uint32_t(current_h) << 16);
    const int32_t next_fp = int32_t(uint32_t(after_h) << 16);
    const int64_t height_step = int64_t(next_fp - current_fp) * rem / 64;
    car.ground_height = int32_t(uint32_t(current_fp) + uint32_t(height_step));
}

void sample_object_surface(const TrackData& track, Car& car)
{
    car.object_height = kNoObstacle;
    car.object_slope = 0;
    const int32_t dist_i = int32_t(std::floor(car.progress));
    const int base_row = int(std::floor(car.progress / section));
    const int32_t car_distance = (((dist_i % section) + section) % section) + 64;

    bool has_ahead = false, has_behind = false;
    int32_t ahead_dist = kNoObstacle, ahead_lat = 0, ahead_height = 0, ahead_left = 0, ahead_right = 0;
    int32_t behind_dist = std::numeric_limits<int32_t>::min(), behind_height = 0;

    for (int offset = 128; offset >= 0; offset -= 64) {
        const int row_idx = base_row - 1 + (offset / 64);
        const Segment& seg = track.segment_at(row_idx);
        const Segment& next_seg = track.segment_at(row_idx + 1);
        for (const auto& pt : track.decks[seg.group]) {
            const int32_t d = offset + pt.z;
            const int32_t pt_height = seg.elevation + ((next_seg.elevation - seg.elevation) * pt.z) / 64 - pt.height;
            if (d >= car_distance) {
                if (!has_ahead || d < ahead_dist) {
                    has_ahead = true;
                    ahead_dist = d;
                    ahead_lat = pt.lateral;
                    ahead_height = pt_height;
                    ahead_left = pt.left;
                    ahead_right = pt.right;
                }
            } else if (!has_behind || d >= behind_dist) {
                has_behind = true;
                behind_dist = d;
                behind_height = pt_height;
            }
        }
    }
    if (!has_ahead || !has_behind)
        return;

    const int32_t gap = ahead_dist - behind_dist;
    if (gap <= 0 || gap >= 32 ||
        ahead_lat + ahead_left > int32_t(car.lateral) + kCarHalfWidth ||
        ahead_lat + ahead_right < int32_t(car.lateral) - kCarHalfWidth)
        return;

    const int32_t diff = int32_t(uint32_t(ahead_height - behind_height) << 16);
    car.object_slope = diff / gap;
    car.object_height = int32_t(uint32_t(behind_height) << 16) +
                        car.object_slope * (car_distance - behind_dist);
}

std::array<Position, cars> step_vehicles(RaceSimulation& sim)
{
    std::array<Position, cars> previous{};
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        previous[i] = {car.lateral, car.progress};
        const bool human = sim.is_human_car(i);
        const auto& spec = car_tuning(car.id);

        sample_ground(sim.track, car);
        update_height_contact(sim.track, car, sim.ticks, human, sim.events);

        const int segment_index = int(std::floor(car.progress / section));
        const Segment& row = sim.track.segment_at(segment_index);
        const Surface ground_surf = sim.track.surface_at(row, car.lateral);
        update_edge_rumble(car, ground_surf);

        const int32_t effective = car.effective_height();
        car.vertical_effect = (effective < -0x3e0000 || ground_surf.type == 2) ? kVoidAbyssThreshold : 0;
        car.grounded = (effective - car.ground_height) < 0x20000;
        const Surface active = car.grounded ? ground_surf : TrackData::airborne_surface();

        uint32_t flags = human ? sim.human_buttons(i) : ai_input(sim, i);
        if (human && car.reverse_ticks > 0 && (flags & (kLeft | kRight)) != (kLeft | kRight)) {
            const uint32_t swapped = ((flags & kLeft) ? kRight : 0u) | ((flags & kRight) ? kLeft : 0u);
            flags = (flags & ~(kLeft | kRight)) | swapped;
        }
        if (sim.weapons.quake_owner >= 0 && i != sim.weapons.quake_owner)
            flags |= kJump;

        const uint32_t base_top = (human || car.ai_live_pace == 0) ? spec.top : car.ai_live_pace;
        const uint32_t base_rate = human ? spec.rate : kAiBaseRate;
        const double factor = active.speed_factor;
        int32_t limit_fp = int32_t((int64_t(int32_t(factor * 65536.0)) * int32_t(base_top)) >> 16);
        int32_t rate_fp = int32_t((int64_t(int32_t(factor * 65536.0)) * int32_t(base_rate)) >> 16);
        if (car.boost_ticks > 0) {
            limit_fp += limit_fp >> 2;
            rate_fp += rate_fp;
        }
        if (car.grounded) {
            limit_fp -= car.ground_slope >> 1;
            const int32_t slope_adj = car.ground_slope >> 8;
            rate_fp += (flags & kAccelerate) ? -slope_adj : slope_adj;
        }
        const uint32_t limit_speed = uint32_t(std::max<int32_t>(65536, limit_fp));
        const uint32_t rate = uint32_t(std::max<int32_t>(128, rate_fp));

        if (human && i == sim.player) {
            if (sim.start_boost_ticks > 0) --sim.start_boost_ticks;
            if (sim.start_slow_ticks > 0) --sim.start_slow_ticks;
            if (sim.start_preview >= 0xf000u) {
                const uint32_t prev_val = sim.start_preview;
                const bool is_boost = prev_val <= 0x12000u;
                if (is_boost) sim.start_boost_ticks = 200;
                else sim.start_slow_ticks = 200;
                RaceEvent ev{};
                ev.kind = RaceEventKind::rocket_start;
                ev.tick = sim.ticks;
                ev.id = prev_val;
                ev.flag = is_boost;
                sim.events.push_back(ev);
            }
            sim.start_preview = 0;
        }

        const bool was_airborne = car.airborne();
        update_ramp_and_recovery(sim.track, car, active, flags, sim.ticks, human, sim.events);
        update_air_and_jump(car, flags, active, sim.ticks, human, sim.events);

        if (!car.recovering()) {
            const DriverCommand cmd = sample_driver_command(sim, i, limit_speed);
            if (!was_airborne) {
                if (!cmd.button_steering && car.speed > limit_speed) {
                    flags &= ~kAccelerate;
                }
                uint32_t speed_rate = rate;
                if (cmd.button_steering && i == sim.player && (flags & kAccelerate)) {
                    if (sim.start_boost_ticks > 0) speed_rate <<= 2;
                    if (sim.start_slow_ticks > 0) speed_rate = std::max<uint32_t>(1u, speed_rate >> 2);
                }
                car.speed = road_next_speed(car.speed, speed_rate, limit_speed, flags);

                if (cmd.button_steering) {
                    update_player_steering(car, flags, spec, active, limit_speed, rate);
                }
            } else {
                if (cmd.button_steering) {
                    if (car.speed < car.turn_drag) car.turn_drag = car.speed;
                    clear_turn_drag(car);
                    car.prev_input_flags = flags;
                }
                if (car.speed > limit_speed) {
                    car.speed -= std::min(rate, car.speed - limit_speed);
                }
            }

            if (cmd.button_steering) {
                const uint32_t net_speed = car.speed > car.turn_drag ? (car.speed - car.turn_drag) : 0u;
                const double base_advance = net_speed / 65536.;
                const double turn = std::remainder(sim.track.heading_at(car.progress + base_advance) -
                                                   sim.track.heading_at(car.progress), 6.283185307179586);
                const int32_t curve_fp = int32_t(std::llround(turn * 94.0 * 65536.0));
                const int32_t steer_net_fp = car.turn_force + car.lateral_adjustment + car.steering_fp;
                const uint32_t drift_abs = uint32_t(std::abs(int64_t(curve_fp) - int64_t(steer_net_fp)));
                const uint32_t penalty = uint32_t((uint64_t(drift_abs) * uint64_t(net_speed >> 16)) >> 5);
                const double advance = net_speed > penalty ? double(net_speed - penalty) / 65536.0 : 0.0;
                double lat_move = double(steer_net_fp) / 65536.0;
                const bool blocked = car.blocked_ahead || (i == sim.player && sim.collision.blocked_ahead);
                // Keep steering effective while the obstacle holds the car at low speed.
                if (!was_airborne && blocked && steer_direction(flags) &&
                    (flags & kAccelerate) && std::abs(lat_move) < 2)
                    lat_move = steer_direction(flags) * 2.;
                car.lateral = std::clamp(car.lateral + lat_move - turn * 94.,
                                         -double(kLateralLimit), double(kLateralLimit));
                car.progress += advance;
            } else {
                const double advance = car.speed / 65536.;
                const double turn = std::remainder(sim.track.heading_at(car.progress + advance) -
                                                   sim.track.heading_at(car.progress), 6.283185307179586);
                double lat_step = cmd.lateral_step;
                if (car.reverse_ticks > 0)
                    lat_step = -lat_step;
                car.lateral = std::clamp(car.lateral + lat_step,
                                         -double(kLateralLimit), double(kLateralLimit));
                car.steer = std::clamp(lat_step * 0.5 + turn * 12.0,
                                       -car.steering_limit, car.steering_limit);
                car.progress += advance;
            }
        }
        sample_object_surface(sim.track, car);
        car.prev_height_flags = car.height_flags;
    }
    return previous;
}

void step_surfaces_and_laps(RaceSimulation& sim)
{
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        const TyreSpray before_spray = car.spray;
        update_surface_spray(sim.track, car);
        if (i == sim.player && car.spray != TyreSpray::none && car.spray != before_spray) {
            RaceEvent ev{};
            ev.kind = RaceEventKind::tyre_spray;
            ev.tick = sim.ticks;
            ev.spray = car.spray;
            ev.distance = car.progress;
            ev.lateral = car.lateral;
            sim.events.push_back(ev);
        }
        if (car.lap >= 1 && car.finish_rank < 0) {
            ++car.race_ticks;
            ++car.lap_ticks;
        }
        const int lap = int(car.progress / sim.track.length());
        if (lap > car.lap) {
            if (car.lap >= 1 && car.finish_rank < 0 && (car.best_lap == 0 || car.lap_ticks < car.best_lap))
                car.best_lap = car.lap_ticks;
            car.lap_start = unsigned(sim.ticks);
            car.lap_ticks = 0;
            car.lap = lap;
            car.last_bonus = UINT32_MAX;
            if (lap > sim.limit && car.finish_rank < 0 && sim.finish_status != 2)
                car.finish_rank = sim.finished_count++;
            if (i == sim.player) {
                RaceEvent ev{};
                ev.kind = RaceEventKind::lap_advance;
                ev.tick = sim.ticks;
                ev.id = unsigned(lap);
                ev.flag = (car.finish_rank >= 0);
                sim.events.push_back(ev);
            }
        }
    }
    const Car& driver = sim.field[sim.player];
    if (driver.finish_rank >= 0) {
        sim.rank = driver.finish_rank + 1;
    } else {
        sim.rank = 1;
        for (const auto& other : sim.field) {
            if (other.progress > driver.progress) ++sim.rank;
        }
    }
}

}  // namespace road
