#pragma once
#include "road.h"
#include "road_controller.h"
#include <array>
#include <cstdint>

namespace road {

constexpr int kLateralLimit = 800;

// How a car drives. The speeds and the wheel have 16 bits after the point.
struct CarTuning {
    std::uint32_t top, rate;        // speed, and how much of it the car wins in a tick
    std::uint32_t turn, turn_rate;  // the lock of the wheel, and how far it turns in a tick
    std::uint32_t base_launch;      // of a jump
    int base_turn_delay;            // ticks at the lock before the car slides
};

const CarTuning& car_tuning(int driver_id);
int steer_direction(std::uint32_t buttons); // -1 to the left, 1 to the right
std::uint32_t top_speed(const Car& car); // on a good road
std::array<Position, cars> step_vehicles(RaceSimulation& sim);
void step_surfaces(RaceSimulation& sim);

}  // namespace road
