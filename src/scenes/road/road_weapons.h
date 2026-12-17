#pragma once
#include "road.h"
#include <cstdint>

namespace road {

void init_weapons(RaceSimulation& sim);
bool dispatch_weapon(RaceSimulation& sim, int car_index);
bool try_pickup_bonus(RaceSimulation& sim, int car_index, uint32_t box_uid);
void step_weapons_before_move(RaceSimulation& sim);
void step_weapons_after_move(RaceSimulation& sim);

}  // namespace road
