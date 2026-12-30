#include "road.h"
#include "road_controller.h"
#include "road_course_config.h"
#include "road_demo.h"
#include "road_feedback.h"
#include "road_handoff.h"
#include "road_input.h"
#include "road_pause.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "scene_ids.h"
#include "scene_module.h"
#include "trace.h"
#include "track_files.h"
#include <optional>
#include <stdexcept>
#include <string_view>

namespace road {
namespace {
constexpr int ticks_per_second = 70;
constexpr int demo_length = 50 * ticks_per_second;

const CourseConfig& course_of(const wrf_state_v2& state)
{
    const CourseConfig* course = find_course_config(state.course);
    if (!state.grid_ready || !course) throw std::runtime_error("expected a valid race course handoff");
    return *course;
}

std::string_view world_of(const wrf::Host& host)
{
    const auto chosen = host.world_renderer();
    return chosen.empty() ? default_world_renderer : chosen;
}

RaceSimulation race_on(const wrf::Host& host, const CourseConfig& course, bool demonstration)
{
    RaceSimulation sim;
    sim.demo_mode = demonstration;
    sim.track = load_track(host, course);
    return sim;
}

void log_driving(const RaceSimulation& sim)
{
    const Car& car = sim.field[sim.player];
    const auto buttons = car.controls.buttons();
    wrf::trace("road_state tick={} speed={} distance={} lateral={} lap={} throttle={:d} steer={}", sim.race.ticks,
               kmh(car.speed), static_cast<long long>(car.progress), static_cast<int>(car.lateral), car.timing.lap,
               bool(buttons & kAccelerate), steer_direction(buttons));
}

void log_start(const RaceSimulation& sim, const RoadKeyboard& keyboard, const wrf_state_v2& state)
{
    if (sim.demo_mode) wrf::trace("rolling_enter course={} id={}", sim.track.name, state.course);
    const auto& codes = sim.track.setup.bindings;
    const auto& keys = keyboard.bindings();
    wrf::trace("road_bindings cfg={:02x},{:02x},{:02x},{:02x},{:02x},{:02x} keys={},{},{},{},{},{}", codes[0], codes[1],
               codes[2], codes[3], codes[4], codes[5], keys[0], keys[1], keys[2], keys[3], keys[4], keys[5]);
    const std::string_view name(state.driver_name, sizeof(state.driver_name));
    wrf::trace("road_ready course={} lap_limit={} driver={} name={}", sim.track.name, sim.race.lap_limit,
               sim.field[sim.player].id, name.substr(0, name.find('\0')));
    log_driving(sim);
}

// Logs when the player first moves, together with the picture that shows it. That may come some ticks later.
class ResponseLog {
public:
    void after_step(const RaceSimulation& sim, std::uint32_t speed_before, double progress_before)
    {
        const Car& car = sim.field[sim.player];
        if (moved_ || sim.race.countdown > 0 || (car.speed == speed_before && car.progress == progress_before)) return;
        moved_ = true;
        waiting_ = Move{sim.race.ticks, car.controls.buttons(), car.speed, car.progress};
    }
    void after_picture()
    {
        ++pictures_;
        if (!waiting_) return;
        wrf::trace("road_first_response tick={} frame={} input={} throttle={:d} speed_fp={} speed={} distance={:.4f}",
                   waiting_->tick, pictures_, wrf::hex(waiting_->buttons), bool(waiting_->buttons & kAccelerate),
                   waiting_->speed, kmh(waiting_->speed), waiting_->progress);
        waiting_.reset();
    }

private:
    struct Move {
        int tick;
        std::uint32_t buttons, speed;
        double progress;
    };
    bool moved_{};
    std::optional<Move> waiting_;
    unsigned pictures_{};
};

// A race, or a demonstration that drives by itself.
class Road {
public:
    static constexpr const char* name = "road";
    static constexpr std::int32_t failure = 1;
    static bool handles(std::uint32_t id) { return id == WRF_SCENE_ROAD || id == WRF_SCENE_ROLLING; }
    using Resources = RoadResources;

    Road(const wrf::Host& host, wrf_state_v2& state, std::uint32_t id, Resources& resources);
    ~Road() { host_.stop_track(); }
    Road(const Road&) = delete;
    Road& operator=(const Road&) = delete;

    wrf_result_v2 update(wrf_state_v2& state);
    void render();

private:
    // These return the next scene when the race is over.
    std::optional<wrf_result_v2> read_keys(wrf_state_v2& state);
    std::optional<wrf_result_v2> press(wrf_key key, wrf_state_v2& state);
    void step(wrf_state_v2& state);

    wrf::Host host_;
    RaceSimulation sim_;
    RoadRenderer renderer_;
    RoadKeyboard keyboard_;
    RoadRumble rumble_;
    DrivingSounds sounds_;
    PauseMenu menu_;
    DemoEnding demo_ending_;
    ResponseLog response_;
    bool ticked_ = true; // since the last picture
};

Road::Road(const wrf::Host& host, wrf_state_v2& state, std::uint32_t id, Resources& resources)
    : host_(host), sim_(race_on(host, course_of(state), id == WRF_SCENE_ROLLING)),
      renderer_(load_renderer(host, course_of(state), sim_.track, resources, world_of(host))), keyboard_(sim_.track.setup, host.held_keys())
{
    resources = renderer_.resources();
    const wrf::Setup& setup = sim_.track.setup;
    host_.set_effect_volume(setup.effect_level());
    sim_.race.lap_limit = static_cast<int>(state.lap_limit);
    line_up(sim_, state.grid);
    sim_.player_controls().set_buttons(keyboard_.buttons());
    render();
    host_.play_track(course_of(state).music_track, setup.music_level());
    sounds_.start(host_, sim_);
    state.grid_ready = 0;
    state.race_result = {};
    log_start(sim_, keyboard_, state);
}

wrf_result_v2 Road::update(wrf_state_v2& state)
{
    if (const auto next = read_keys(state)) return *next;
    sim_.player_controls().set_steering(host_.steering());
    host_.set_menu_open(!sim_.demo_mode && (menu_.is_open() || sim_.race.finished()));
    if (!menu_.is_open() && !sim_.race.finished()) step(state);
    if (demo_ending_.advance()) {
        wrf::trace("rolling_exit reason={} ticks={}", demo_ending_.reason(), sim_.race.ticks);
        state.fade_in_menu = 1;
        state.race_result = {};
        return wrf::go_to(WRF_SCENE_START);
    }
    sounds_.update(host_, sim_, menu_.is_open());
    ticked_ = true;
    return wrf::stay();
}

std::optional<wrf_result_v2> Road::read_keys(wrf_state_v2& state)
{
    auto& controls = sim_.player_controls();
    std::uint32_t taps = 0;
    while (const auto event = host_.poll_key()) {
        const bool pressed = keyboard_.apply(*event);
        if (sim_.demo_mode) {
            if (pressed) demo_ending_.begin("key");
            continue;
        }
        const bool was_driving = !menu_.is_open();
        if (pressed)
            if (const auto next = press(event->key, state)) return next;
        const auto buttons = keyboard_.buttons();
        if (pressed && was_driving) taps |= buttons & (kJump | kFire);
        if (controls.buttons() != buttons) {
            controls.set_buttons(buttons);
            log_driving(sim_);
        }
    }
    // A jump or shot that was pressed and released between two ticks still counts for one tick.
    if (!sim_.demo_mode) controls.set_buttons(keyboard_.buttons() | taps);
    return std::nullopt;
}

std::optional<wrf_result_v2> Road::press(wrf_key key, wrf_state_v2& state)
{
    if (sim_.race.finished()) {
        if (!confirms(key) && !goes_back(key)) return std::nullopt;
        state.race_result = race_result(sim_, state.course);
        wrf::trace("road_hisort transition=1");
        return wrf::go_to(WRF_SCENE_HISORT);
    }
    if (!menu_.is_open()) {
        const bool pauses = key == WRF_KEY_ESCAPE || key == WRF_PAD_START; // Back only leaves the menu
        if (pauses && sim_.race.countdown == 0 && sim_.race.ticks >= ticks_per_second) {
            menu_.open();
            host_.rumble(0);
            wrf::trace("road_pause active=1");
        }
        return std::nullopt;
    }
    // The button that confirms must not also jump when the race goes on.
    if (key == WRF_PAD_A) keyboard_.apply({key, false});
    const auto choice = menu_.press(key);
    if (choice == PauseChoice::resume) {
        wrf::trace("road_pause active=0");
    } else if (choice == PauseChoice::lose) {
        sim_.race.forfeit();
        wrf::trace("road_lose tick={}", sim_.race.ticks);
        state.race_result = race_result(sim_, state.course);
    } else if (choice == PauseChoice::quit) {
        state.race_result.result_ready = 0;
        state.fade_in_menu = 1;
        wrf::trace("road_quit transition=1");
        return wrf::go_to(WRF_SCENE_START);
    }
    return std::nullopt;
}

void Road::step(wrf_state_v2& state)
{
    const Car& car = sim_.field[sim_.player];
    const auto speed_before = car.speed;
    const auto progress_before = car.progress;
    sim_.step();
    response_.after_step(sim_, speed_before, progress_before);
    const int ticks = sim_.race.ticks;
    if (sim_.demo_mode) {
        if (ticks >= demo_length) demo_ending_.begin("timeout");
    } else if (sim_.race.finished()) {
        state.race_result = race_result(sim_, state.course);
    }
    if (const unsigned strength = rumble_.strength(sim_)) {
        wrf::trace("road_rumble tick={} strength={}", ticks, strength);
        host_.rumble(strength);
    }
    report_events(host_, sim_);
    sim_.events.clear();
    if (!sim_.race.countdown && ticks && ticks % ticks_per_second == 0) log_driving(sim_);
}

void Road::render()
{
    if (!ticked_) return;
    if (renderer_.draw_if_changed(sim_, menu_.choice(), demo_ending_.light()) || demo_ending_.fades()) {
        host_.present(renderer_.frame, demo_ending_.fades() ? demo_ending_.faded(renderer_.palette()) : renderer_.palette());
        response_.after_picture();
    }
    ticked_ = false;
}
}  // namespace
}  // namespace road

extern "C" const wrf_scene_v3* wrf_get_scene() { return wrf::SceneModule<road::Road>::descriptor(); }
