#pragma once
#include "host.h"
#include "image.h"
#include "road.h"
#include "road_pause.h"
#include <memory>
#include <optional>
#include <string_view>

namespace road {

// The pictures of the instruments that every race shows.
struct HudPictures {
    explicit HudPictures(const wrf::Host& host);

    wrf::Strip small_font, large_font, lap_digits, speed_digits, icons;
};

struct HudAssets {
    std::shared_ptr<const HudPictures> common;
    wrf::Image minimap; // its palette holds the colors of the whole course
};

// Throws if a file is missing or damaged. What an earlier race has kept is not loaded again.
HudAssets load_hud(const wrf::Host& host, std::string_view level, std::shared_ptr<const HudPictures> kept);

// Draw the instruments, and over them the start lamps, the result or the menu of a paused race.
void draw_hud(wrf::MutablePixelView target, const RaceSimulation& sim, const HudAssets& assets,
              std::optional<PauseChoice> pause);

// The start lamp that is on, or -1 if there are none to see.
int lamp_phase(const RaceSimulation& sim);

}  // namespace road
