#pragma once
#include "image.h"
#include "road_assets.h"
#include "world_view.h"

namespace road {

// Draw what the camera sees: the sky, the ground, the scenery and the cars, but not the instruments.
void draw_world(wrf::Frame& target, const WorldView& view, const CourseAssets& assets);

}  // namespace road
