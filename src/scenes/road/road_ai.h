#pragma once
#include "road.h"
#include <cstdint>

namespace road {

uint32_t ai_input(const RaceSimulation& sim, int index);
double ai_lateral_step(const RaceSimulation& sim, int index);

}  // namespace road
