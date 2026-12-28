#pragma once
#include "image.h"
#include <cstdint>
#include <span>

namespace road {

// Draw the picture of the world, turned by the tilt of the camera (see ViewCamera). The first and the last rows of the target stay
// black. The corners of the world change, because a turned picture needs more than the screen holds there.
void draw_turned(wrf::Frame& target, wrf::Frame& world, std::span<const std::int16_t, 512> sine, int rotation, int tilt);

}  // namespace road
