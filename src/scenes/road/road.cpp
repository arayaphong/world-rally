#include "road.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_input.h"
#include "road_sim_physics.h"
#include "scene_ids.h"
#include <cstdio>
#include <cstdlib>
#include <memory>
#include <optional>
#include <stdexcept>
#include <string>

namespace road {
namespace {
bool trace() { return std::getenv("WRF_TRACE") != nullptr; }

void report(const RaceSimulation& sim)
{
    const auto& car = sim.field[sim.player];
    const auto input = car.controls.buttons();
    std::fprintf(stderr, "road_state tick=%d speed=%u distance=%lld lateral=%d lap=%d throttle=%d steer=%d\n",
                 sim.race.ticks, car.speed / 0xdbd, (long long)car.progress, int(car.lateral),
                 car.timing.lap, int(bool(input & kAccelerate)), steer_direction(input));
}

struct RoadSession {
    RaceSimulation sim;
    CourseAssets assets;
    RoadRenderer renderer;
    RoadOverlay overlay;
    RoadKeyboard keyboard;
    RoadRumble rumble;
    uint32_t active_skid_sfx{0};
    unsigned presented_frames{};
    bool frame_pending{true};
    bool responded{false};
    // The first response can precede presentation by several simulation ticks.
    struct Response { int tick; uint32_t input, speed; double progress; };
    std::optional<Response> pending_response;
    int demo_exit_ticks{0};
    std::string demo_exit_reason;
};

int32_t rumble(const wrf_host_v2* host, unsigned percent)
{
    if (host->struct_size < sizeof(wrf_host_with_rumble)) return 0;
    const auto* pad = reinterpret_cast<const wrf_host_with_rumble*>(host);
    return pad->rumble(host->context, percent);
}

uint32_t object_sound_id(const TrackData& track, unsigned obj_id)
{
    if (obj_id >= 0x2000u) return 0;
    if (obj_id >= 0x1000u) return WRF_ROAD_HIT_WALL;
    if (obj_id >= track.object_descriptors.size()) return 0;
    const uint8_t sound = track.object_descriptors[obj_id].sound;
    if ((sound >= 1 && sound <= 7) || (sound >= 9 && sound <= 12)) {
        return 0x2bu + sound;
    }
    return 0;
}

int32_t handle_events(const wrf_host_v2* host, const CourseAssets& assets, RaceSimulation& sim)
{
    const auto play = [&](uint32_t id) -> int32_t {
        if (!assets.effects_enabled || !id) return 0;
        return host->play_effect(host->context, id);
    };
    auto pending = std::move(sim.events);
    sim.events.clear();
    for (const auto& ev : pending) {
        switch (ev.kind) {
        case RaceEventKind::countdown_light:
            if (ev.flag && trace()) std::fprintf(stderr, "road_first_red\n");
            if (int32_t s = play(ev.id ? 30 : 31)) return s;
            if (!ev.id && trace()) std::fprintf(stderr, "road_green\n");
            break;
        case RaceEventKind::car_impact: {
            const bool player_hit = (ev.attacker == sim.player || ev.victim == sim.player);
            if (!player_hit && !sim.is_within_camera_hearing(ev.distance))
                break;
            if (int32_t s = play(WRF_ROAD_CAR_IMPACT)) return s;
            if (trace()) {
                if (player_hit) {
                    std::fprintf(stderr, "road_car_impact tick=%d x=%d y=%d visible=%d\n",
                                 ev.tick, ev.x, ev.y, int(ev.flag));
                } else {
                    std::fprintf(stderr, "road_rival_car_impact tick=%d cars=%d,%d distance=%.2f lateral=%.2f\n",
                                 ev.tick, int(ev.attacker), int(ev.victim), ev.distance, ev.lateral);
                }
            }
            break;
        }
        case RaceEventKind::track_contact:
            if (int32_t s = play(object_sound_id(sim.track, ev.id))) return s;
            if (trace())
                std::fprintf(stderr, "road_contact tick=%d object=%#x distance=%.2f lateral=%.2f speed=%u->%u\n",
                             ev.tick, ev.id, ev.distance, ev.lateral,
                             ev.speed_before / 0xdbd, ev.speed_after / 0xdbd);
            break;
        case RaceEventKind::collision_stop:
            if (trace())
                std::fprintf(stderr, "road_collision_stop tick=%d speed=%u->%u\n",
                             ev.tick, ev.speed_before / 0xdbd, ev.speed_after / 0xdbd);
            break;
        case RaceEventKind::rival_track_contact:
            if (!sim.is_within_camera_hearing(ev.distance))
                break;
            if (int32_t s = play(object_sound_id(sim.track, ev.id))) return s;
            if (trace())
                std::fprintf(stderr, "road_rival_contact tick=%d car=%d object=%#x bump=%d distance=%.2f lateral=%.2f\n",
                             ev.tick, int(ev.victim), ev.id, int(ev.flag), ev.distance, ev.lateral);
            break;
        case RaceEventKind::bump:
            if (int32_t s = play(object_sound_id(sim.track, ev.id))) return s;
            if (trace()) std::fprintf(stderr, "road_bump tick=%d distance=%.2f\n", ev.tick, ev.distance);
            break;
        case RaceEventKind::tyre_spray:
            if (trace())
                std::fprintf(stderr, "road_spray tick=%d kind=%s distance=%.2f lateral=%.2f\n",
                             ev.tick, ev.spray == TyreSpray::water ? "water" : "dust",
                             ev.distance, ev.lateral);
            break;
        case RaceEventKind::lap_advance:
            if (ev.flag) {
                if (int32_t s = play(sim.race.player_rank <= 3 ? WRF_ROAD_FINISH_CHEER : WRF_ROAD_FINISH_BOO)) return s;
            } else if (ev.id >= 2) {
                if (int32_t s = play(WRF_ROAD_LAP_BEEP)) return s;
            }
            break;
        case RaceEventKind::rocket_start:
            if (trace())
                std::fprintf(stderr, "road_rocket_start tick=%d kind=%s preview=%#x\n",
                             ev.tick, ev.flag ? "boost" : "stall", ev.id);
            break;
        case RaceEventKind::weapon_pickup:
            if (int32_t s = play(WRF_ROAD_COLLECT_WEAPON)) return s;
            if (trace())
                std::fprintf(stderr, "road_weapon_pickup tick=%d selector=%d box=%u distance=%.2f lateral=%.2f\n",
                             ev.tick, ev.value, ev.id, ev.distance, ev.lateral);
            break;
        case RaceEventKind::weapon_use: {
            const bool player_use = (ev.attacker == sim.player);
            if (!player_use && !sim.is_within_camera_hearing(ev.distance))
                break;
            if (int32_t s = play(WRF_ROAD_USE_WEAPON)) return s;
            if (trace()) {
                if (player_use) {
                    std::fprintf(stderr, "road_weapon_use tick=%d selector=%d distance=%.2f lateral=%.2f\n",
                                 ev.tick, ev.value, ev.distance, ev.lateral);
                } else {
                    std::fprintf(stderr, "road_rival_weapon_use tick=%d car=%d selector=%d distance=%.2f lateral=%.2f\n",
                                 ev.tick, int(ev.attacker), ev.value, ev.distance, ev.lateral);
                }
            }
            break;
        }
        case RaceEventKind::ai_weapon_warn:
            if (int32_t s = play(WRF_ROAD_AI_WEAPON)) return s;
            if (trace())
                std::fprintf(stderr, "road_ai_weapon_warn tick=%d target=%u cmd=%d\n",
                             ev.tick, ev.id, ev.value);
            break;
        case RaceEventKind::jump_takeoff:
            if (ev.flag) {
                if (int32_t s = play(WRF_ROAD_JUMP_UP)) return s;
            }
            if (trace())
                std::fprintf(stderr, "road_jump_takeoff tick=%d distance=%.2f lateral=%.2f\n",
                             ev.tick, ev.distance, ev.lateral);
            break;
        case RaceEventKind::jump_land:
            if (sim.race.countdown <= 0) {
                if (int32_t s = play(WRF_ROAD_LANDING)) return s;
            }
            if (trace())
                std::fprintf(stderr, "road_jump_land tick=%d distance=%.2f lateral=%.2f\n",
                             ev.tick, ev.distance, ev.lateral);
            break;
        case RaceEventKind::recovery_start:
            if (ev.flag) {
                if (int32_t s = play(WRF_ROAD_LONG_FALL)) return s;
            }
            if (trace())
                std::fprintf(stderr, "road_recovery tick=%d distance=%.2f lateral=%.2f\n",
                             ev.tick, ev.distance, ev.lateral);
            break;
        case RaceEventKind::moving_contact: {
            const bool player_victim = (ev.victim == sim.player);
            if (!player_victim && !sim.is_within_camera_hearing(ev.distance))
                break;
            if (int32_t s = play(object_sound_id(sim.track, ev.id))) return s;
            if (trace()) {
                if (player_victim) {
                    std::fprintf(stderr, "road_moving_contact tick=%d id=%u shatter=%d distance=%.2f lateral=%.2f owner=%d\n",
                                 ev.tick, ev.id, int(ev.flag), ev.distance, ev.lateral, int(ev.attacker));
                } else {
                    std::fprintf(stderr, "road_rival_moving_contact tick=%d car=%d id=%u shatter=%d distance=%.2f lateral=%.2f owner=%d\n",
                                 ev.tick, int(ev.victim), ev.id, int(ev.flag), ev.distance, ev.lateral, int(ev.attacker));
                }
            }
            break;
        }
        case RaceEventKind::bomb_explode:
            if (!sim.is_within_camera_hearing(ev.distance))
                break;
            if (int32_t s = play(object_sound_id(sim.track, ev.id))) return s;
            if (trace())
                std::fprintf(stderr, "road_bomb_explode tick=%d id=%u distance=%.2f lateral=%.2f owner=%d\n",
                             ev.tick, ev.id, ev.distance, ev.lateral, int(ev.attacker));
            break;
        }
    }
    return 0;
}

int32_t render(void* instance, const wrf_host_v2* host)
{
    try {
        if (!instance) return 1;
        auto& session = *static_cast<RoadSession*>(instance);
        if (!session.frame_pending) return 0;
        const auto& sim = session.sim;
        const auto& assets = session.assets;
        const auto& overlay = session.overlay;
        const bool demo_fading = sim.demo_mode && session.demo_exit_ticks >= 20;
        if (session.renderer.draw_if_changed(sim, assets, overlay) || demo_fading) {
            std::array<uint8_t, 768> faded_pal{};
            const uint8_t* pal = assets.palette.data();
            if (demo_fading) {
                const unsigned scale = session.demo_exit_ticks >= 100 ? 0u : unsigned(100 - session.demo_exit_ticks);
                for (size_t i = 0; i < faded_pal.size(); ++i)
                    faded_pal[i] = uint8_t(assets.palette[i] * scale / 80u);
                pal = faded_pal.data();
            }
            if (int32_t s = host->present_frame(host->context, session.renderer.frame.data(), pal))
                return s;
            ++session.presented_frames;
            if (session.pending_response) {
                const auto& r = *session.pending_response;
                std::fprintf(stderr, "road_first_response tick=%d frame=%u input=%#x throttle=%d speed_fp=%u speed=%u distance=%.4f\n",
                             r.tick, session.presented_frames, r.input, int(bool(r.input & kAccelerate)),
                             r.speed, r.speed / 0xdbd, r.progress);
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
            session->overlay.demonstration = true;
        }
        session->sim.track.load(*host, *config);
        auto* cache = resources ? static_cast<RoadResources*>(*resources) : nullptr;
        session->assets.load(*host, *config, session->sim.track, cache);
        if (int32_t status = setup_apply_effect_volume(host, session->sim.track.setup.data())) return status;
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
        session->keyboard.restore(*host, session->assets.bindings, session->sim.track.setup.data());
        auto& controls = session->sim.player_controls();
        controls.set_buttons(session->keyboard.buttons(session->assets.bindings));
        session->sim.race.player_rank = session->sim.player + 1;
        session->sim.credits = int(state->credits);
        session->sim.race.lap_limit = int(state->lap_limit);
        session->sim.init_car_heights();
        session->sim.init_moving_objects();
        session->sim.init_weapons();
        session->sim.init_opponents();
        session->sim.camera.advance(session->sim.track, session->sim.field[session->sim.player]);
        int32_t result = render(session.get(), host);
        if (result) return result;
        if ((result = host->set_track(host->context, session->assets.music_track, session->assets.music_volume)))
            return result;
        if (session->assets.effects_enabled) {
            if ((result = host->set_engine(host->context, 0, bool(controls.buttons() & kAccelerate)))) return result;
            if ((result = host->play_effect(host->context, 1))) return result;
        }
        state->grid_ready = 0;
        state->race_result = {};
        if (trace()) {
            if (session->sim.demo_mode) {
                std::fprintf(stderr, "rolling_enter course=%s id=%u\n",
                             session->sim.track.name.c_str(), state->course);
            }
            std::fprintf(stderr, "road_bindings cfg=%02x,%02x,%02x,%02x,%02x,%02x keys=%u,%u,%u,%u,%u,%u\n",
                         session->assets.binding_bytes[0], session->assets.binding_bytes[1],
                         session->assets.binding_bytes[2], session->assets.binding_bytes[3],
                         session->assets.binding_bytes[4], session->assets.binding_bytes[5],
                         unsigned(session->assets.bindings[0]), unsigned(session->assets.bindings[1]),
                         unsigned(session->assets.bindings[2]), unsigned(session->assets.bindings[3]),
                         unsigned(session->assets.bindings[4]), unsigned(session->assets.bindings[5]));
            std::fprintf(stderr, "road_ready course=%s lap_limit=%d driver=%d name=%.3s\n",
                         session->sim.track.name.c_str(), session->sim.race.lap_limit,
                         session->sim.field[session->sim.player].id, state->driver_name);
            report(session->sim);
        }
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
    if (trace()) {
        const Car& player_car = sim.field[sim.player];
        const uint32_t player_total = player_car.timing.total_ticks();
        std::fprintf(stderr, "road_result finish_status=%u player_rank=%d total_ticks=%u best_lap=%u finished_cars=%d race_clock=%u\n",
                     unsigned(out.finish_status), player_car.timing.finish_rank, player_total, player_car.timing.best_lap,
                     RaceProgress::finished_count(sim.field), sim.race.elapsed);
    }
}

void quit(wrf_state_v2* state, wrf_result_v2* result)
{
    state->fade_in_menu = 1;
    result->action = WRF_RELOAD;
    result->next_scene = WRF_SCENE_START;
    if (trace()) std::fprintf(stderr, "road_quit transition=1\n");
}

int32_t advance(void* instance, const wrf_host_v2* host, wrf_state_v2* state, wrf_result_v2* result)
{
    try {
        if (!instance) return 1;
        RoadSession& session = *static_cast<RoadSession*>(instance);
        RaceSimulation& sim = session.sim;
        auto& controls = sim.player_controls();
        const CourseAssets& assets = session.assets;
        RoadOverlay& overlay = session.overlay;
        result->action = WRF_CONTINUE;
        const auto engine_speed = [&] {
            const Car& driver = sim.field[sim.player];
            if (sim.race.countdown > 0 && driver.start.preview > 0)
                return std::min(240u, (driver.start.preview * 5u) / 0xdbd);
            return driver.speed / 0xdbd;
        };
        const auto engine_throttle = [&] {
            return !overlay.paused && !sim.race.finished() && (controls.buttons() & kAccelerate);
        };
        const auto old_speed = engine_speed();
        const bool old_throttle = engine_throttle();
        uint32_t taps = 0;
        for (;;) {
            wrf_key_event event;
            if (int32_t status = host->poll_key(host->context, &event)) return status;
            if (event.key == WRF_KEY_NONE) break;
            if (event.key >= WRF_KEY_COUNT && !wrf_is_pad_key(event.key)) continue;
            const bool edge = session.keyboard.apply(event), was_paused = overlay.paused;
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
                if (trace()) std::fprintf(stderr, "road_hisort transition=1\n");
                return 0;
            }
            if (edge && overlay.paused && (pad_back || event.key == WRF_KEY_ESCAPE)) {
                overlay.paused = false;
                if (trace()) std::fprintf(stderr, "road_pause active=0\n");
            } else if (edge && !overlay.paused && (event.key == WRF_KEY_ESCAPE || event.key == WRF_PAD_START) &&
                       sim.race.countdown == 0 && sim.race.ticks >= 70) {
                overlay.paused = true;
                overlay.pause_selection = 0;
                if (int32_t s = rumble(host, 0)) return s;
                if (trace()) std::fprintf(stderr, "road_pause active=1\n");
            } else if (overlay.paused && edge && (event.key == WRF_KEY_UP || event.key == WRF_KEY_DOWN ||
                                                  event.key == WRF_PAD_UP || event.key == WRF_PAD_DOWN)) {
                const bool up = event.key == WRF_KEY_UP || event.key == WRF_PAD_UP;
                overlay.pause_selection = (overlay.pause_selection + (up ? 2 : 1)) % 3;
            } else if (edge && overlay.paused && confirm) {
                // Confirming with A must not trigger its racing action on resume.
                if (event.key == WRF_PAD_A)
                    session.keyboard.apply({event.key, false});
                if (overlay.pause_selection == 0) {
                    overlay.paused = false;
                    if (trace()) std::fprintf(stderr, "road_pause active=0\n");
                } else if (overlay.pause_selection == 1) {
                    overlay.paused = false;
                    sim.race.forfeit();
                    if (trace()) std::fprintf(stderr, "road_lose tick=%d\n", sim.race.ticks);
                    write_race_result(sim, *state, state->race_result);
                } else {
                    state->race_result.result_ready = 0;
                    quit(state, result);
                    return 0;
                }
            }
            const uint32_t input = session.keyboard.buttons(assets.bindings);
            if (edge && !was_paused) taps |= input & (kJump | kFire);
            if (controls.buttons() != input) {
                controls.set_buttons(input);
                if (trace()) report(sim);
            }
        }
        // Give a jump or fire key pressed and released between two ticks one full tick.
        if (!sim.demo_mode) controls.set_buttons(session.keyboard.buttons(assets.bindings) | taps);
        if (host->struct_size >= sizeof(wrf_host_with_steering)) {
            int32_t position = 0;
            const auto* wheel = reinterpret_cast<const wrf_host_with_steering*>(host);
            if (int32_t status = wheel->read_steering(host->context, &position)) return status;
            controls.set_steering(position);
        }
        if (host->struct_size >= sizeof(wrf_host_with_menu)) {
            const bool open = !sim.demo_mode && (overlay.paused || sim.race.finished());
            const auto* menu = reinterpret_cast<const wrf_host_with_menu*>(host);
            if (int32_t status = menu->set_menu_open(host->context, open)) return status;
        }
        if (!overlay.paused && !sim.race.finished()) {
            const Car& player_car = sim.field[sim.player];
            const uint32_t speed_before = player_car.speed;
            const double progress_before = player_car.progress;
            sim.step();
            if (!session.responded && sim.race.countdown <= 0 &&
                (player_car.speed != speed_before || player_car.progress != progress_before)) {
                session.responded = true;
                if (trace())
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
                if (trace()) std::fprintf(stderr, "road_rumble tick=%d strength=%u\n", sim.race.ticks, strength);
                if (int32_t s = rumble(host, strength)) return s;
            }
            if (int32_t s = handle_events(host, assets, sim)) return s;
            if (trace() && !sim.race.countdown && sim.race.ticks && sim.race.ticks % 70 == 0) report(sim);
        }
        if (sim.demo_mode && session.demo_exit_ticks > 0) {
            if (session.demo_exit_ticks >= 100) {
                if (trace()) {
                    std::fprintf(stderr, "rolling_exit reason=%s ticks=%d\n",
                                 session.demo_exit_reason.c_str(), sim.race.ticks);
                }
                state->fade_in_menu = 1;
                state->race_result = {};
                result->action = WRF_RELOAD;
                result->next_scene = WRF_SCENE_START;
                return 0;
            }
            ++session.demo_exit_ticks;
        }
        const Car& driver = sim.field[sim.player];
        uint32_t want_skid = 0;
        if (!overlay.paused && !sim.race.finished() && !sim.demo_mode && sim.race.countdown <= 0 &&
            !driver.airborne() && !driver.recovering() && driver.speed > 0) {
            if (controls.buttons() & kBrake) want_skid = WRF_ROAD_SKID_BRAKE;
            else if (driver.turn_force != 0) want_skid = WRF_ROAD_SKID_TURN;
        }
        if (want_skid != session.active_skid_sfx) {
            session.active_skid_sfx = want_skid;
            if (assets.effects_enabled) {
                const uint32_t id = want_skid ? want_skid : uint32_t(WRF_ROAD_SKID_STOP);
                if (int32_t s = host->play_effect(host->context, id)) return s;
            }
        }
        session.frame_pending = true;
        if (assets.effects_enabled && (old_speed != engine_speed() || old_throttle != engine_throttle())) {
            if (int32_t s = host->set_engine(host->context, engine_speed(), engine_throttle())) return s;
        }
        return 0;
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
