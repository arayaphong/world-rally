#include "road.h"
#include "scene_ids.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <memory>
#include <stdexcept>
#include <thread>

extern "C" uint32_t road_input(const uint8_t bindings[6], const uint8_t keys[256]);
extern "C" uint32_t road_next_speed(uint32_t, uint32_t, uint32_t, uint32_t);

namespace scotland {
namespace {
constexpr uint32_t accelerate = 0x20000000, left = 0x80000000, right = 0x40000000;
struct Tuning { uint32_t top, rate, turn, turn_rate; };
// ROAD object 1, +0x4ec38, eight car templates of 0x14c bytes.
constexpr Tuning tuning[cars] = {
    {458752,1536,688128,12032}, {491520,1024,671744,11264},
    {458752,1536,688128,12032}, {475136,848,688128,11008},
    {491520,1024,671744,11264}, {532480,768,704512,8704},
    {475136,848,688128,11008}, {524288,768,704512,8704}
};

uint32_t read32(const uint8_t* p)
{
    return uint32_t(p[0]) | uint32_t(p[1]) << 8 | uint32_t(p[2]) << 16 | uint32_t(p[3]) << 24;
}
void put32(uint8_t* p, uint32_t v)
{
    for (int i = 0; i < 4; ++i) p[i] = uint8_t(v >> (8*i));
}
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
    for (int i = 0; i < cars; ++i) {
        Car& car = field[i];
        bool human = i == player;
        const auto& spec = tuning[car.id];
        int segment_index = int(car.progress / section);
        const auto& row = course.segment_at(segment_index);
        unsigned surface = row.surface[car.lateral < -400 ? 0 : car.lateral > 400 ? 2 : 1] / 2;
        // First eight Scotland surface coefficients from ROAD +0x4d296.
        const double factor = surface < 5 ? 1.0 : surface == 5 ? .5 : .6875;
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
            car.lateral = std::clamp(car.lateral + car.steer - turn * 94., -800., 800.);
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
        int lap = int(car.progress / course.length());
        if (lap > car.lap) {
            unsigned duration = unsigned(ticks) - car.lap_start;
            if (car.lap && (car.best_lap == 0 || duration < car.best_lap)) car.best_lap = duration;
            car.lap_start = ticks;
            car.lap = lap;
            if (human && lap > limit) finished = true;
        }
    }
    Car& driver = field[player];
    // Contact with a car in the same lane trades speed and pushes the cars apart.
    for (int i = 0; i < cars; ++i) {
        if (i == player) continue;
        auto& other = field[i];
        double separation = std::remainder(other.progress - driver.progress, double(course.length()));
        if (separation >= 0 && separation < 18 && std::abs(other.lateral-driver.lateral)<66 &&
            driver.speed > other.speed) {
            uint32_t diff = (driver.speed-other.speed)/2;
            driver.speed -= diff;
            other.speed += diff;
            driver.lateral += other.lateral > driver.lateral ? -3 : 3;
        }
    }
    rank = 1;
    for (const auto& other : field) if (other.progress > driver.progress) ++rank;
    camera.advance(course, driver);
}

namespace {
using Clock = std::chrono::steady_clock;
std::unique_ptr<Race> active;
Clock::time_point next_tick;
constexpr auto tick_period = std::chrono::nanoseconds(1000000000 / 70);

int32_t enter(const wrf_host_v1* host, wrf_state_v1* state, uint32_t id)
{
    try {
        if (id != WRF_SCENE_ROAD || host->struct_size < sizeof(*host) ||
            !host->set_track || !host->set_engine || !host->play_effect)
            throw std::runtime_error("road requires host scene and audio services");
        if (read32(state->bytes+0xd3) != 0x12345678 || read32(state->bytes+0xc7) != UINT32_MAX)
            throw std::runtime_error("expected a Scotland race handoff");
        auto race = std::make_unique<Race>();
        race->course.load(*host);
        int seen = 0, players = 0;
        for (int i = 0; i < cars; ++i) {
            const auto* row = state->bytes + i * 24;
            uint32_t type = read32(row);
            if (type >= cars || (seen & (1<<type))) throw std::runtime_error("invalid race grid");
            seen |= 1<<type;
            if (read32(row+4)&2) { race->player = i; ++players; }
            Car& car = race->field[i];
            car.id = int(type);
            car.steering_limit = tuning[type].turn / 65536.;
            car.alternate_color = (read32(row+4) & 1) != 0;
            car.progress = race->course.length() - 1000 + (7-i)*64;
            car.lateral = i % 2 ? -128 : 128;
        }
        if (players != 1) throw std::runtime_error("race grid needs one selected driver");
        race->rank = race->player+1;
        race->credits = int(~read32(state->bytes+0xc3) & 0xff);
        race->limit = state->bytes[0xcf] == 0xff ? 3 : 4;
        race->camera.advance(race->course, race->field[race->player]);
        race->draw_if_changed();
        int32_t result = host->present_frame(host->context, race->frame.data(), race->course.palette.data());
        if (result) return result;
        if ((result = host->set_track(host->context, 5, race->course.music_volume))) return result;
        if (race->course.effects_enabled) {
            if ((result = host->set_engine(host->context, 0, false))) return result;
            if ((result = host->play_effect(host->context, 1))) return result;
        }
        put32(state->bytes+0xd3,0);
        next_tick = Clock::now() + tick_period;
        active = std::move(race);
        if (trace()) {
            std::fprintf(stderr,"road_ready course=Scotland lap_limit=%d driver=%d name=%.3s\n",
                         active->limit,active->field[active->player].id,
                         reinterpret_cast<const char*>(state->bytes+0xc0));
            report(*active);
        }
        return 0;
    } catch (const std::exception& e) {
        std::fprintf(stderr,"road: %s\n",e.what());
        return 1;
    }
}

void quit(wrf_state_v1* state, wrf_result_v1* result)
{
    put32(state->bytes+0xcb,1);
    put32(state->bytes+0xd3,0x12345678);
    result->action = WRF_RELOAD;
    result->next_scene = WRF_SCENE_START;
    if (trace()) std::fprintf(stderr,"road_quit transition=1\n");
}

int32_t update(const wrf_host_v1* host, wrf_state_v1* state, wrf_result_v1* result)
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
        uint8_t scan; uint32_t has_key;
        for (;;) {
            if (int32_t status = host->poll_key(host->context,&scan,&has_key)) return status;
            if (!has_key) break;
            if (scan == 0xe0 || scan == 0xe1) continue;
            uint8_t key = scan & 127;
            bool pressed = !(scan & 128), edge = pressed && !race.keys[key];
            race.keys[key] = pressed;
            if (edge && key == 1) {
                if (race.finished) { quit(state,result); return 0; }
                race.paused = !race.paused;
                race.quit_selected = false;
                if (trace()) std::fprintf(stderr,"road_pause active=%d\n",race.paused);
            } else if (race.paused && edge && (key == 72 || key == 80)) {
                race.quit_selected = !race.quit_selected;
            } else if (edge && key == 28 && (race.paused || race.finished)) {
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
            race.step();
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

void leave(const wrf_host_v1* host, wrf_state_v1*)
{
    host->set_track(host->context,0,0);
    active.reset();
}
}
}

extern "C" const wrf_scene_v1* wrf_get_scene()
{
    static const wrf_scene_v1 scene{WRF_SCENE_ABI_V1,sizeof(wrf_scene_v1),
                                    scotland::enter,scotland::update,scotland::leave};
    return &scene;
}
