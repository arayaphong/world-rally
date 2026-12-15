#pragma once
#include "road.h"
#include <array>
#include <cstdint>

namespace road {

constexpr int kCarHalfWidth = 41, kCarHeight = 46, kCarLength = 20;

const Car* resolve_collisions(RaceSimulation& sim, const std::array<Position, cars>& previous,
                              uint32_t speed_before_contact);
void record_car_impact(RaceSimulation& sim, const Car* other_car, uint32_t speed_before_contact);

}  // namespace road
