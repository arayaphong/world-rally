#pragma once
#include "road_assets.h"
#include <array>
#include <cstdint>
#include <optional>
#include <vector>

namespace road {

struct RoadOverlay {
    bool paused{};
    int pause_selection{0};
    bool demonstration{};
};

struct RoadRenderer {
    wrf::Frame frame;

    void draw(const RaceSimulation& sim, const CourseAssets& assets, const RoadOverlay& overlay);
    bool draw_if_changed(const RaceSimulation& sim, const CourseAssets& assets, const RoadOverlay& overlay);

private:
    // Values that can affect the displayed frame during the stationary countdown.
    // During the race, ticks also advance the HUD clock.
    std::optional<std::array<int, 17>> drawn_state;
};

}  // namespace road
