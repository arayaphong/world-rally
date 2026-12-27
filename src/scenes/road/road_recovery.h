#pragma once
#include "road.h"
#include <cstdint>

namespace road {

// The car goes down slowly into water, and comes out of it. It can't jump on the way down.
std::uint32_t step_water(Car& car, unsigned depth, std::uint32_t buttons);
// Bring a car back to the road after a fall, or after something stopped it. It can't drive until then.
void step_recovery(RaceSimulation& sim, Car& car);

}  // namespace road
