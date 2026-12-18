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
void sample_ground(const TrackData& track, Car& car);
void sample_object_surface(const TrackData& track, Car& car);
std::array<Position, cars> step_vehicles(RaceSimulation& sim);
void step_surfaces(RaceSimulation& sim);

}  // namespace road
