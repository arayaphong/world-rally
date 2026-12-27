#pragma once
#include "road.h"
#include <cstdint>

namespace road {

constexpr int void_depth = 220; // where a car that fell out of the world comes back

void sample_ground(const TrackData& track, Car& car);
void sample_deck(const TrackData& track, Car& car);
// Stand on the ground or on a deck, land there, or start to fall.
void touch_ground(RaceSimulation& sim, Car& car);
// Is there ground close below the car, or nothing at all?
void look_below(Car& car, const Surface& ground);
// Jump, or go on with a jump or a fall.
void step_jump(RaceSimulation& sim, Car& car, std::uint32_t buttons, bool in_water);

}  // namespace road
