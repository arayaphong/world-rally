#include "road.h"
#include "road_collision.h"
#include "road_course_config.h"
#include "road_sim_physics.h"
#include "road_weapons.h"
#include "scene_ids.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <memory>
#include <stdexcept>
#include <thread>

extern "C" uint32_t road_input(const wrf_key bindings[6], const uint8_t keys[WRF_KEY_COUNT]);

namespace road {
namespace {
bool trace() { return std::getenv("WRF_TRACE") != nullptr; }

void report(const Race& race)
{
    const auto& car = race.field[race.player];
    std::fprintf(stderr, "road_state tick=%d speed=%u distance=%lld lateral=%d lap=%d throttle=%d steer=%d\n",
                 race.ticks, car.speed / 0xdbd, (long long)car.progress, int(car.lateral),
                 car.lap, int(bool(race.input & kAccelerate)), steer_direction(race.input));
}
}  // namespace

void Camera::advance(const Course& course, const Car& car)
{
    // ROAD reads the integral distance and interpolates between MAP rows in 16.16.
    int distance = int(std::fmod(car.progress, double(course.length())));
    int index = distance / section, sub = distance % section;
    const auto& prev = course.segment_at(index - 1);
    const auto& row = course.segment_at(index);
    const auto& next = course.segment_at(index + 1);
    int rise = row.elevation - prev.elevation;
    int next_rise = next.elevation - row.elevation;
    int ground_pitch = (rise * (section - sub) + next_rise * sub) * 16;
    slope += (ground_pitch - slope) >> 3;
    fly_in -= fly_in >> 5;
    int ground = row.elevation + ((next_rise * sub) >> 6);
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
    int target = int((target_yaw + int64_t(delayed_steering) * (12 * course.steering_view)) % turn);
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
    front_scroll = scroll(front_scroll, int64_t(delta) * 2, course.skyline.w);
    back_scroll = scroll(back_scroll, int64_t(delta) * 3, course.sky.w);

    int dir = -(row.heading >> 3);
    int heading_change = -(next.heading >> 3) - dir;
    if (heading_change >= 720) heading_change -= 1440;
    else if (heading_change <= -720) heading_change += 1440;
    target_yaw = dir * 65536 + heading_change * sub * 1024;
}

// Run one 70 Hz game tick. Frame pacing and sound are independent of this clock.
void Race::step()
{
    if (countdown) {
        const int before = countdown;
        camera.advance(course, field[player]);
        if (camera.at_grid()) --countdown;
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
    if (car_impact && ticks - car_impact->start_tick >= CarImpact::frames * CarImpact::ticks_per_frame)
        car_impact.reset();

    const uint32_t speed_before_contact = field[player].speed;
    const auto previous = step_vehicles(*this);
    const Car* other_car = resolve_collisions(*this, previous, speed_before_contact);
    step_surfaces_and_laps(*this);
    step_weapons(*this);
    camera.advance(course, field[player]);
    record_car_impact(*this, other_car, speed_before_contact);
}

namespace {
using Clock = std::chrono::steady_clock;
std::unique_ptr<Race> active;
Clock::time_point next_tick;
constexpr auto tick_period = std::chrono::nanoseconds(1000000000 / 70);
constexpr int max_catchup_ticks = 5;

int32_t handle_events(const wrf_host_v2* host, Race& race)
{
    auto pending = std::move(race.events);
    race.events.clear();
    for (const auto& ev : pending) {
        switch (ev.kind) {
        case RaceEventKind::countdown_light:
            if (ev.flag && trace()) std::fprintf(stderr, "road_first_red\n");
            if (race.course.effects_enabled) {
                if (int32_t s = host->play_effect(host->context, ev.id ? 30 : 31)) return s;
            }
            if (!ev.id && trace()) std::fprintf(stderr, "road_green\n");
            break;
        case RaceEventKind::car_impact:
            if (race.course.effects_enabled) {
                if (int32_t s = host->play_effect(host->context, WRF_ROAD_CAR_IMPACT)) return s;
            }
            if (trace())
                std::fprintf(stderr, "road_car_impact tick=%d x=%d y=%d visible=%d\n",
                             ev.tick, ev.x, ev.y, int(ev.flag));
            break;
        case RaceEventKind::track_contact:
            if (trace())
                std::fprintf(stderr, "road_contact tick=%d object=%#x distance=%.2f lateral=%.2f speed=%u->%u\n",
                             ev.tick, ev.id, ev.distance, ev.lateral,
                             ev.speed_before / 0xdbd, ev.speed_after / 0xdbd);
            break;
        case RaceEventKind::bump:
            if (trace()) std::fprintf(stderr, "road_bump tick=%d distance=%.2f\n", ev.tick, ev.distance);
            break;
        case RaceEventKind::tyre_spray:
            if (trace())
                std::fprintf(stderr, "road_spray tick=%d kind=%s distance=%.2f lateral=%.2f\n",
                             ev.tick, ev.spray == TyreSpray::water ? "water" : "dust",
                             ev.distance, ev.lateral);
            break;
        case RaceEventKind::lap_advance:
        case RaceEventKind::weapon_pickup:
            break;
        }
    }
    return 0;
}

int32_t enter(const wrf_host_v2* host, wrf_state_v2* state, uint32_t id)
{
    try {
        if (id != WRF_SCENE_ROAD || host->abi_version != WRF_SCENE_ABI_V2 || host->struct_size < sizeof(*host) ||
            !host->set_track || !host->set_engine || !host->play_effect)
            throw std::runtime_error("road requires host scene and audio services");
        const CourseConfig* config = find_course_config(state->course);
        if (!state->grid_ready || !config)
            throw std::runtime_error("expected a valid race course handoff");
        auto race = std::make_unique<Race>();
        race->course.load(*host, *config);
        int seen = 0, players = 0;
        for (int i = 0; i < cars; ++i) {
            const auto& entry = state->grid[i];
            uint32_t type = entry.driver;
            if (type >= cars || (seen & (1 << type))) throw std::runtime_error("invalid race grid");
            seen |= 1 << type;
            if (entry.is_player) { race->player = i; ++players; }
            Car& car = race->field[i];
            car.id = int(type);
            car.steering_limit = car_tuning(int(type)).turn / 65536.;
            car.alternate_color = entry.alternate_color;
            car.progress = race->course.length() - 1000 + (7 - i) * 64;
            car.lateral = i % 2 ? -128 : 128;
        }
        if (players != 1) throw std::runtime_error("race grid needs one selected driver");
        race->rank = race->player + 1;
        race->credits = int(state->credits);
        race->limit = int(state->lap_limit);
        race->camera.advance(race->course, race->field[race->player]);
        race->draw_if_changed();
        int32_t result = host->present_frame(host->context, race->frame.data(), race->course.palette.data());
        if (result) return result;
        if ((result = host->set_track(host->context, race->course.music_track, race->course.music_volume)))
            return result;
        if (race->course.effects_enabled) {
            if ((result = host->set_engine(host->context, 0, false))) return result;
            if ((result = host->play_effect(host->context, 1))) return result;
        }
        state->grid_ready = 0;
        next_tick = Clock::now() + tick_period;
        active = std::move(race);
        if (trace()) {
            std::fprintf(stderr, "road_ready course=%s lap_limit=%d driver=%d name=%.3s\n",
                         active->course.name.c_str(), active->limit,
                         active->field[active->player].id, state->driver_name);
            report(*active);
        }
        return 0;
    } catch (const std::exception& e) {
        std::fprintf(stderr, "road: %s\n", e.what());
        return 1;
    }
}

void quit(wrf_state_v2* state, wrf_result_v2* result)
{
    state->fade_in_menu = 1;
    result->action = WRF_RELOAD;
    result->next_scene = WRF_SCENE_START;
    if (trace()) std::fprintf(stderr, "road_quit transition=1\n");
}

int32_t update(const wrf_host_v2* host, wrf_state_v2* state, wrf_result_v2* result)
{
    try {
        Race& race = *active;
        result->action = WRF_CONTINUE;
        const auto engine_speed = [&] { return race.field[race.player].speed / 0xdbd; };
        const auto engine_throttle = [&] {
            return !race.paused && !race.finished && (race.input & kAccelerate);
        };
        const auto old_speed = engine_speed();
        const bool old_throttle = engine_throttle();
        const bool was_paused = race.paused;
        for (;;) {
            wrf_key_event event;
            if (int32_t status = host->poll_key(host->context, &event)) return status;
            if (event.key == WRF_KEY_NONE) break;
            bool edge = event.pressed && !race.keys[event.key];
            race.keys[event.key] = event.pressed;
            if (edge && event.key == WRF_KEY_ESCAPE) {
                if (race.finished) { quit(state, result); return 0; }
                race.paused = !race.paused;
                race.quit_selected = false;
                if (trace()) std::fprintf(stderr, "road_pause active=%d\n", race.paused);
            } else if (race.paused && edge && (event.key == WRF_KEY_UP || event.key == WRF_KEY_DOWN)) {
                race.quit_selected = !race.quit_selected;
            } else if (edge && event.key == WRF_KEY_ENTER && (race.paused || race.finished)) {
                if (race.finished || race.quit_selected) { quit(state, result); return 0; }
                race.paused = false;
            }
            uint32_t input = road_input(race.course.bindings.data(), race.keys.data());
            if (race.input != input) { race.input = input; if (trace()) report(race); }
        }
        auto now = Clock::now();
        if (was_paused || race.paused || race.finished) next_tick = now + tick_period;
        int stepped = 0;
        while (!race.paused && !race.finished && next_tick <= now && stepped < max_catchup_ticks) {
            race.step();
            if (int32_t s = handle_events(host, race)) return s;
            if (trace() && !race.countdown && race.ticks && race.ticks % 70 == 0) report(race);
            next_tick += tick_period;
            ++stepped;
        }
        if (!race.paused && !race.finished && next_tick <= now) {
            next_tick = now + tick_period;
        }
        if (race.draw_if_changed()) {
            if (int32_t s = host->present_frame(host->context, race.frame.data(), race.course.palette.data())) return s;
        }
        if (race.course.effects_enabled && (old_speed != engine_speed() || old_throttle != engine_throttle())) {
            if (int32_t s = host->set_engine(host->context, engine_speed(), engine_throttle())) return s;
        }
        std::this_thread::sleep_until(next_tick);
        return 0;
    } catch (const std::exception& e) {
        std::fprintf(stderr, "road: %s\n", e.what());
        return 1;
    }
}

void leave(const wrf_host_v2* host, wrf_state_v2*)
{
    host->set_track(host->context, 0, 0);
    active.reset();
}
}  // namespace
}  // namespace road

extern "C" const wrf_scene_v2* wrf_get_scene()
{
    static const wrf_scene_v2 scene{WRF_SCENE_ABI_V2, sizeof(wrf_scene_v2),
                                    road::enter, road::update, road::leave};
    return &scene;
}
