#pragma once
#include "road.h"
#include <cstdint>

namespace road {

constexpr std::uint32_t ai_base_rate = 0xa00;
constexpr std::uint32_t ai_base_launch = 0x100000;

void init_opponents(RaceSimulation& sim);
void update_opponents_pace(RaceSimulation& sim);
// The buttons that a rival holds: it always accelerates, and jumps when something is in its way.
std::uint32_t ai_input(const RaceSimulation& sim, int index);
bool ai_wants_fire(const RaceSimulation& sim, int index);
// How far a rival moves to the side in this tick: to its lane, and with ai_steering_step also around an
// obstacle or to a bonus box.
double ai_lateral_step(RaceSimulation& sim, int index, std::uint32_t speed_limit);
double ai_steering_step(RaceSimulation& sim, int index, std::uint32_t speed_limit);

}  // namespace road
