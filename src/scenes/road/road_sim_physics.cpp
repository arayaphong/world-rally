#include "road_sim_physics.h"
#include "road_ai.h"
#include "road_height.h"
#include "road_recovery.h"
#include <algorithm>
#include <cmath>

namespace road {
namespace {
// ROAD object 1, +0x4ec38, eight car templates of 0x14c bytes.
constexpr CarTuning kTuning[cars] = {
    {458752, 1536, 688128, 12032, 0x100000, 70}, {491520, 1024, 671744, 11264, 0xeb000, 40},
    {458752, 1536, 688128, 12032, 0x100000, 70}, {475136,  848, 688128, 11008, 0xf8000,  1},
    {491520, 1024, 671744, 11264, 0xeb000,  40}, {532480,  768, 704512,  8704, 0xea800, 35},
    {475136,  848, 688128, 11008, 0xf8000,   1}, {524288,  768, 704512,  8704, 0xea800, 35},
};

void update_edge_timer(Car& car, const Surface& ground_surf)
{
    if (ground_surf.edge_timer)
        car.edge_timer = int32_t(ground_surf.edge_timer);
    if (car.edge_timer <= 0)
        return;
    if (car.lateral >= -380.0 && car.lateral <= 380.0)
        car.edge_timer = 0;
    --car.edge_timer;
}

void update_surface_spray(const TrackData& track, Car& car)
{
    const auto& row = track.segment_at(row_of(car.progress));
    const Surface surface = track.surface_at(row, car.lateral);
    car.spray = TyreSpray::none;
    if (!track.setup.dust || !car.speed || !car.height.grounded || car.recovering())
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
                            const Surface& active, uint32_t limit_speed, uint32_t rate, int32_t amount)
{
    const int32_t ratio = int32_t((int64_t(car.speed) << 16) / int32_t(spec.top));
    int32_t limit = int32_t(spec.turn);
    if (!(flags & kAccelerate)) {
        limit += limit >> 2;
    }
    car.turn_limit = limit;
    const int32_t inc = fixed_mul(ratio, int32_t(spec.turn_rate));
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
        if (amount < WRF_STEERING_FULL) {
            // A stick chooses where the wheel stops. It turns there no faster than a key would,
            // and only full lock builds up the drag and drift below.
            const int32_t target = fixed_mul(car.turn_limit, amount);
            const int32_t now = std::abs(steering);
            const int32_t next = now > target ? std::max(target, now - step) : std::min(target, now + step);
            steering = direction == kLeft ? -next : next;
        } else if (direction == kLeft) {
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
            const int16_t delay = int16_t(fixed_mul(spec.base_turn_delay, active.turn_delay_factor));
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
            car.lateral_timer = fixed_mul(0x1e0000, active.turn_drag_divisor);
        }
        car.steering_fp = steering;
    }
    car.steer = from_fixed(car.steering_fp);
    car.prev_input_flags = flags;
}

// Speed is 16.16. The race advances one step at a time and handles the
// starting countdown before invoking this calculation.
uint32_t next_speed(uint32_t speed, uint32_t rate, uint32_t limit, uint32_t flags)
{
    if (speed > limit) return speed - std::min(rate, speed - limit);
    if (flags & kAccelerate) {
        speed += rate;
        return int32_t(speed) > int32_t(limit) ? limit : speed;
    }
    speed -= rate;
    if (flags & kBrake) speed -= rate * 3u;
    return int32_t(speed) < 0 ? 0 : speed;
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

void StartState::rev(int driver_id, uint32_t input)
{
    const auto& spec = car_tuning(driver_id);
    preview = next_speed(preview, spec.rate, spec.top, input);
}

uint32_t StartState::launch()
{
    if (boost_ticks > 0) --boost_ticks;
    if (slow_ticks > 0) --slow_ticks;
    const auto revs = preview;
    preview = 0;
    if (revs < 0xf000u) return 0;
    if (revs <= 0x12000u) boost_ticks = 200;
    else slow_ticks = 200;
    return revs;
}

uint32_t StartState::acceleration(uint32_t rate) const
{
    if (boost_ticks > 0) rate <<= 2;
    if (slow_ticks > 0) rate = std::max<uint32_t>(1u, rate >> 2);
    return rate;
}

std::uint32_t top_speed(const Car& car)
{
    return car.controls.is_human() || car.ai_live_pace == 0 ? car_tuning(car.id).top : car.ai_live_pace;
}

std::array<Position, cars> step_vehicles(RaceSimulation& sim)
{
    std::array<Position, cars> previous{};
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        previous[i] = {car.lateral, car.progress};
        const auto cmd = sample_driver_command(sim, i);
        const bool human = cmd.button_steering;
        const auto& spec = car_tuning(car.id);

        sample_ground(sim.track, car);
        touch_ground(sim, car);

        const int segment_index = row_of(car.progress);
        const Segment& row = sim.track.segment_at(segment_index);
        const Surface ground_surf = sim.track.surface_at(row, car.lateral);
        update_edge_timer(car, ground_surf);

        look_below(car, ground_surf);
        const Surface active = car.height.grounded ? ground_surf : TrackData::airborne_surface();

        uint32_t flags = cmd.buttons;
        const uint32_t base_rate = human ? spec.rate : ai_base_rate;
        const double factor = active.speed_factor;
        int32_t limit_fp = fixed_mul(to_fixed(factor), int32_t(top_speed(car)));
        int32_t rate_fp = fixed_mul(to_fixed(factor), int32_t(base_rate));
        if (car.items.boost_ticks > 0) {
            limit_fp += limit_fp >> 2;
            rate_fp += rate_fp;
        }
        if (car.height.grounded) {
            limit_fp -= car.height.slope >> 1;
            const int32_t slope_adj = car.height.slope >> 8;
            rate_fp += (flags & kAccelerate) ? -slope_adj : slope_adj;
        }
        const uint32_t limit_speed = uint32_t(std::max<int32_t>(65536, limit_fp));
        const uint32_t rate = uint32_t(std::max<int32_t>(128, rate_fp));

        if (human && i == sim.player) {
            if (const auto revs = car.start.launch()) {
                sim.report({.kind = RaceEventKind::rocket_start, .id = revs, .flag = car.start.boost_ticks > 0});
            }
        }

        const bool was_airborne = car.airborne();
        flags = step_water(car, active.water_depth, flags);
        if (car.recovering()) {
            step_recovery(sim, car);
            flags = always_set;
        }
        step_jump(sim, car, flags, active.water_depth != 0);

        if (!car.recovering()) {
            // AI steering depends on height after jumps and speed before acceleration.
            const double lateral_step = human ? 0.0 : sample_lateral_step(sim, i, limit_speed);
            if (!was_airborne) {
                if (!human && car.speed > limit_speed) {
                    flags &= ~kAccelerate;
                }
                uint32_t speed_rate = rate;
                if (human && i == sim.player && (flags & kAccelerate)) {
                    speed_rate = car.start.acceleration(rate);
                }
                car.speed = next_speed(car.speed, speed_rate, limit_speed, flags);

                if (human) {
                    update_player_steering(car, flags, spec, active, limit_speed, rate, cmd.steer_amount);
                }
            } else {
                if (human) {
                    if (car.speed < car.turn_drag) car.turn_drag = car.speed;
                    clear_turn_drag(car);
                    car.prev_input_flags = flags;
                }
                if (car.speed > limit_speed) {
                    car.speed -= std::min(rate, car.speed - limit_speed);
                }
            }

            if (human) {
                const uint32_t net_speed = car.speed > car.turn_drag ? (car.speed - car.turn_drag) : 0u;
                const double base_advance = from_fixed(net_speed);
                const double turn = std::remainder(sim.track.heading_at(car.progress + base_advance) -
                                                   sim.track.heading_at(car.progress), 6.283185307179586);
                const int32_t curve_fp = int32_t(std::llround(turn * 94.0 * 65536.0));
                const int32_t steer_net_fp = car.turn_force + car.lateral_adjustment + car.steering_fp;
                const uint32_t drift_abs = uint32_t(std::abs(int64_t(curve_fp) - int64_t(steer_net_fp)));
                const uint32_t penalty = uint32_t((uint64_t(drift_abs) * uint64_t(net_speed >> 16)) >> 5);
                const double advance = net_speed > penalty ? from_fixed(net_speed - penalty) : 0.0;
                double lat_move = from_fixed(steer_net_fp);
                const bool blocked = car.contact.blocked_ahead;
                // Keep steering effective while the obstacle holds the car at low speed.
                if (!was_airborne && blocked && steer_direction(flags) &&
                    (flags & kAccelerate) && std::abs(lat_move) < 2)
                    lat_move = steer_direction(flags) * 2.;
                car.lateral = std::clamp(car.lateral + lat_move - turn * 94.,
                                         -double(kLateralLimit), double(kLateralLimit));
                car.progress += advance;
            } else {
                const double advance = from_fixed(car.speed);
                const double turn = std::remainder(sim.track.heading_at(car.progress + advance) -
                                                   sim.track.heading_at(car.progress), 6.283185307179586);
                car.lateral = std::clamp(car.lateral + lateral_step,
                                         -double(kLateralLimit), double(kLateralLimit));
                car.steer = std::clamp(lateral_step * 0.5 + turn * 12.0,
                                       -car.steering_limit, car.steering_limit);
                car.progress += advance;
            }
        }
        sample_deck(sim.track, car);
        car.height.last_flags = car.height.flags;
    }
    return previous;
}

void step_surfaces(RaceSimulation& sim)
{
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        const TyreSpray before_spray = car.spray;
        update_surface_spray(sim.track, car);
        if (i == sim.player && car.spray != TyreSpray::none && car.spray != before_spray) {
            sim.report({.kind = RaceEventKind::tyre_spray, .distance = car.progress, .lateral = car.lateral,
                        .spray = car.spray});
        }
    }
}

}  // namespace road
