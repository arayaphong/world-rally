#include "road.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_feedback.h"
#include "road_input.h"
#include "road_sim_physics.h"
#include "scene_ids.h"
#include "trace.h"
#include "track_files.h"
#include <cstdio>
#include <memory>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>

namespace road {
namespace {
void report(const RaceSimulation& sim)
{
    const auto& car = sim.field[sim.player];
    const auto input = car.controls.buttons();
    wrf::trace("road_state tick={} speed={} distance={} lateral={} lap={} throttle={:d} steer={}", sim.race.ticks,
               kmh(car.speed), static_cast<long long>(car.progress), static_cast<int>(car.lateral), car.timing.lap,
               bool(input & kAccelerate), steer_direction(input));
}

struct RoadSession {
    RaceSimulation sim;
    CourseAssets assets;
    RoadRenderer renderer;
    std::optional<PauseChoice> pause; // while the race is paused
    unsigned music_track{};
    std::optional<RoadKeyboard> keyboard; // set when the race starts
    RoadRumble rumble;
    DrivingSounds sounds;
    unsigned presented_frames{};
    bool frame_pending{true};
    bool responded{false};
    // The first response can precede presentation by several simulation ticks.
    struct Response { int tick; uint32_t input, speed; double progress; };
    std::optional<Response> pending_response;
    int demo_exit_ticks{0};
    std::string demo_exit_reason;
};

int32_t render(void* instance, const wrf_host_v2* host)
{
    try {
        if (!instance) return 1;
        auto& session = *static_cast<RoadSession*>(instance);
        if (!session.frame_pending) return 0;
        const auto& sim = session.sim;
        const auto& assets = session.assets;
        const bool demo_fading = sim.demo_mode && session.demo_exit_ticks >= 20;
        if (session.renderer.draw_if_changed(sim, assets, session.pause) || demo_fading) {
            wrf::Palette palette = assets.palette;
            if (demo_fading) {
                const int scale = std::max(0, 100 - session.demo_exit_ticks);
                const auto fade = [scale](uint8_t channel) { return uint8_t(channel * scale / 80); };
                for (auto& color : palette) color = {fade(color.r), fade(color.g), fade(color.b)};
            }
            if (int32_t s = host->present_frame(host->context, session.renderer.frame.pixels().data(), &palette[0].r))
                return s;
            ++session.presented_frames;
            if (session.pending_response) {
                const auto& r = *session.pending_response;
                wrf::trace("road_first_response tick={} frame={} input={} throttle={:d} speed_fp={} speed={} distance={:.4f}",
                           r.tick, session.presented_frames, wrf::hex(r.input), bool(r.input & kAccelerate), r.speed,
                           kmh(r.speed), r.progress);
                session.pending_response.reset();
            }
        }
        session.frame_pending = false;
        return 0;
    } catch (const std::exception& e) {
        std::fprintf(stderr, "road render: %s\n", e.what());
        return 1;
    }
}

int32_t enter_cached(const wrf_host_v2* host, wrf_state_v2* state, uint32_t id, void** instance,
                     void** resources)
{
    try {
        if (!instance || (id != WRF_SCENE_ROAD && id != WRF_SCENE_ROLLING) ||
            host->abi_version != WRF_SCENE_ABI_V3 ||
            host->struct_size < sizeof(*host) || !host->set_track || !host->set_engine || !host->play_effect)
            throw std::runtime_error("road requires host scene and audio services");
        *instance = nullptr;
        const CourseConfig* config = find_course_config(state->course);
        if (!state->grid_ready || !config)
            throw std::runtime_error("expected a valid race course handoff");
        auto session = std::make_unique<RoadSession>();
        if (id == WRF_SCENE_ROLLING) {
            session->sim.demo_mode = true;
        }
        const wrf::Host services(*host);
        session->sim.track = load_track(services, *config);
        const wrf::Setup& setup = session->sim.track.setup;
        auto* cache = resources ? static_cast<RoadResources*>(*resources) : nullptr;
        session->assets = load_assets(services, *config, session->sim.track, cache ? *cache : RoadResources{});
        if (cache) *cache = session->assets.shared;
        services.set_effect_volume(setup.effect_level());
        int seen = 0, players = 0;
        for (int i = 0; i < cars; ++i) {
            const auto& entry = state->grid[i];
            uint32_t type = entry.driver;
            if (type >= cars || (seen & (1 << type))) throw std::runtime_error("invalid race grid");
            seen |= 1 << type;
            if (entry.is_player) { session->sim.player = i; ++players; }
            Car& car = session->sim.field[i];
            car.id = int(type);
            if (!session->sim.demo_mode && entry.is_player)
                car.controls.assign(ControllerKind::human);
            car.steering_limit = car_tuning(int(type)).turn / 65536.;
            car.alternate_color = entry.alternate_color;
            car.progress = session->sim.track.length() - 1000 + (7 - i) * 64;
            car.lateral = i % 2 ? -128 : 128;
        }
        if (players != 1) throw std::runtime_error("race grid needs one selected driver");
        session->music_track = config->music_track;
        const RoadKeyboard& keyboard = session->keyboard.emplace(setup, services.held_keys());
        session->sim.player_controls().set_buttons(keyboard.buttons());
        session->sim.race.player_rank = session->sim.player + 1;
        session->sim.race.lap_limit = int(state->lap_limit);
        session->sim.init_car_heights();
        session->sim.init_moving_objects();
        session->sim.init_weapons();
        session->sim.init_opponents();
        session->sim.camera.advance(session->sim.track, session->sim.field[session->sim.player]);
        int32_t result = render(session.get(), host);
        if (result) return result;
        if ((result = host->set_track(host->context, session->music_track, setup.music_level())))
            return result;
        session->sounds.start(services, session->sim);
        state->grid_ready = 0;
        state->race_result = {};
        const auto& course_name = session->sim.track.name;
        if (session->sim.demo_mode) wrf::trace("rolling_enter course={} id={}", course_name, state->course);
        const auto& codes = setup.bindings;
        const auto& keys = keyboard.bindings();
        wrf::trace("road_bindings cfg={:02x},{:02x},{:02x},{:02x},{:02x},{:02x} keys={},{},{},{},{},{}", codes[0], codes[1],
                   codes[2], codes[3], codes[4], codes[5], keys[0], keys[1], keys[2], keys[3], keys[4], keys[5]);
        const std::string_view name(state->driver_name, sizeof(state->driver_name));
        wrf::trace("road_ready course={} lap_limit={} driver={} name={}", course_name, session->sim.race.lap_limit,
                   session->sim.field[session->sim.player].id, name.substr(0, name.find('\0')));
        report(session->sim);
        if (resources && !cache)
            *resources = new RoadResources(session->assets.shared);
        *instance = session.release();
        return 0;
    } catch (const std::exception& e) {
        std::fprintf(stderr, "road: %s\n", e.what());
        return 1;
    }
}

int32_t enter(const wrf_host_v2* host, wrf_state_v2* state, uint32_t id, void** instance)
{
    return enter_cached(host, state, id, instance, nullptr);
}

void release_resources(void* resources)
{
    delete static_cast<RoadResources*>(resources);
}

void write_race_result(const RaceSimulation& sim, const wrf_state_v2& state_in, wrf_race_result_v2& out)
{
    out = {};
    out.course = state_in.course;
    out.result_ready = 1;
    out.finish_status = static_cast<uint8_t>(sim.race.finish);
    for (int i = 0; i < cars; ++i) {
        const Car& car = sim.field[i];
        auto& entry = out.entries[i];
        entry.driver = uint32_t(car.id);
        entry.finish_rank = car.timing.finish_rank;
        entry.total_ticks = car.timing.total_ticks();
        entry.best_lap_ticks = car.timing.best_lap;
        entry.is_player = uint8_t(i == sim.player ? 1 : 0);
        entry.alternate_color = uint8_t(car.alternate_color ? 1 : 0);
    }
    const CarTiming& player = sim.field[sim.player].timing;
    wrf::trace("road_result finish_status={} player_rank={} total_ticks={} best_lap={} finished_cars={} race_clock={}",
               out.finish_status, player.finish_rank, player.total_ticks(), player.best_lap,
               RaceProgress::finished_count(sim.field), sim.race.elapsed);
}

void quit(wrf_state_v2* state, wrf_result_v2* result)
{
    state->fade_in_menu = 1;
    result->action = WRF_RELOAD;
    result->next_scene = WRF_SCENE_START;
    wrf::trace("road_quit transition=1");
}

int32_t advance(void* instance, const wrf_host_v2* host, wrf_state_v2* state, wrf_result_v2* result)
{
    try {
        if (!instance) return 1;
        RoadSession& session = *static_cast<RoadSession*>(instance);
        RaceSimulation& sim = session.sim;
        const wrf::Host services(*host);
        RoadKeyboard& keyboard = *session.keyboard;
        auto& controls = sim.player_controls();
        auto& pause = session.pause;
        result->action = WRF_CONTINUE;
        uint32_t taps = 0;
        while (const auto next = services.poll_key()) {
            const wrf_key_event event = *next;
            const bool edge = keyboard.apply(event), was_paused = pause.has_value();
            if (sim.demo_mode) {
                if (edge && session.demo_exit_ticks == 0) {
                    session.demo_exit_ticks = 1;
                    session.demo_exit_reason = "key";
                }
                continue;
            }
            const bool pad_back = event.key == WRF_PAD_START || event.key == WRF_PAD_BACK;
            const bool confirm = event.key == WRF_KEY_ENTER || event.key == WRF_PAD_A;
            if (edge && sim.race.finished() && (confirm || pad_back || event.key == WRF_KEY_ESCAPE)) {
                if (state)
                    write_race_result(sim, *state, state->race_result);
                result->action = WRF_RELOAD;
                result->next_scene = WRF_SCENE_HISORT;
                wrf::trace("road_hisort transition=1");
                return 0;
            }
            if (edge && pause && (pad_back || event.key == WRF_KEY_ESCAPE)) {
                pause.reset();
                wrf::trace("road_pause active=0");
            } else if (edge && !pause && (event.key == WRF_KEY_ESCAPE || event.key == WRF_PAD_START) &&
                       sim.race.countdown == 0 && sim.race.ticks >= 70) {
                pause = PauseChoice::resume;
                services.rumble(0);
                wrf::trace("road_pause active=1");
            } else if (pause && edge && (event.key == WRF_KEY_UP || event.key == WRF_KEY_DOWN ||
                                         event.key == WRF_PAD_UP || event.key == WRF_PAD_DOWN)) {
                const bool up = event.key == WRF_KEY_UP || event.key == WRF_PAD_UP;
                pause = PauseChoice((int(*pause) + (up ? 2 : 1)) % 3);
            } else if (edge && pause && confirm) {
                // Confirming with A must not trigger its racing action on resume.
                if (event.key == WRF_PAD_A)
                    keyboard.apply({event.key, false});
                if (pause == PauseChoice::resume) {
                    pause.reset();
                    wrf::trace("road_pause active=0");
                } else if (pause == PauseChoice::lose) {
                    pause.reset();
                    sim.race.forfeit();
                    wrf::trace("road_lose tick={}", sim.race.ticks);
                    write_race_result(sim, *state, state->race_result);
                } else {
                    state->race_result.result_ready = 0;
                    quit(state, result);
                    return 0;
                }
            }
            const uint32_t input = keyboard.buttons();
            if (edge && !was_paused) taps |= input & (kJump | kFire);
            if (controls.buttons() != input) {
                controls.set_buttons(input);
                report(sim);
            }
        }
        // Give a jump or fire key pressed and released between two ticks one full tick.
        if (!sim.demo_mode) controls.set_buttons(keyboard.buttons() | taps);
        controls.set_steering(services.steering());
        services.set_menu_open(!sim.demo_mode && (pause || sim.race.finished()));
        if (!pause && !sim.race.finished()) {
            const Car& player_car = sim.field[sim.player];
            const uint32_t speed_before = player_car.speed;
            const double progress_before = player_car.progress;
            sim.step();
            if (!session.responded && sim.race.countdown <= 0 &&
                (player_car.speed != speed_before || player_car.progress != progress_before)) {
                session.responded = true;
                if (wrf::tracing())
                    session.pending_response = RoadSession::Response{
                        sim.race.ticks, controls.buttons(), player_car.speed, player_car.progress};
            }
            if (sim.race.finished() && !sim.demo_mode)
                write_race_result(sim, *state, state->race_result);
            if (sim.demo_mode && session.demo_exit_ticks == 0 && sim.race.ticks >= 3500) {
                session.demo_exit_ticks = 1;
                session.demo_exit_reason = "timeout";
            }
            if (const unsigned strength = session.rumble.strength(sim)) {
                wrf::trace("road_rumble tick={} strength={}", sim.race.ticks, strength);
                services.rumble(strength);
            }
            report_events(services, sim);
            sim.events.clear();
            if (!sim.race.countdown && sim.race.ticks && sim.race.ticks % 70 == 0) report(sim);
        }
        if (sim.demo_mode && session.demo_exit_ticks > 0) {
            if (session.demo_exit_ticks >= 100) {
                wrf::trace("rolling_exit reason={} ticks={}", session.demo_exit_reason, sim.race.ticks);
                state->fade_in_menu = 1;
                state->race_result = {};
                result->action = WRF_RELOAD;
                result->next_scene = WRF_SCENE_START;
                return 0;
            }
            ++session.demo_exit_ticks;
        }
        session.sounds.update(services, sim, pause.has_value());
        session.frame_pending = true;
        return 0;
    } catch (const wrf::HostError& e) {
        return e.status();
    } catch (const std::exception& e) {
        std::fprintf(stderr, "road: %s\n", e.what());
        return 1;
    }
}

int32_t update(void* instance, const wrf_host_v2* host, wrf_state_v2* state, wrf_result_v2* result)
{
    if (int32_t status = advance(instance, host, state, result)) return status;
    return render(instance, host);
}

void leave(void* instance, const wrf_host_v2* host, wrf_state_v2*)
{
    host->set_track(host->context, 0, 0);
    delete static_cast<RoadSession*>(instance);
}
}  // namespace
}  // namespace road

extern "C" const wrf_scene_v3* wrf_get_scene()
{
    static const wrf_scene_with_render scene{
        {{WRF_SCENE_ABI_V3, sizeof(wrf_scene_with_render), road::enter, road::update, road::leave},
         road::enter_cached, road::release_resources},
        road::advance, road::render
    };
    return &scene.base.base;
}
