// Drive a race without a window and write everything that decides it, tick by tick:
//   race_trace GAME_ROOT COURSE TICKS OUTPUT
// OUTPUT.names lists the values of a tick, OUTPUT.bin holds them as 64-bit words, and OUTPUT.frame
// is the last picture as 320x200 palette indices followed by the palette.
//   race_trace GAME_ROOT COURSE LAPS OUTPUT good
// Drive well instead, and append the wheel to OUTPUT for tests/native/scene_trace.cpp to repeat. The drives in
// tests/native/fixtures/good_races.inc are 7 with 2 laps, which wins, and 13 with 2 laps, which comes second
// after rivals have aimed weapons at the player.
#include "road.h"
#include "road_controller.h"
#include "road_course_config.h"
#include "road_input.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "../native/silent_host.h"
#include "track_files.h"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <stdexcept>
#include <string>
#include <type_traits>
#include <utility>
#include <vector>

namespace {

std::int32_t read_file(void* root, const char* path, std::uint64_t offset, std::uint8_t* out,
                       std::uint32_t capacity, std::uint32_t* got)
{
    *got = 0;
    std::ifstream input(*static_cast<std::string*>(root) + "/" + path, std::ios::binary);
    if (!input) return -2;
    input.seekg(static_cast<std::streamoff>(offset));
    input.read(reinterpret_cast<char*>(out), capacity);
    *got = static_cast<std::uint32_t>(input.gcount());
    return 0;
}

struct Hash {
    std::uint64_t value = 14695981039346656037u;
    void add(std::uint64_t word) { value = (value ^ word) * 1099511628211u; }
};

struct Trace {
    std::vector<std::uint64_t> words;
    std::vector<std::string> names;

    template <class T> void add(const std::string& name, T value)
    {
        std::uint64_t word = 0;
        if constexpr (std::is_floating_point_v<T>) {
            static_assert(sizeof(T) == sizeof word);
            std::memcpy(&word, &value, sizeof word); // every bit, not a printed approximation
        } else {
            word = static_cast<std::uint64_t>(static_cast<std::int64_t>(value));
        }
        words.push_back(word);
        names.push_back(name);
    }
};

struct MovingHash {
    Hash& hash;
    template <class... T> void all(T... values) { (hash.add(static_cast<std::uint64_t>(std::int64_t(values))), ...); }
    void operator()(const road::IdleProp&) {}
    void operator()(const road::DriftingProp& s) { all(s.lateral_motion, s.forward_motion, s.lateral_fraction, s.forward_fraction); }
    void operator()(const road::ShatterPending& s) { all(s.pattern, s.impact_speed); }
    void operator()(const road::Fragment& s)
    {
        all(s.lateral_motion, s.forward_motion, s.lateral_fraction, s.forward_fraction, s.height_limit, s.origin_height,
            s.bounces_left, s.arc_span, s.arc_frame, s.hidden_ticks, s.visible_ticks);
    }
    void operator()(const road::SlidingHazard& s) { all(s.vertical_speed, s.half_height, s.target_lateral); }
    void operator()(const road::HomingProjectile& s) { all(s.initial_gap, s.gap, s.origin_height, s.target_car); }
    void operator()(const road::WaveMine& s) { all(s.base_height, s.wave_phase, s.triggered); }
    void operator()(const road::ExplosionFx& s)
    {
        all(s.origin_lateral, s.origin_height, s.slot, s.frames_left, s.anim_half, s.frame_ticks);
    }
};

void record(Trace& trace, const road::RaceSimulation& sim, const std::vector<road::RaceEvent>& events)
{
#define ADD(field) trace.add(prefix + #field, car.field)
    for (int i = 0; i < road::cars; ++i) {
        const auto& car = sim.field[i];
        const auto prefix = "car" + std::to_string(i) + ".";
        ADD(id); ADD(progress); ADD(lateral); ADD(steer); ADD(speed); ADD(steering_limit);
        ADD(timing.lap); ADD(timing.finish_rank); ADD(timing.race_ticks); ADD(timing.lap_ticks); ADD(timing.best_lap);
        ADD(items.cooldown); ADD(items.last_bonus); ADD(items.boost_ticks); ADD(items.reverse_ticks);
        ADD(items.protection_ticks); ADD(items.selector); ADD(items.last_attacker); ADD(items.hits_dealt); ADD(items.hits_taken);
        ADD(contact.ticks); ADD(contact.blocked_ahead); ADD(contact.on_bump);
        trace.add(prefix + "contact.last", car.contact.last ? std::int64_t(*car.contact.last) : -1);
        ADD(start.preview); ADD(start.boost_ticks); ADD(start.slow_ticks);
        ADD(water_depth); ADD(spray_timer); ADD(spray); ADD(height); ADD(ground_height); ADD(ground_slope);
        ADD(height_offset); ADD(height_correction); ADD(object_height); ADD(object_slope); ADD(arc_initial);
        ADD(arc_remaining); ADD(vertical_effect); ADD(bounces); ADD(height_flags); ADD(prev_height_flags); ADD(grounded);
        ADD(recovery_delay); ADD(recovery_distance); ADD(recovery_cycle); ADD(recovery_blink);
        ADD(edge_timer); ADD(edge_phase); ADD(edge_pulse); ADD(controls.buttons()); ADD(controls.steering());
        ADD(pending_launch); ADD(ai_base_pace); ADD(ai_live_pace); ADD(ai_weave); ADD(ai_weave_dir);
        ADD(steering_fp); ADD(turn_increment); ADD(turn_limit); ADD(turn_drag); ADD(turn_force);
        ADD(lateral_adjustment); ADD(lateral_target); ADD(lateral_timer); ADD(turn_ticks);
        ADD(prev_input_flags); ADD(prev_surface_key);
    }
#undef ADD
    const auto& camera = sim.camera;
    trace.add("camera.x", camera.x);
    trace.add("camera.y", camera.y);
    trace.add("camera.slope", camera.slope);
    trace.add("camera.yaw", camera.yaw);
    trace.add("camera.front_scroll", camera.front_scroll);
    trace.add("camera.back_scroll", camera.back_scroll);
    trace.add("race.elapsed", sim.race.elapsed);
    trace.add("race.countdown", sim.race.countdown);
    trace.add("race.ticks", sim.race.ticks);
    trace.add("race.player_rank", sim.race.player_rank);
    trace.add("race.finish", sim.race.finish);
    Hash moving;
    for (const auto& object : sim.moving_objects) {
        MovingHash{moving}.all(object.id, object.lateral, object.height, object.distance, object.owner_car,
                               object.spawn_grace_ticks, object.alive, object.state.index());
        std::visit(MovingHash{moving}, object.state);
    }
    trace.add("moving_objects.count", sim.moving_objects.size());
    trace.add("moving_objects.hash", moving.value);
    Hash effects;
    const auto& w = sim.weapons;
    MovingHash{effects}.all(w.bonus_index, w.burst_uses, w.quake_owner, w.quake_ticks, w.hud_icon, w.ai_event_delay,
                            w.ai_event_timer, w.ai_event_index, w.ai_event_target, w.ai_event_command,
                            w.ai_event_pending, w.last_player_row);
    for (const auto& hit : sim.car_impacts)
        MovingHash{effects}.all(hit.start_tick, hit.car_a, hit.car_b, hit.height_fp, hit.x, hit.y, hit.active, hit.visible);
    for (const auto& event : events)
        MovingHash{effects}.all(event.kind, event.tick, event.id, event.value, event.x, event.y,
                                event.attacker, event.victim, event.spray, event.flag, event.penalized);
    trace.add("events.count", events.size());
    trace.add("effects.hash", effects.value);
}

// Follow the racing line so that the race covers the whole course. Half the time the wheel
// steers and half the time the keys do. Jump and fire now and then.
void drive(road::RaceSimulation& sim)
{
    const auto& car = sim.field[sim.player];
    const int row = static_cast<int>(car.progress) / road::section + 4;
    const double off = sim.track.segment_at(row).recovery_lateral - car.lateral;
    const int tick = sim.race.ticks;
    std::uint32_t buttons = road::kAccelerate;
    std::int32_t wheel = 0;
    if (tick / 700 % 2 == 0) wheel = std::clamp(static_cast<int>(off * 1024), -WRF_STEERING_FULL, +WRF_STEERING_FULL);
    else if (off > 12) buttons |= road::kRight;
    else if (off < -12) buttons |= road::kLeft;
    if (tick % 350 > 344) buttons |= road::kJump;
    if (tick % 210 > 204) buttons |= road::kFire;
    if (tick % 900 > 880) buttons = (buttons & ~road::kAccelerate) | road::kBrake;
    sim.player_controls().set_buttons(buttons);
    sim.player_controls().set_steering(wheel);
}

// The wheel holds for eight ticks, and the fire button works for 5 of 210 ticks.
void drive_well(road::RaceSimulation& sim, int laps, const std::string& out)
{
    std::vector<std::pair<int, int>> turns; // in 1/64 of the full wheel, and for how many times eight ticks
    sim.race.lap_limit = laps;
    for (int tick = 0; !sim.race.finished(); ++tick) {
        if (tick % 8 == 0) {
            const auto& car = sim.field[sim.player];
            const int row = static_cast<int>(car.progress) / road::section + 2;
            const double off = sim.track.segment_at(row).recovery_lateral - car.lateral;
            const int turn = std::clamp(static_cast<int>(off * 400), -WRF_STEERING_FULL, +WRF_STEERING_FULL) / 1024;
            if (turns.empty() || turns.back().first != turn) turns.emplace_back(turn, 0);
            ++turns.back().second;
        }
        sim.player_controls().set_steering(turns.back().first * 1024);
        sim.player_controls().set_buttons(3 | road::kAccelerate | (tick % 210 > 204 ? road::kFire : 0));
        sim.step();
        sim.events.clear();
    }
    std::ofstream file(out, std::ios::app);
    file << "{" << sim.track.course_id << ", " << laps << ", {";
    for (std::size_t i = 0; i < turns.size(); ++i)
        file << (i % 14 ? " " : "\n    ") << '{' << turns[i].first << ", " << turns[i].second << "},";
    file << "\n}},\n";
    std::printf("course %u: place %d\n", sim.track.course_id, sim.field[sim.player].timing.finish_rank + 1);
}

} // namespace

int main(int argc, char** argv)
{
    if (argc != 5 && argc != 6) {
        std::fprintf(stderr, "Usage: race_trace GAME_ROOT COURSE TICKS OUTPUT\n       race_trace GAME_ROOT COURSE LAPS OUTPUT good\n");
        return 2;
    }
    std::string root = argv[1];
    const std::string out = argv[4];
    const wrf_host_v2 host = silent_host(&root, read_file);
    const auto* config = road::find_course_config(std::atoi(argv[2]));
    if (!config) throw std::runtime_error("unknown course");

    road::RaceSimulation sim;
    road::CourseAssets assets;
    road::RoadRenderer renderer;
    road::RoadRumble rumble;
    const road::RoadOverlay overlay;
    sim.track = road::load_track(wrf::Host(host), *config);
    assets = road::load_assets(wrf::Host(host), *config, sim.track);
    // The same grid as the road scene, with the player at the back.
    sim.player = road::cars - 1;
    sim.player_controls().assign(road::ControllerKind::human);
    for (int i = 0; i < road::cars; ++i) {
        auto& car = sim.field[i];
        car.id = i;
        car.steering_limit = road::car_tuning(i).turn / 65536.;
        car.progress = sim.track.length() - 1000 + (7 - i) * 64;
        car.lateral = i % 2 ? -128 : 128;
    }
    sim.race.player_rank = sim.player + 1;
    sim.init_car_heights();
    sim.init_moving_objects();
    sim.init_weapons();
    sim.init_opponents();
    sim.camera.advance(sim.track, sim.field[sim.player]);

    if (argc == 6) {
        drive_well(sim, std::atoi(argv[3]), out);
        return 0;
    }

    std::ofstream values(out + ".bin", std::ios::binary);
    for (int left = std::atoi(argv[3]); left > 0; --left) {
        drive(sim);
        sim.step();
        const auto strength = rumble.strength(sim);
        const auto events = std::move(sim.events);
        sim.events.clear();
        renderer.draw_if_changed(sim, assets, overlay);
        Trace trace;
        record(trace, sim, events);
        trace.add("rumble", strength);
        Hash picture;
        for (const auto pixel : std::as_const(renderer.frame).pixels()) picture.add(pixel);
        trace.add("picture", picture.value);
        values.write(reinterpret_cast<const char*>(trace.words.data()), trace.words.size() * sizeof(std::uint64_t));
        if (left == 1) {
            std::ofstream names(out + ".names");
            for (const auto& name : trace.names) names << name << '\n';
        }
    }
    std::ofstream frame(out + ".frame", std::ios::binary);
    frame.write(reinterpret_cast<const char*>(renderer.frame.pixels().data()), renderer.frame.pixels().size());
    frame.write(reinterpret_cast<const char*>(&assets.palette[0].r), sizeof(assets.palette));
    if (!values.flush() || !frame.flush()) throw std::runtime_error("cannot write " + out);
}
