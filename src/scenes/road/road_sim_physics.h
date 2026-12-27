#pragma once
#include "road.h"
#include "road_controller.h"
#include <array>
#include <cstdint>

namespace road {

constexpr int kLateralLimit = 800;

struct CarTuning {
    uint32_t top, rate, turn, turn_rate, base_launch;
    int16_t base_turn_delay;
};

const CarTuning& car_tuning(int driver_id);
int steer_direction(uint32_t input);
std::uint32_t top_speed(const Car& car); // on a good road
std::array<Position, cars> step_vehicles(RaceSimulation& sim);
void step_surfaces(RaceSimulation& sim);

}  // namespace road
