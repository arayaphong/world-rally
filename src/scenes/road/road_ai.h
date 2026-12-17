#pragma once
#include "road.h"
#include <cstdint>

namespace road {

constexpr uint32_t kAiBaseRate = 0xa00u;
constexpr uint32_t kAiBaseLaunch = 0x100000u;

void init_opponents(RaceSimulation& sim);
void update_opponents_pace(RaceSimulation& sim);
void update_controllers(RaceSimulation& sim);
uint32_t ai_input(const RaceSimulation& sim, int index);
bool ai_wants_fire(const RaceSimulation& sim, int index);
double ai_lateral_step(RaceSimulation& sim, int index, uint32_t speed_limit);
DriverCommand sample_driver_command(RaceSimulation& sim, int index, uint32_t speed_limit);

}  // namespace road
