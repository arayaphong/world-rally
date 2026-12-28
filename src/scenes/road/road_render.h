#pragma once
#include "road_assets.h"
#include "road_hud.h"
#include "world_view.h"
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
    // Everything that can change the picture.
    struct State {
        WorldView view;
        int lamp{}, icon{};
        RaceFinish finish{};
        std::optional<PauseChoice> pause;
        bool operator==(const State&) const = default;
    };
    void draw(const WorldView& view, const RaceSimulation& sim, const CourseAssets& assets, std::optional<PauseChoice> pause);

    std::optional<State> drawn_;
};

}  // namespace road
