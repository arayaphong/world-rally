#pragma once
#include "road.h"
#include <array>
#include <cstdint>

namespace road {

constexpr uint32_t kAccelerate = 0x20000000u;
constexpr uint32_t kBrake = 0x10000000u;
constexpr uint32_t kLeft = 0x80000000u;
constexpr uint32_t kRight = 0x40000000u;
constexpr uint32_t kJump = 0x08000000u;
constexpr uint32_t kFire = 0x00010000u;
constexpr int kLateralLimit = 800;

struct CarTuning {
    uint32_t top, rate, turn, turn_rate, base_launch;
    int16_t base_turn_delay;
};

const CarTuning& car_tuning(int driver_id);
int steer_direction(uint32_t input);
void sample_ground(const TrackData& track, Car& car);
void sample_object_surface(const TrackData& track, Car& car);
void step_countdown_preview(RaceSimulation& sim);
std::array<Position, cars> step_vehicles(RaceSimulation& sim);
void step_surfaces_and_laps(RaceSimulation& sim);

}  // namespace road
