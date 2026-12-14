#include "road.h"
#include "scene_ids.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <limits>
#include <memory>
#include <stdexcept>
#include <thread>

extern "C" uint32_t road_input(const wrf_key bindings[6], const uint8_t keys[WRF_KEY_COUNT]);
extern "C" uint32_t road_next_speed(uint32_t, uint32_t, uint32_t, uint32_t);

namespace scotland {
namespace {
constexpr uint32_t accelerate = 0x20000000, left = 0x80000000, right = 0x40000000;
// Car contact footprint in Scotland track units.
constexpr int car_half_width = 41, car_height = 46, car_length = 20, lateral_limit = 800;
struct Tuning { uint32_t top, rate, turn, turn_rate; };
// ROAD object 1, +0x4ec38, eight car templates of 0x14c bytes.
constexpr Tuning tuning[cars] = {
    {458752,1536,688128,12032}, {491520,1024,671744,11264},
    {458752,1536,688128,12032}, {475136,848,688128,11008},
    {491520,1024,671744,11264}, {532480,768,704512,8704},
    {475136,848,688128,11008}, {524288,768,704512,8704}
};

int direction(uint32_t input)
{
    return int(bool(input & right)) - int(bool(input & left));
}
bool trace() { return std::getenv("WRF_TRACE") != nullptr; }

void report(const Race& race)
{
    const auto& car = race.field[race.player];
    std::fprintf(stderr, "road_state tick=%d speed=%u distance=%lld lateral=%d lap=%d throttle=%d steer=%d\n",
                 race.ticks, car.speed / 0xdbd, (long long)car.progress, int(car.lateral),
                 car.lap, int(bool(race.input & accelerate)), direction(race.input));
}

struct Position {
    double lateral, progress;
};

struct Crossing {
    double time = -std::numeric_limits<double>::infinity();
    double exit = 1;
    double boundary{};
    bool side{};
};

bool clip_axis(double from, double to, double low, double high, bool side, Crossing& crossing)
{
    if (from == to) return from > low && from < high;
    double enter = (low - from) / (to - from);
    double leave = (high - from) / (to - from);
    if (enter > leave) std::swap(enter, leave);
    if (enter > crossing.time) {
        crossing.time = enter;
        crossing.boundary = to > from ? low : high;
        crossing.side = side;
    }
    crossing.exit = std::min(crossing.exit, leave);
    return crossing.time < crossing.exit && crossing.exit > 0;
}

struct TrackHit {
    const Obstacle* object{};
    Crossing crossing{1, 1};
};

TrackHit track_hit(const Course& course, Position from, Position to, bool& on_bump)
{
    TrackHit hit;
    double first_bump = 1;
    int first_row = int(std::floor((from.progress - course.obstacle_reach) / section));
    int last_row = int(std::floor((to.progress + car_length + course.obstacle_reach) / section));
    for (int row = first_row; row <= last_row; ++row) {
        for (const auto& object : course.obstacles[course.segment_at(row).group]) {
            double near = row * section + object.near;
            double far = row * section + object.far;
            Crossing crossing;
            if (!clip_axis(from.lateral, to.lateral, object.left - car_half_width,
                           object.right + car_half_width, true, crossing) ||
                !clip_axis(from.progress, to.progress, near - car_length, far, false, crossing))
                continue;

            double time = std::max(0., crossing.time);
            double car_progress = from.progress + (to.progress - from.progress) * time;
            double car_bottom = course.elevation_at((near + far) / 2) - course.elevation_at(car_progress);
            if (car_bottom < object.top || car_bottom - car_height > object.bottom) continue;
            if (object.bump) {
                first_bump = std::min(first_bump, time);
            } else if (crossing.time >= 0 && crossing.time < hit.crossing.time) {
                hit = {&object, crossing};
            }
        }
    }
    on_bump |= first_bump < hit.crossing.time;
    return hit;
}

std::optional<unsigned> resolve_track(const Course& course, Position from, Car& car,
                                      bool& blocked_ahead, bool& on_bump)
{
    Position to{car.lateral, car.progress};
    std::optional<unsigned> contact;
    blocked_ahead = false;
    // After the first hit the remaining motion is along one axis. Check that
    // movement too, so steering along a wall can still hit a front obstacle.
    for (int axis = 0; axis < 2; ++axis) {
        const auto [object, crossing] = track_hit(course, from, to, on_bump);
        if (!object) break;
        contact = object->id;
        if (crossing.side) {
            from = {crossing.boundary, from.progress + (to.progress - from.progress) * crossing.time};
            to.lateral = from.lateral;
            car.speed -= car.speed / 16;
        } else {
            from = {from.lateral + (to.lateral - from.lateral) * crossing.time, crossing.boundary};
            to.progress = from.progress;
            car.speed /= 4;
            blocked_ahead = true;
        }
    }
    car.lateral = to.lateral;
    car.progress = to.progress;
    return contact;
}

bool resolve_car(const Course& course, Position start, Car& driver, Position other_start, Car& other)
{
    double length = course.length();
    double gap = std::remainder(start.progress - other_start.progress, length);
    double end_gap = gap + (driver.progress - start.progress) - (other.progress - other_start.progress);
    Crossing crossing;
    if (!clip_axis(start.lateral - other_start.lateral, driver.lateral - other.lateral,
                   -2 * car_half_width, 2 * car_half_width, true, crossing) ||
        !clip_axis(gap, end_gap, -car_length, car_length, false, crossing) ||
        crossing.time < 0)
        return false;

    if (std::abs(course.elevation_at(driver.progress) - course.elevation_at(other.progress)) > car_height)
        return false;
    if (crossing.side) {
        double correction = crossing.boundary - (driver.lateral - other.lateral);
        driver.lateral = std::clamp(driver.lateral + correction / 2, -double(lateral_limit), double(lateral_limit));
        other.lateral = driver.lateral - crossing.boundary;
        driver.speed -= driver.speed / 8;
        other.speed -= other.speed / 8;
    } else {
        bool driver_behind = crossing.boundary < 0;
        Car& behind = driver_behind ? driver : other;
        Car& ahead = driver_behind ? other : driver;
        behind.progress -= std::abs(end_gap - crossing.boundary);
        uint32_t closing_speed = behind.speed - std::min(behind.speed, ahead.speed);
        behind.speed = std::min(behind.speed, ahead.speed) * 3 / 4;
        ahead.speed += closing_speed / 4;
    }
    return true;
}

void update_surface_effects(const Course& course, Car& car)
{
    const auto& row = course.segment_at(int(car.progress / section));
    const Surface surface = row.surface_at(car.lateral);
    // ROAD +0x508f7 sinks the car to the surface's depth and lifts it at one unit per tick.
    if (surface.water_depth) {
        uint32_t limit = surface.water_depth << 16;
        car.water_depth = std::min(limit, car.water_depth + std::max(0x4000u, car.speed / 16));
    } else {
        car.water_depth -= std::min(car.water_depth, 0x10000u);
    }

    car.spray = TyreSpray::none;
    if (!course.dust_enabled || !car.speed) return;
    // The original spray pulses for sixteen moving ticks and rests for four.
    if (car.spray_timer > 0) car.spray = surface.spray;
    if (--car.spray_timer <= -4) car.spray_timer = 16;
}
}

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
    std::move(steering_history.begin()+1, steering_history.end(), steering_history.begin());
    steering_history.back() = int(car.steer * 65536);
    if (ticks > 2 && (ticks & 1)) return;
    x += (-int(std::floor(car.lateral)) - x) >> 1;
    constexpr int turn = 1440 * 65536;
    int target = int((target_yaw + int64_t(delayed_steering) * (12 * course.steering_view)) % turn);
    int difference = yaw - target;
    if (difference >= turn/2) yaw -= turn;
    if (difference <= -turn/2) yaw += turn;
    int delta = target - yaw;
    if (ticks > 2) delta >>= 2;
    yaw += delta;

    // ROAD +0x30db1 sends yaw at full speed to the overlay and 3/2 to
    // the backing image. The sky drawer normalizes each origin once per frame.
    auto scroll = [](int64_t position, int64_t motion, unsigned width) {
        position -= motion;
        int pixels = int(position >> 17);
        int64_t period = int64_t(width) * 131072;
        if (pixels > 0) position -= period;
        else if (pixels <= -int(width)) position += period;
        return position;
    };
    front_scroll = scroll(front_scroll, int64_t(delta) * 2, course.skyline.w);
    back_scroll = scroll(back_scroll, int64_t(delta) * 3, course.sky.w);

    int direction = -(row.heading >> 3);
    int heading_change = -(next.heading >> 3) - direction;
    if (heading_change >= 720) heading_change -= 1440;
    else if (heading_change <= -720) heading_change += 1440;
    target_yaw = direction * 65536 + heading_change * sub * 1024;
}

// Run one 70 Hz game tick. Frame pacing and sound are independent of this clock.
void Race::step()
{
    if (countdown) {
        camera.advance(course, field[player]);
        if (camera.at_grid()) --countdown;
        return;
    }
    ++ticks;
    if (car_impact && ticks - car_impact->start_tick >= CarImpact::frames * CarImpact::ticks_per_frame)
        car_impact.reset();
    std::array<Position, cars> previous{};
    for (int i = 0; i < cars; ++i) {
        Car& car = field[i];
        previous[i] = {car.lateral, car.progress};
        bool human = i == player;
        const auto& spec = tuning[car.id];
        int segment_index = int(car.progress / section);
        const auto& row = course.segment_at(segment_index);
        double factor = row.surface_at(car.lateral).speed_factor;
        double slope = (course.segment_at(segment_index + 1).elevation - row.elevation) / 64.0;
        uint32_t flags = human ? input : accelerate;
        uint32_t limit_speed = uint32_t(std::max(65536., spec.top * factor - slope * 32768.));
        uint32_t rate = uint32_t(std::max(128., spec.rate * factor - slope * 256.));
        car.speed = road_next_speed(car.speed,rate,limit_speed,flags);
        int steering = direction(flags);
        double target = steering * (spec.turn / 65536.0) * (car.speed / double(spec.top));
        double turn_step = std::max(.02, (spec.turn_rate / 65536.0) * car.speed / spec.top);
        // On reversing input the old lock must release before applying the
        // new lock. Preserve gradual turn-in from centre.
        if (target * car.steer < 0) car.steer = 0;
        car.steer += std::clamp(target-car.steer, -turn_step, turn_step);
        double advance = car.speed / 65536.;
        double turn = std::remainder(course.heading_at(car.progress + advance) -
                                     course.heading_at(car.progress), 6.283185307179586);
        if (human) {
            double steer = car.steer;
            // Keep steering effective while the obstacle holds the car at low speed.
            if (blocked_ahead && steering && (flags & accelerate) && std::abs(steer) < 2)
                steer = steering * 2.;
            car.lateral = std::clamp(car.lateral + steer - turn * 94.,
                                     -double(lateral_limit), double(lateral_limit));
        } else {
            // Opponents track their grid lanes and move aside for a nearby car.
            double lane = i % 2 ? -128 : 128;
            const Car& lead = field[(i + cars - 1) % cars];
            if (lead.progress > car.progress && lead.progress - car.progress < 100 &&
                std::abs(lead.lateral - lane) < 80)
                lane += lane > 0 ? 118 : -118;
            car.lateral += std::clamp(lane - car.lateral, -1.6, 1.6);
        }
        car.progress += advance;
    }

    Car& driver = field[player];
    const auto speed_before_contact = driver.speed;
    bool bump = false;
    auto contact = resolve_track(course, previous[player], driver, blocked_ahead, bump);
    if (bump && !on_bump && !contact && driver.speed >= 0x28000) {
        driver.speed -= driver.speed / 8;
        if (trace()) std::fprintf(stderr, "road_bump tick=%d distance=%.2f\n", ticks, driver.progress);
    }
    on_bump = bump;
    const Car* other_car = nullptr;
    for (int i = 0; i < cars; ++i) {
        if (i != player && resolve_car(course, previous[player], driver, previous[i], field[i])) {
            contact = 0x2000 + field[i].id;
            other_car = &field[i];
        }
    }
    if (contact && contact != last_contact && trace())
        std::fprintf(stderr, "road_contact tick=%d object=%#x distance=%.2f lateral=%.2f speed=%u->%u\n",
                     ticks, *contact, driver.progress, driver.lateral, speed_before_contact / 0xdbd,
                     driver.speed / 0xdbd);
    last_contact = contact;

    for (int i = 0; i < cars; ++i) {
        Car& car = field[i];
        update_surface_effects(course, car);
        int lap = int(car.progress / course.length());
        if (lap > car.lap) {
            unsigned duration = unsigned(ticks) - car.lap_start;
            if (car.lap && (car.best_lap == 0 || duration < car.best_lap)) car.best_lap = duration;
            car.lap_start = ticks;
            car.lap = lap;
            if (i == player && lap > limit) finished = true;
        }
    }
    rank = 1;
    for (const auto& other : field) if (other.progress > driver.progress) ++rank;
    camera.advance(course, driver);

    if (other_car) {
        if (!car_impact) car_impact = CarImpact{ticks};
        if (speed_before_contact) {
            // ROAD projects the midpoint in the near-car plane and keeps an animation in progress.
            double elevation = (course.elevation_at(driver.progress) + course.elevation_at(other_car->progress)) / 2;
            car_impact->x = (width - CarImpact::size) / 2 + camera.x +
                            int(std::floor((driver.lateral + other_car->lateral) / 2));
            car_impact->y = 87 + camera.y - int(std::floor(elevation)) - car_height / 2;
            car_impact->visible = true;
        }
    }
}

namespace {
using Clock = std::chrono::steady_clock;
std::unique_ptr<Race> active;
Clock::time_point next_tick;
constexpr auto tick_period = std::chrono::nanoseconds(1000000000 / 70);

int32_t enter(const wrf_host_v2* host, wrf_state_v2* state, uint32_t id)
{
    try {
        if (id != WRF_SCENE_ROAD || host->abi_version != WRF_SCENE_ABI_V2 || host->struct_size < sizeof(*host) ||
            !host->set_track || !host->set_engine || !host->play_effect)
            throw std::runtime_error("road requires host scene and audio services");
        if (!state->grid_ready || state->course != WRF_COURSE_SCOTLAND)
            throw std::runtime_error("expected a Scotland race handoff");
        auto race = std::make_unique<Race>();
        race->course.load(*host);
        int seen = 0, players = 0;
        for (int i = 0; i < cars; ++i) {
            const auto& entry = state->grid[i];
            uint32_t type = entry.driver;
            if (type >= cars || (seen & (1<<type))) throw std::runtime_error("invalid race grid");
            seen |= 1<<type;
            if (entry.is_player) { race->player = i; ++players; }
            Car& car = race->field[i];
            car.id = int(type);
            car.steering_limit = tuning[type].turn / 65536.;
            car.alternate_color = entry.alternate_color;
            car.progress = race->course.length() - 1000 + (7-i)*64;
            car.lateral = i % 2 ? -128 : 128;
        }
        if (players != 1) throw std::runtime_error("race grid needs one selected driver");
        race->rank = race->player+1;
        race->credits = int(state->credits);
        race->limit = int(state->lap_limit);
        race->camera.advance(race->course, race->field[race->player]);
        race->draw_if_changed();
        int32_t result = host->present_frame(host->context, race->frame.data(), race->course.palette.data());
        if (result) return result;
        if ((result = host->set_track(host->context, 5, race->course.music_volume))) return result;
        if (race->course.effects_enabled) {
            if ((result = host->set_engine(host->context, 0, false))) return result;
            if ((result = host->play_effect(host->context, 1))) return result;
        }
        state->grid_ready = 0;
        next_tick = Clock::now() + tick_period;
        active = std::move(race);
        if (trace()) {
            std::fprintf(stderr,"road_ready course=Scotland lap_limit=%d driver=%d name=%.3s\n",
                         active->limit,active->field[active->player].id,
                         state->driver_name);
            report(*active);
        }
        return 0;
    } catch (const std::exception& e) {
        std::fprintf(stderr,"road: %s\n",e.what());
        return 1;
    }
}

void quit(wrf_state_v2* state, wrf_result_v2* result)
{
    state->fade_in_menu = 1;
    result->action = WRF_RELOAD;
    result->next_scene = WRF_SCENE_START;
    if (trace()) std::fprintf(stderr,"road_quit transition=1\n");
}

int32_t update(const wrf_host_v2* host, wrf_state_v2* state, wrf_result_v2* result)
{
    try {
        Race& race = *active;
        result->action = WRF_CONTINUE;
        const auto engine_speed = [&] { return race.field[race.player].speed / 0xdbd; };
        const auto engine_throttle = [&] {
            return !race.paused && !race.finished && (race.input & accelerate);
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
                if (race.finished) { quit(state,result); return 0; }
                race.paused = !race.paused;
                race.quit_selected = false;
                if (trace()) std::fprintf(stderr,"road_pause active=%d\n",race.paused);
            } else if (race.paused && edge && (event.key == WRF_KEY_UP || event.key == WRF_KEY_DOWN)) {
                race.quit_selected = !race.quit_selected;
            } else if (edge && event.key == WRF_KEY_ENTER && (race.paused || race.finished)) {
                if (race.finished || race.quit_selected) { quit(state,result); return 0; }
                race.paused = false;
            }
            uint32_t input = road_input(race.course.bindings.data(),race.keys.data());
            if (race.input != input) { race.input = input; if (trace()) report(race); }
        }
        auto now = Clock::now();
        if (was_paused || race.paused || race.finished) next_tick = now + tick_period;
        while (!race.paused && !race.finished && next_tick <= now) {
            int before = race.countdown;
            auto before_spray = race.field[race.player].spray;
            race.step();
            if (race.car_impact && race.car_impact->start_tick == race.ticks) {
                if (race.course.effects_enabled) {
                    if (int32_t status = host->play_effect(host->context, WRF_ROAD_CAR_IMPACT)) return status;
                }
                if (trace())
                    std::fprintf(stderr, "road_car_impact tick=%d x=%d y=%d visible=%d\n", race.ticks,
                                 race.car_impact->x, race.car_impact->y, race.car_impact->visible);
            }
            const auto& player = race.field[race.player];
            if (player.spray != TyreSpray::none && player.spray != before_spray && trace())
                std::fprintf(stderr, "road_spray tick=%d kind=%s distance=%.2f lateral=%.2f\n",
                             race.ticks, player.spray == TyreSpray::water ? "water" : "dust",
                             player.progress, player.lateral);
            bool first_red = before == 210 && race.countdown == 209;
            if (first_red && trace())
                std::fprintf(stderr,"road_first_red\n");
            if (first_red || (before != race.countdown && race.countdown % 70 == 0)) {
                if (race.course.effects_enabled) {
                    if (int32_t s = host->play_effect(host->context,race.countdown ? 30 : 31)) return s;
                }
                if (!race.countdown && trace()) std::fprintf(stderr,"road_green\n");
            }
            if (trace() && !race.countdown && race.ticks && race.ticks%70==0) report(race);
            next_tick += tick_period;
        }
        if (race.draw_if_changed()) {
            if (int32_t s = host->present_frame(host->context,race.frame.data(),race.course.palette.data())) return s;
        }
        if (race.course.effects_enabled && (old_speed != engine_speed() || old_throttle != engine_throttle())) {
            if (int32_t s = host->set_engine(host->context, engine_speed(), engine_throttle())) return s;
        }
        std::this_thread::sleep_until(next_tick);
        return 0;
    } catch (const std::exception& e) {
        std::fprintf(stderr,"road: %s\n",e.what());
        return 1;
    }
}

void leave(const wrf_host_v2* host, wrf_state_v2*)
{
    host->set_track(host->context,0,0);
    active.reset();
}
}
}

extern "C" const wrf_scene_v2* wrf_get_scene()
{
    static const wrf_scene_v2 scene{WRF_SCENE_ABI_V2,sizeof(wrf_scene_v2),
                                    scotland::enter,scotland::update,scotland::leave};
    return &scene;
}
