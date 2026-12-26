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
    RoadFrame frame{};

    void draw(const RaceSimulation& sim, const CourseAssets& assets, const RoadOverlay& overlay);
    bool draw_if_changed(const RaceSimulation& sim, const CourseAssets& assets, const RoadOverlay& overlay);

private:
    // Values that can affect the displayed frame during the stationary countdown.
    // During the race, ticks also advance the HUD clock.
    std::optional<std::array<int, 17>> drawn_state;
};

// Turn the picture of the world with the steering, as far as the player's setting allows.
unsigned rotation_mode(const wrf::Setup& setup); // 0 for none to 3
void present_road_view(RoadFrame& world, RoadFrame& displayed, const CommonAssets& common, unsigned mode, double steering);

}  // namespace road
