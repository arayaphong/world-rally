#pragma once
#include "road_car.h"

namespace road {

constexpr uint32_t kAccelerate = 0x20000000u;
constexpr uint32_t kBrake = 0x10000000u;
constexpr uint32_t kLeft = 0x80000000u;
constexpr uint32_t kRight = 0x40000000u;
constexpr uint32_t kJump = 0x08000000u;
constexpr uint32_t always_set = 3; // in the buttons of the player
constexpr uint32_t kFire = 0x00010000u;

struct RaceSimulation;
using FireRequests = std::array<bool, cars>;

struct DriverCommand {
    uint32_t buttons;
    bool button_steering;
    int32_t steer_amount;  // Share of the full lock to turn to, up to WRF_STEERING_FULL.
};

FireRequests sample_fire_requests(const RaceSimulation& sim);
DriverCommand sample_driver_command(const RaceSimulation& sim, int index);
double sample_lateral_step(RaceSimulation& sim, int index, uint32_t speed_limit);

}  // namespace road
