#pragma once
#include "image.h"
#include "road.h"
#include "road_assets.h"

namespace road {

// Draw what the camera sees: the sky, the ground, the scenery and the cars, but not the instruments.
void draw_world(wrf::Frame& target, const RaceSimulation& sim, const CourseAssets& assets);

// These two change the picture while the cars and the camera stand still.
// How near a rival must be for its name to show. The names go on and off.
int driver_label_phase(const RaceSimulation& sim);
// 0 or 1, for the shake of the engines.
int engine_phase(const RaceSimulation& sim);

}  // namespace road
