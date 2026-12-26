#include "road.h"
#include "road_ai.h"
#include "road_collision.h"
#include "road_controller.h"
#include "road_moving.h"
#include "road_sim_physics.h"
#include "road_weapons.h"
#include <limits>

namespace road {

void RaceSimulation::init_car_heights()
{
    for (auto& car : field) {
        sample_ground(track, car);
        sample_object_surface(track, car);
        car.height = car.ground_height;
        car.object_height = std::numeric_limits<int32_t>::max();
        car.grounded = true;
        car.height_flags = HeightFlag::contact;
        car.prev_height_flags = HeightFlag::contact;
    }
}

void RaceSimulation::init_moving_objects()
{
    moving_objects = track.initial_moving;
}

void RaceSimulation::init_weapons()
{
    road::init_weapons(*this);
}

void RaceSimulation::init_opponents()
{
    road::init_opponents(*this);
}

// Run one 70 Hz game tick. Frame pacing and sound are independent of this clock.
void RaceSimulation::step()
{
    ++race.elapsed;
    if (race.countdown) {
        const int before = race.countdown;
        camera.advance(track, field[player]);
        if (camera.at_grid()) {
            --race.countdown;
            Car& driver = field[player];
            driver.start.rev(driver.id, driver.controls.buttons());
        }
        const bool first_red = before == 210 && race.countdown == 209;
        if (first_red || (before != race.countdown && race.countdown % 70 == 0)) {
            report({.kind = RaceEventKind::countdown_light, .id = unsigned(race.countdown), .flag = first_red});
        }
        return;
    }

    ++race.ticks;
    for (CarImpact& impact : car_impacts) {
        if (impact.active && race.ticks - impact.start_tick >= CarImpact::frames * CarImpact::ticks_per_frame) {
            impact.active = false;
            impact.visible = false;
        }
    }

    std::array<uint32_t, cars> speeds_before{};
    for (int i = 0; i < cars; ++i)
        speeds_before[i] = field[i].speed;

    update_opponents_pace(*this);
    const auto fire = sample_fire_requests(*this);
    step_weapons_before_move(*this, fire);
    const auto previous = step_vehicles(*this);
    step_moving_objects(*this);
    const auto colliding_pairs = resolve_collisions(*this, previous, speeds_before);
    step_surfaces(*this);
    if (race.update_laps(field, player, track.length())) {
        const auto& timing = field[player].timing;
        report({.kind = RaceEventKind::lap_advance, .id = unsigned(timing.lap), .flag = timing.ranked()});
    }
    race.evaluate_finish_gate(field, player, demo_mode);
    step_weapons_after_move(*this);
    camera.advance(track, field[player]);
    record_car_impacts(*this, colliding_pairs, speeds_before);
}

bool RaceSimulation::is_within_camera_hearing(double world_distance) const noexcept
{
    const double rel = track.shortest_way(field[player].progress, world_distance);
    return rel >= kCameraAudioBehind && rel <= kCameraAudioAhead;
}

}  // namespace road
