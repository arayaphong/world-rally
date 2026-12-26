#pragma once
#include "image.h"
#include "road.h"
#include "road_assets.h"
#include <optional>

namespace road {

// The choices of the pause menu, from top to bottom.
enum class PauseChoice { resume, lose, quit };

// Draw the instruments, and over them the start lamps, the result or the menu of a paused race.
void draw_hud(wrf::MutablePixelView target, const RaceSimulation& sim, const CourseAssets& assets,
              std::optional<PauseChoice> pause);

// The start lamp that is on, or -1 if there are none to see.
int lamp_phase(const RaceSimulation& sim);

}  // namespace road
