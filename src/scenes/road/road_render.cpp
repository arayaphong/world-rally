#include "road_render.h"
#include "road_view.h"
#include "road_world.h"
#include <utility>

namespace road {

void RoadRenderer::draw(const RaceSimulation& sim, const CourseAssets& assets, std::optional<PauseChoice> pause)
{
    draw(view_of(sim), sim, assets, pause);
}

void RoadRenderer::draw(const WorldView& view, const RaceSimulation& sim, const CourseAssets& assets, std::optional<PauseChoice> pause)
{
    wrf::Frame world;
    draw_world(world, view, assets);
    draw_turned(frame, world, assets.shared.common->view_sine, view.camera.rotation, view.camera.tilt);
    draw_hud(frame.view(), sim, assets, pause);
}

bool RoadRenderer::draw_if_changed(const RaceSimulation& sim, const CourseAssets& assets, std::optional<PauseChoice> pause)
{
    // The rest of the instruments changes only with the clock of the race, which the view has.
    State state{view_of(sim), lamp_phase(sim), sim.weapons.hud_icon, sim.race.finish, pause};
    if (drawn_ == state) return false;
    // Before the start the change may be out of sight, or between two pictures that look the same.
    const bool compare = drawn_ && sim.race.countdown;
    const auto previous = compare ? std::optional(frame) : std::nullopt;
    draw(state.view, sim, assets, pause);
    drawn_ = std::move(state);
    return !compare || frame != *previous;
}

}  // namespace road
