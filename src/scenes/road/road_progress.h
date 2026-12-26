#pragma once
#include "road_car.h"
#include <array>
#include <cstddef>

namespace road {

// Values are written to wrf_race_result_v2::finish_status.
enum class RaceFinish : uint8_t { running = 0, completed = 1, lost = 2 };

struct RaceProgress {
    static constexpr uint32_t kTimeoutTicks = 42000u;
    uint32_t elapsed{};  // Includes fly-in and countdown.
    int countdown{210}, ticks{};
    int lap_limit{4}, player_rank{cars};
    RaceFinish finish{RaceFinish::running};

    bool finished() const { return finish != RaceFinish::running; }
    void forfeit() { finish = RaceFinish::lost; }
    bool update_laps(CarField& field, int player, int track_length);
    void evaluate_finish_gate(const CarField& field, int player, bool demo);
    static int finished_count(const CarField& field);
    static int rank_of(const CarField& field, int index);
};

// The cars from the first to the last.
using RunningOrder = std::array<int, cars>;
RunningOrder running_order(const CarField& field);
std::size_t place_in(const RunningOrder& order, int index);

}  // namespace road
