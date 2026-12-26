#pragma once
#include "image.h"
#include "setup.h"
#include <cstdint>
#include <span>

namespace road {

// How far the player lets the picture turn: 0 for not at all, up to 3.
int rotation_mode(const wrf::Setup& setup);

// Draw the picture of the world, turned with the steering. The first and the last rows of the target stay
// black. The corners of the world change, because a turned picture needs more than the screen holds there.
void draw_turned(wrf::Frame& target, wrf::Frame& world, std::span<const std::int16_t, 512> sine, int mode, double steering);

}  // namespace road
