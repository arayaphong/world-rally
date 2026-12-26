#pragma once
#include "image.h"
#include "road.h"

namespace road {

// The columns of the screen where the pictures start. Both go on beside themselves.
int skyline_left(const Camera& camera);
int sky_left(const Camera& camera);

// Fill the target with the sky and, before it, the skyline. Color 0 of the skyline shows the sky.
void draw_sky(wrf::MutablePixelView target, wrf::PixelView sky, wrf::PixelView skyline, const Camera& camera);

}  // namespace road
