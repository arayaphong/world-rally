#pragma once
#include "road_assets.h"
#include "road_hud.h"
#include <array>
#include <optional>

namespace road {

// Draws the pictures of a race one after the other.
struct RoadRenderer {
    wrf::Frame frame;

    // A race that is not paused has no choice of the pause menu.
    void draw(const RaceSimulation& sim, const CourseAssets& assets, std::optional<PauseChoice> pause = {});
    // Return whether the picture is another one than before.
    bool draw_if_changed(const RaceSimulation& sim, const CourseAssets& assets, std::optional<PauseChoice> pause = {});

private:
    // Everything that can change the picture before the clock of the race runs. Later the clock itself does.
    std::optional<std::array<int, 15>> drawn_state;
};

}  // namespace road
