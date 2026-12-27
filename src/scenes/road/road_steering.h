#pragma once
#include "road.h"
#include <cstdint>

namespace road {

// How fast a car can go now, and how quickly it gets there in each tick.
struct Pace {
    std::uint32_t limit, rate;
};

// Turn the wheel of a player's car that has its wheels on the ground. The amount is a share of the full lock.
void steer(Car& car, std::uint32_t buttons, std::int32_t amount, const Surface& surface, const Pace& pace);
// The end of a slide takes its drag from the speed.
void end_slide(Car& car);

}  // namespace road
