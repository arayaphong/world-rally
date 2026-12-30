#pragma once
#include "road_hud.h"
#include "world_renderer.h"
#include "world_view.h"
#include <memory>
#include <optional>
#include <string_view>

namespace road {

struct CourseConfig;
struct TrackData;

// Only data that no course changes survives a race.
struct RoadResources {
    std::shared_ptr<const HudPictures> hud;
    std::shared_ptr<const KeptModels> world;
};

// Draws the pictures of a race one after the other: the world, and the instruments over it.
class RoadRenderer {
public:
    RoadRenderer() = default;
    RoadRenderer(std::unique_ptr<WorldRenderer> world, HudAssets hud) : world_(std::move(world)), hud_(std::move(hud)) {}

    wrf::Frame frame;

    // A race that is not paused has no choice of the pause menu.
    void draw(const RaceSimulation& sim, std::optional<PauseChoice> pause = {});
    // Return whether the picture is another one than before. For the light see WorldRenderer.
    bool draw_if_changed(const RaceSimulation& sim, std::optional<PauseChoice> pause = {}, float light = 1);

    // The colors of the course.
    const wrf::Palette& palette() const { return hud_.minimap.palette; }
    RoadResources resources() const { return {hud_.common, world_->kept()}; }

private:
    // Everything that can change the picture.
    struct State {
        WorldView view;
        int lamp{}, icon{};
        RaceFinish finish{};
        std::optional<PauseChoice> pause;
        bool operator==(const State&) const = default;
    };
    void draw(const WorldView& view, const RaceSimulation& sim, std::optional<PauseChoice> pause, float light);

    std::unique_ptr<WorldRenderer> world_;
    HudAssets hud_;
    std::optional<State> drawn_;
};

// The whole course for a renderer.
CourseLook look_of(const CourseConfig& course, const TrackData& track);

// Throws if a file is missing or damaged. What an earlier race has kept is not loaded again.
RoadRenderer load_renderer(const wrf::Host& host, const CourseConfig& course, const TrackData& track, RoadResources kept = {},
                           std::string_view world = default_world_renderer);

}  // namespace road
