#include "road_handoff.h"
#include "road_sim_physics.h"
#include "trace.h"
#include <bitset>
#include <stdexcept>

namespace road {
static_assert(cars == WRF_RACER_COUNT);

void line_up(RaceSimulation& sim, std::span<const wrf_grid_entry_v2, cars> grid)
{
    std::bitset<cars> drivers;
    int players = 0;
    for (int i = 0; i < cars; ++i) {
        const auto& entry = grid[static_cast<std::size_t>(i)];
        if (entry.driver >= cars || drivers[entry.driver]) throw std::runtime_error("invalid race grid");
        drivers.set(entry.driver);
        Car& car = sim.field[i];
        car.id = static_cast<int>(entry.driver);
        car.steering_limit = from_fixed(car_tuning(car.id).turn);
        car.alternate_color = entry.alternate_color;
        // Two staggered columns behind the line, with the first place in front.
        car.progress = sim.track.length() - 1000 + (cars - 1 - i) * 64;
        car.lateral = i % 2 ? -128 : 128;
        if (entry.is_player) {
            ++players;
            sim.player = i;
            if (!sim.demo_mode) car.controls.assign(ControllerKind::human);
        }
    }
    if (players != 1) throw std::runtime_error("race grid needs one selected driver");
    sim.race.player_rank = sim.player + 1;
    sim.init_car_heights();
    sim.init_moving_objects();
    sim.init_weapons();
    sim.init_opponents();
    sim.camera.advance(sim.track, sim.field[sim.player]);
}

wrf_race_result_v2 race_result(const RaceSimulation& sim, std::uint32_t course)
{
    wrf_race_result_v2 result{};
    result.course = course;
    result.result_ready = 1;
    result.finish_status = static_cast<std::uint8_t>(sim.race.finish);
    for (int i = 0; i < cars; ++i) {
        const Car& car = sim.field[i];
        result.entries[i] = {static_cast<std::uint32_t>(car.id), car.timing.finish_rank, car.timing.total_ticks(),
                             car.timing.best_lap, i == sim.player, car.alternate_color};
    }
    const CarTiming& player = sim.field[sim.player].timing;
    wrf::trace("road_result finish_status={} player_rank={} total_ticks={} best_lap={} finished_cars={} race_clock={}",
               result.finish_status, player.finish_rank, player.total_ticks(), player.best_lap,
               RaceProgress::finished_count(sim.field), sim.race.elapsed);
    return result;
}

}  // namespace road
