#pragma once
#include "module_abi.h"
#include "road.h"
#include <span>

namespace road {

// Put the cars on the grid that the page before the race made, and get everything else on the course ready.
// Throws if the grid does not have each driver once and one player.
void line_up(RaceSimulation& sim, std::span<const wrf_grid_entry_v2, cars> grid);

// What the score pages need to know about the race.
wrf_race_result_v2 race_result(const RaceSimulation& sim, std::uint32_t course);

}  // namespace road
