#pragma once
#include "road.h"
#include <cstdint>

namespace road {

uint32_t ai_input(const Race& race, int index);
double ai_lateral_step(const Race& race, int index);

}  // namespace road
