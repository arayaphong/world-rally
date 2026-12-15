#include "road_sim_physics.h"
#include "road_ai.h"
#include <algorithm>
#include <cmath>

extern "C" uint32_t road_next_speed(uint32_t, uint32_t, uint32_t, uint32_t);

namespace road {
namespace {
// ROAD object 1, +0x4ec38, eight car templates of 0x14c bytes.
constexpr CarTuning kTuning[cars] = {
    {458752, 1536, 688128, 12032}, {491520, 1024, 671744, 11264},
    {458752, 1536, 688128, 12032}, {475136,  848, 688128, 11008},
    {491520, 1024, 671744, 11264}, {532480,  768, 704512,  8704},
    {475136,  848, 688128, 11008}, {524288,  768, 704512,  8704},
};

void update_surface_effects(const TrackData& track, Car& car)
{
    const auto& row = track.segment_at(int(car.progress / section));
    const Surface surface = track.surface_at(row, car.lateral);
    // ROAD +0x508f7 sinks the car to the surface's depth and lifts it at one unit per tick.
    if (surface.water_depth) {
        uint32_t limit = surface.water_depth << 16;
        car.water_depth = std::min(limit, car.water_depth + std::max(0x4000u, car.speed / 16));
    } else {
        car.water_depth -= std::min(car.water_depth, 0x10000u);
    }

    car.spray = TyreSpray::none;
    if (!track.dust_enabled || !car.speed) return;
    // The original spray pulses for sixteen moving ticks and rests for four.
    if (car.spray_timer > 0) car.spray = surface.spray;
    if (--car.spray_timer <= -4) car.spray_timer = 16;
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

std::array<Position, cars> step_vehicles(RaceSimulation& sim)
{
    std::array<Position, cars> previous{};
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        previous[i] = {car.lateral, car.progress};
        const bool human = i == sim.player;
        const auto& spec = car_tuning(car.id);
        const int segment_index = int(car.progress / section);
        const auto& row = sim.track.segment_at(segment_index);
        const double factor = sim.track.surface_at(row, car.lateral).speed_factor;
        const double slope = (sim.track.segment_at(segment_index + 1).elevation - row.elevation) / 64.0;
        const uint32_t flags = human ? sim.input : ai_input(sim, i);
        const uint32_t limit_speed = uint32_t(std::max(65536., spec.top * factor - slope * 32768.));
        const uint32_t rate = uint32_t(std::max(128., spec.rate * factor - slope * 256.));
        car.speed = road_next_speed(car.speed, rate, limit_speed, flags);

        const int steering = steer_direction(flags);
        const double target = steering * (spec.turn / 65536.0) * (car.speed / double(spec.top));
        const double turn_step = std::max(.02, (spec.turn_rate / 65536.0) * car.speed / spec.top);
        // On reversing input the old lock must release before applying the
        // new lock. Preserve gradual turn-in from centre.
        if (target * car.steer < 0) car.steer = 0;
        car.steer += std::clamp(target - car.steer, -turn_step, turn_step);

        const double advance = car.speed / 65536.;
        const double turn = std::remainder(sim.track.heading_at(car.progress + advance) -
                                           sim.track.heading_at(car.progress), 6.283185307179586);
        if (human) {
            double steer = car.steer;
            // Keep steering effective while the obstacle holds the car at low speed.
            if (sim.collision.blocked_ahead && steering && (flags & kAccelerate) && std::abs(steer) < 2)
                steer = steering * 2.;
            car.lateral = std::clamp(car.lateral + steer - turn * 94.,
                                     -double(kLateralLimit), double(kLateralLimit));
        } else {
            car.lateral += ai_lateral_step(sim, i);
        }
        car.progress += advance;
    }
    return previous;
}

void step_surfaces_and_laps(RaceSimulation& sim)
{
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        const TyreSpray before_spray = car.spray;
        update_surface_effects(sim.track, car);
        if (i == sim.player && car.spray != TyreSpray::none && car.spray != before_spray) {
            RaceEvent ev{};
            ev.kind = RaceEventKind::tyre_spray;
            ev.tick = sim.ticks;
            ev.spray = car.spray;
            ev.distance = car.progress;
            ev.lateral = car.lateral;
            sim.events.push_back(ev);
        }
        const int lap = int(car.progress / sim.track.length());
        if (lap > car.lap) {
            const unsigned duration = unsigned(sim.ticks) - car.lap_start;
            if (car.lap && (car.best_lap == 0 || duration < car.best_lap)) car.best_lap = duration;
            car.lap_start = sim.ticks;
            car.lap = lap;
            if (i == sim.player) {
                if (lap > sim.limit) sim.finished = true;
                RaceEvent ev{};
                ev.kind = RaceEventKind::lap_advance;
                ev.tick = sim.ticks;
                ev.id = unsigned(lap);
                ev.flag = sim.finished;
                sim.events.push_back(ev);
            }
        }
    }
    const Car& driver = sim.field[sim.player];
    sim.rank = 1;
    for (const auto& other : sim.field) {
        if (other.progress > driver.progress) ++sim.rank;
    }
}

}  // namespace road
