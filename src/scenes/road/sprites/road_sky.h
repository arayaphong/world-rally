#pragma once
#include "image.h"
#include "../world_view.h"

namespace road {

// Fill the target with the sky and, before it, the skyline. Both go on beside themselves. Color 0 of the skyline shows the sky.
void draw_sky(wrf::MutablePixelView target, wrf::PixelView sky, wrf::PixelView skyline, const ViewCamera& camera);

}  // namespace road
