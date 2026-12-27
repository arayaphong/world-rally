#include "road_render.h"
#include "road_sky.h"
#include "road_view.h"
#include "road_world.h"

namespace road {

void RoadRenderer::draw(const RaceSimulation& sim, const CourseAssets& assets, std::optional<PauseChoice> pause)
{
    wrf::Frame world;
    draw_world(world, sim, assets);
    draw_turned(frame, world, assets.shared.common->view_sine, rotation_mode(sim.track.setup), sim.field[sim.player].steer);
    draw_hud(frame.view(), sim, assets, pause);
}

bool RoadRenderer::draw_if_changed(const RaceSimulation& sim, const CourseAssets& assets, std::optional<PauseChoice> pause)
{
    const Camera& camera = sim.camera;
    const Car& player = sim.field[sim.player];
    const std::array state{sim.race.ticks, camera.x, camera.y, camera.slope, camera.yaw, skyline_left(camera), sky_left(camera),
                           player.effective_height(), static_cast<int>(player.recovery.blink),
                           driver_label_phase(sim), engine_phase(sim), lamp_phase(sim), sim.weapons.hud_icon,
                           pause ? static_cast<int>(*pause) : -1, static_cast<int>(sim.race.finish)};
    if (drawn_state == state) return false;
    // Before the start the change may be out of sight, or between two pictures that look the same.
    const bool compare = drawn_state && sim.race.countdown;
    const auto previous = compare ? std::optional(frame) : std::nullopt;
    draw(sim, assets, pause);
    drawn_state = state;
    return !compare || frame != *previous;
}

}  // namespace road
