#include "road.h"
#include "road_ai.h"
#include "road_collision.h"
#include "road_moving.h"
#include "road_sim_physics.h"
#include "road_weapons.h"
#include <algorithm>
#include <cmath>
#include <limits>

namespace road {

void Camera::advance(const TrackData& track, const Car& car)
{
    // ROAD reads the integral distance and interpolates between MAP rows in 16.16.
    int distance = int(std::fmod(car.progress, double(track.length())));
    int index = distance / section, sub = distance % section;
    const auto& prev = track.segment_at(index - 1);
    const auto& row = track.segment_at(index);
    const auto& next = track.segment_at(index + 1);
    int rise = row.elevation - prev.elevation;
    int next_rise = next.elevation - row.elevation;
    int ground_pitch = (rise * (section - sub) + next_rise * sub) * 16;
    slope += (ground_pitch - slope) >> 3;
    fly_in -= fly_in >> 5;
    int ground = car.airborne() || car.object_height != std::numeric_limits<int32_t>::max()
                     ? (car.height >> 16)
                     : row.elevation + ((next_rise * sub) >> 6);
    y = ground + 99 + (fly_in >> 16);

    // Original view updates are per drawn frame, including both single-tick
    // startup frames. Carry the prior heading and steering delay across frames.
    ++ticks;
    int delayed_steering = steering_history.front();
    std::move(steering_history.begin() + 1, steering_history.end(), steering_history.begin());
    steering_history.back() = int(car.steer * 65536);
    if (ticks > 2 && (ticks & 1)) return;
    x += (-int(std::floor(car.lateral)) - x) >> 1;
    constexpr int turn = 1440 * 65536;
    int target = int((target_yaw + int64_t(delayed_steering) * (12 * track.steering_view)) % turn);
    int difference = yaw - target;
    if (difference >= turn / 2) yaw -= turn;
    if (difference <= -turn / 2) yaw += turn;
    int delta = target - yaw;
    if (ticks > 2) delta >>= 2;
    yaw += delta;

    // ROAD +0x30db1 sends yaw at full speed to the overlay and 3/2 to
    // the backing image. The sky drawer normalizes each origin once per frame.
    auto scroll = [](int64_t position, int64_t motion, unsigned w) {
        position -= motion;
        int pixels = int(position >> 17);
        int64_t period = int64_t(w) * 131072;
        if (pixels > 0) position -= period;
        else if (pixels <= -int(w)) position += period;
        return position;
    };
    front_scroll = scroll(front_scroll, int64_t(delta) * 2, track.skyline_width);
    back_scroll = scroll(back_scroll, int64_t(delta) * 3, track.sky_width);

    int dir = -(row.heading >> 3);
    int heading_change = -(next.heading >> 3) - dir;
    if (heading_change >= 720) heading_change -= 1440;
    else if (heading_change <= -720) heading_change += 1440;
    target_yaw = dir * 65536 + heading_change * sub * 1024;
}

void RaceSimulation::init_car_heights()
{
    for (auto& car : field) {
        sample_ground(track, car);
        sample_object_surface(track, car);
        car.height = car.ground_height;
        car.object_height = std::numeric_limits<int32_t>::max();
        car.object_slope = 0;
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
    ++race_clock;
    if (countdown) {
        const int before = countdown;
        camera.advance(track, field[player]);
        if (camera.at_grid()) {
            --countdown;
            step_countdown_preview(*this);
        }
        const bool first_red = before == 210 && countdown == 209;
        if (first_red || (before != countdown && countdown % 70 == 0)) {
            RaceEvent ev{};
            ev.kind = RaceEventKind::countdown_light;
            ev.tick = ticks;
            ev.id = unsigned(countdown);
            ev.flag = first_red;
            events.push_back(ev);
        }
        return;
    }

    ++ticks;
    for (CarImpact& impact : car_impacts) {
        if (impact.active && ticks - impact.start_tick >= CarImpact::frames * CarImpact::ticks_per_frame) {
            impact.active = false;
            impact.visible = false;
        }
    }

    std::array<uint32_t, cars> speeds_before{};
    for (int i = 0; i < cars; ++i)
        speeds_before[i] = field[i].speed;

    update_opponents_pace(*this);
    update_controllers(*this);
    step_weapons_before_move(*this);
    const auto previous = step_vehicles(*this);
    step_moving_objects(*this);
    const auto colliding_pairs = resolve_collisions(*this, previous, speeds_before);
    step_surfaces_and_laps(*this);
    evaluate_finish_gate();
    step_weapons_after_move(*this);
    camera.advance(track, field[player]);
    record_car_impacts(*this, colliding_pairs, speeds_before);
}

void RaceSimulation::evaluate_finish_gate()
{
    if (finish_status != 0 || demo_mode)
        return;
    int finished_cars = 0;
    for (const auto& car : field) {
        if (car.finish_rank >= 0)
            ++finished_cars;
    }
    const bool player_finished = field[player].finish_rank >= 0;
    if (finished_cars >= 3) {
        if (race_clock >= kTimeoutTicks)
            finish_status = 2;
        if (player_finished)
            finish_status = 1;
    }
    finished = (finish_status != 0);
}

void RaceSimulation::forfeit_race()
{
    finish_status = 2;
    finished = true;
}

bool RaceSimulation::is_within_camera_hearing(double world_distance) const noexcept
{
    const double len = double(track.length());
    if (len <= 0.0)
        return true;
    const double rel = std::remainder(world_distance - field[player].progress, len);
    return rel >= kCameraAudioBehind && rel <= kCameraAudioAhead;
}

}  // namespace road
