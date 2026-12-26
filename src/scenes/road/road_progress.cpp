#include "road_progress.h"
#include <algorithm>
#include <numeric>

namespace road {

bool CarTiming::advance(int new_lap)
{
    // The crossing tick belongs to the lap just completed. Lap zero is the grid.
    const bool timing = lap >= 1 && !ranked();
    if (timing) {
        ++race_ticks;
        ++lap_ticks;
    }
    if (new_lap <= lap)
        return false;
    if (timing && (!best_lap || lap_ticks < best_lap))
        best_lap = lap_ticks;
    lap_ticks = 0;
    lap = new_lap;
    return true;
}

int RaceProgress::finished_count(const CarField& field)
{
    return int(std::count_if(field.begin(), field.end(), [](const Car& car) {
        return car.timing.ranked();
    }));
}

int RaceProgress::rank_of(const CarField& field, int index)
{
    const Car& car = field[index];
    if (car.timing.ranked())
        return car.timing.finish_rank + 1;
    return 1 + int(std::count_if(field.begin(), field.end(), [&](const Car& other) {
        return other.progress > car.progress;
    }));
}

bool RaceProgress::update_laps(CarField& field, int player, int track_length)
{
    bool player_crossed = false;
    for (int i = 0; i < cars; ++i) {
        Car& car = field[i];
        if (!car.timing.advance(int(car.progress / track_length)))
            continue;
        car.items.last_bonus = UINT32_MAX;
        // Same-tick finishers get consecutive ranks in grid order.
        if (car.timing.lap > lap_limit && !car.timing.ranked() && finish != RaceFinish::lost)
            car.timing.finish_rank = finished_count(field);
        if (i == player)
            player_crossed = true;
    }
    player_rank = rank_of(field, player);
    return player_crossed;
}

void RaceProgress::evaluate_finish_gate(const CarField& field, int player, bool demo)
{
    if (finished() || demo || finished_count(field) < 3)
        return;
    // A player crossing on the timeout tick still receives a ranked finish.
    if (field[player].timing.ranked())
        finish = RaceFinish::completed;
    else if (elapsed >= kTimeoutTicks)
        finish = RaceFinish::lost;
}

RunningOrder running_order(const CarField& field)
{
    RunningOrder order{};
    std::iota(order.begin(), order.end(), 0);
    std::sort(order.begin(), order.end(), [&](int a, int b) { return field[a].progress > field[b].progress; });
    return order;
}

std::size_t place_in(const RunningOrder& order, int index)
{
    return static_cast<std::size_t>(std::ranges::find(order, index) - order.begin());
}

}  // namespace road
