#include "road_render.h"
#include "road.h"
#include "road_course_config.h"
#include <utility>

namespace road {

void RoadRenderer::draw(const RaceSimulation& sim, std::optional<PauseChoice> pause) { draw(view_of(sim), sim, pause); }

void RoadRenderer::draw(const WorldView& view, const RaceSimulation& sim, std::optional<PauseChoice> pause)
{
    world_->draw(frame, view);
    draw_hud(frame.view(), sim, hud_, pause);
}

bool RoadRenderer::draw_if_changed(const RaceSimulation& sim, std::optional<PauseChoice> pause)
{
    // The rest of the instruments changes only with the clock of the race, which the view has.
    State state{view_of(sim), lamp_phase(sim), sim.weapons.hud_icon, sim.race.finish, pause};
    if (drawn_ == state) return false;
    // Before the start the change may be out of sight, or between two pictures that look the same.
    const bool compare = drawn_ && sim.race.countdown;
    const auto previous = compare ? std::optional(frame) : std::nullopt;
    draw(state.view, sim, pause);
    drawn_ = std::move(state);
    return !compare || frame != *previous;
}

RoadRenderer load_renderer(const wrf::Host& host, const CourseConfig& course, const wrf::Setup& setup, RoadResources kept,
                           std::string_view world)
{
    const CourseLook look{.level = course.level, .object_count = course.object_count, .texture_count = course.texture_count,
                          .sky_height = course.sky_height, .spray = setup.dust != 0};
    HudAssets hud = load_hud(host, course.level, std::move(kept.hud));
    return {make_world_renderer(world, host, look, std::move(kept.world)), std::move(hud)};
}

}  // namespace road
