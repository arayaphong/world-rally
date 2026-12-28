#include "road_render.h"
#include "road.h"
#include "road_course_config.h"
#include <utility>

namespace road {

void RoadRenderer::draw(const RaceSimulation& sim, std::optional<PauseChoice> pause) { draw(view_of(sim), sim, pause, 1); }

void RoadRenderer::draw(const WorldView& view, const RaceSimulation& sim, std::optional<PauseChoice> pause, float light)
{
    world_->draw(frame, view, light);
    draw_hud(frame.view(), sim, hud_, pause);
}

bool RoadRenderer::draw_if_changed(const RaceSimulation& sim, std::optional<PauseChoice> pause, float light)
{
    // The rest of the instruments changes only with the clock of the race, which the view has.
    State state{view_of(sim), lamp_phase(sim), sim.weapons.hud_icon, sim.race.finish, pause};
    const bool other_light = light != 1 && !world_->fills_target();
    if (drawn_ == state && !other_light) return false;
    // Before the start the change may be out of sight, or between two pictures that look the same.
    const bool compare = drawn_ && sim.race.countdown && world_->fills_target();
    const auto previous = compare ? std::optional(frame) : std::nullopt;
    draw(state.view, sim, pause, light);
    drawn_ = std::move(state);
    return !compare || frame != *previous;
}

CourseLook look_of(const CourseConfig& course, const TrackData& track)
{
    CourseLook look{.level = course.level, .object_count = course.object_count, .texture_count = course.texture_count,
                    .sky_height = course.sky_height, .spray = track.setup.dust != 0, .rows = {}, .things = {}};
    for (int start = 0; const Segment& segment : track.rows) {
        look.rows.push_back({segment.elevation, segment.surface});
        for (const Object& object : track.groups[segment.group]) {
            const bool is_wall = object.id >= first_wall_id;
            const unsigned id = is_wall ? object.id - first_wall_id : object.id;
            look.things.push_back({id, is_wall ? &track.walls[id] : nullptr, object.x, object.y, start + object.z});
        }
        start += section;
    }
    return look;
}

RoadRenderer load_renderer(const wrf::Host& host, const CourseConfig& course, const TrackData& track, RoadResources kept,
                           std::string_view world)
{
    HudAssets hud = load_hud(host, course.level, std::move(kept.hud));
    return {make_world_renderer(world, host, look_of(course, track), std::move(kept.world)), std::move(hud)};
}

}  // namespace road
