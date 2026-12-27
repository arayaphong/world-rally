#include "road_sim_physics.h"
#include "road_ai.h"
#include "road_height.h"
#include "road_recovery.h"
#include "road_steering.h"
#include <algorithm>
#include <cmath>
#include <numbers>
#include <utility>

namespace road {
namespace {

// ROAD object 1, +0x4ec38, eight car templates of 0x14c bytes.
constexpr std::array<CarTuning, cars> tunings{{
    {458752, 1536, 688128, 12032, 0x100000, 70}, {491520, 1024, 671744, 11264, 0xeb000, 40},
    {458752, 1536, 688128, 12032, 0x100000, 70}, {475136,  848, 688128, 11008, 0xf8000,  1},
    {491520, 1024, 671744, 11264, 0xeb000,  40}, {532480,  768, 704512,  8704, 0xea800, 35},
    {475136,  848, 688128, 11008, 0xf8000,   1}, {524288,  768, 704512,  8704, 0xea800, 35},
}};

constexpr double curve_push = 94; // to the side, for a turn of the road by one radian
constexpr std::uint32_t good_revs = 0xf000, most_revs = 0x12000;

void step_edge_timer(Car& car, const Surface& ground)
{
    if (ground.edge_timer) car.edge_timer = ground.edge_timer;
    if (car.edge_timer > 0) car.edge_timer = std::abs(car.lateral) <= 380 ? -1 : car.edge_timer - 1;
}

Pace pace_on(const Car& car, const Surface& surface, std::uint32_t buttons)
{
    const std::uint32_t full_rate = car.controls.is_human() ? car_tuning(car.id).rate : ai_base_rate;
    const std::int32_t factor = to_fixed(surface.speed_factor);
    std::int32_t limit = fixed_mul(factor, static_cast<std::int32_t>(top_speed(car)));
    std::int32_t rate = fixed_mul(factor, static_cast<std::int32_t>(full_rate));
    if (car.items.boost_ticks > 0) {
        limit += limit >> 2;
        rate *= 2;
    }
    if (car.height.grounded) {
        // Uphill the car gets faster more slowly, and slower more quickly.
        const std::int32_t slope = car.height.slope >> 8;
        limit -= car.height.slope >> 1;
        rate += buttons & kAccelerate ? -slope : slope;
    }
    return {static_cast<std::uint32_t>(std::max(0x10000, limit)), static_cast<std::uint32_t>(std::max(128, rate))};
}

std::uint32_t slow_down(std::uint32_t speed, const Pace& pace)
{
    return speed > pace.limit ? std::max(pace.limit, speed - std::min(speed, pace.rate)) : speed;
}

// The gas comes before the brakes.
std::uint32_t next_speed(std::uint32_t speed, const Pace& pace, std::uint32_t buttons)
{
    if (speed > pace.limit) return slow_down(speed, pace);
    if (buttons & kAccelerate) return std::min(speed + pace.rate, pace.limit);
    return speed - std::min(speed, buttons & kBrake ? pace.rate * 4 : pace.rate);
}

// In radians, from the car to a place ahead of it.
double turn_of_road(const TrackData& track, const Car& car, double advance)
{
    return std::remainder(track.heading_at(car.progress + advance) - track.heading_at(car.progress),
                          2 * std::numbers::pi);
}

void move_player(const TrackData& track, Car& car, std::uint32_t buttons, bool in_air)
{
    const std::uint32_t speed = car.speed - std::min(car.speed, car.steering.drag);
    const double turn = turn_of_road(track, car, from_fixed(speed));
    // The more the car goes to the side in place of following the road, the less it moves ahead.
    const std::int64_t drift = std::abs(std::llround(turn * curve_push * fixed_one) - car.steering.way());
    const std::int64_t advance = std::max<std::int64_t>(0, speed - (drift * (speed >> 16) >> 5));

    double way = from_fixed(car.steering.way());
    // An obstacle holds the car at low speed. It can still turn away from there.
    const int side = steer_direction(buttons);
    if (!in_air && car.contact.blocked_ahead && side != 0 && (buttons & kAccelerate) && std::abs(way) < 2)
        way = side * 2;
    car.lateral = std::clamp(car.lateral + way - turn * curve_push, -double{kLateralLimit}, double{kLateralLimit});
    car.progress += from_fixed(advance);
}

void drive_player(const TrackData& track, Car& car, const DriverCommand& command, const Surface& surface,
                  const Pace& pace, bool in_air)
{
    if (in_air) {
        end_slide(car);
        car.steering.last_buttons = command.buttons;
        car.speed = slow_down(car.speed, pace);
    } else {
        Pace start = pace;
        if (command.buttons & kAccelerate) start.rate = car.start.acceleration(pace.rate);
        car.speed = next_speed(car.speed, start, command.buttons);
        steer(car, command.buttons, command.steer_amount, surface, pace);
    }
    move_player(track, car, command.buttons, in_air);
}

void drive_rival(RaceSimulation& sim, int index, std::uint32_t buttons, const Pace& pace, bool in_air)
{
    Car& car = sim.field[index];
    // The rival steers with its height after the jump and with its speed before it gets faster.
    const double step = sample_lateral_step(sim, index, pace.limit);
    car.speed = in_air ? slow_down(car.speed, pace) : next_speed(car.speed, pace, buttons);

    const double advance = from_fixed(car.speed), turn = turn_of_road(sim.track, car, advance);
    car.lateral = std::clamp(car.lateral + step, -double{kLateralLimit}, double{kLateralLimit});
    car.steer = std::clamp(step * 0.5 + turn * 12, -car.steering_limit, car.steering_limit);
    car.progress += advance;
}

void step_vehicle(RaceSimulation& sim, int index)
{
    Car& car = sim.field[index];
    const bool human = car.controls.is_human();
    DriverCommand command = sample_driver_command(sim, index);

    sample_ground(sim.track, car);
    touch_ground(sim, car);
    const Surface ground = sim.track.surface_at(sim.track.segment_at(row_of(car.progress)), car.lateral);
    step_edge_timer(car, ground);
    look_below(car, ground);
    const Surface surface = car.height.grounded ? ground : TrackData::airborne_surface();
    const Pace pace = pace_on(car, surface, command.buttons);
    if (human) {
        if (const std::uint32_t revs = car.start.launch())
            sim.report({.kind = RaceEventKind::rocket_start, .id = revs, .flag = car.start.boost_ticks > 0});
    }

    const bool in_air = car.airborne(); // before a jump in this tick
    command.buttons = step_water(car, surface.water_depth, command.buttons);
    if (car.recovering()) {
        step_recovery(sim, car);
        command.buttons = always_set; // no gas yet when the car reaches the road in this tick
    }
    step_jump(sim, car, command.buttons, surface.water_depth != 0);
    if (!car.recovering()) {
        if (human) drive_player(sim.track, car, command, surface, pace, in_air);
        else drive_rival(sim, index, command.buttons, pace, in_air);
    }
    sample_deck(sim.track, car);
    car.height.last_flags = car.height.flags;
}

void step_spray(const TrackData& track, Car& car)
{
    car.spray = TyreSpray::none;
    if (!track.setup.dust || !car.speed || !car.height.grounded || car.recovering()) return;
    // The original spray pulses for sixteen moving ticks and rests for four.
    if (car.spray_timer > 0) car.spray = track.surface_at(track.segment_at(row_of(car.progress)), car.lateral).spray;
    if (--car.spray_timer <= -4) car.spray_timer = 16;
}

}  // namespace

const CarTuning& car_tuning(int driver_id) { return tunings[static_cast<std::size_t>(driver_id)]; }

std::uint32_t top_speed(const Car& car)
{
    return car.controls.is_human() || car.ai_live_pace == 0 ? car_tuning(car.id).top : car.ai_live_pace;
}

int steer_direction(std::uint32_t buttons) { return (buttons & kRight ? 1 : 0) - (buttons & kLeft ? 1 : 0); }

void StartState::rev(int driver_id, std::uint32_t buttons)
{
    const CarTuning& tuning = car_tuning(driver_id);
    preview = next_speed(preview, {.limit = tuning.top, .rate = tuning.rate}, buttons);
}

std::uint32_t StartState::launch()
{
    if (boost_ticks > 0) --boost_ticks;
    if (slow_ticks > 0) --slow_ticks;
    const std::uint32_t revs = std::exchange(preview, 0);
    if (revs < good_revs) return 0;
    (revs <= most_revs ? boost_ticks : slow_ticks) = 200;
    return revs;
}

std::uint32_t StartState::acceleration(std::uint32_t rate) const
{
    if (boost_ticks > 0) rate *= 4;
    return slow_ticks > 0 ? std::max(1u, rate / 4) : rate;
}

std::array<Position, cars> step_vehicles(RaceSimulation& sim)
{
    std::array<Position, cars> previous{};
    for (int i = 0; i < cars; ++i) {
        previous[i] = {sim.field[i].lateral, sim.field[i].progress};
        step_vehicle(sim, i);
    }
    return previous;
}

void step_surfaces(RaceSimulation& sim)
{
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        const TyreSpray before = car.spray;
        step_spray(sim.track, car);
        if (i == sim.player && car.spray != TyreSpray::none && car.spray != before)
            sim.report({.kind = RaceEventKind::tyre_spray, .distance = car.progress, .lateral = car.lateral,
                        .spray = car.spray});
    }
}

}  // namespace road
