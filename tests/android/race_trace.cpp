// Drive a race without a window and write everything that decides it, tick by tick:
//   race_trace GAME_ROOT COURSE TICKS OUTPUT
// OUTPUT.names lists the values of a tick, OUTPUT.bin holds them as 64-bit words, and OUTPUT.frame
// is the last picture as 320x200 palette indices followed by the palette.
//   race_trace GAME_ROOT COURSE TICKS OUTPUT stunts
// Give the cars every weapon, drop them on roofs and into gaps, push them together and hold the wheel at full lock.
// The first drive stays near the racing line and rarely gets there.
//   race_trace GAME_ROOT COURSE LAPS OUTPUT good
// Drive well instead, and append the wheel to OUTPUT for tests/native/scene_trace.cpp to repeat. The drives in
// tests/native/fixtures/good_races.inc are 7 with 2 laps, which wins, 13 with 2 laps, which comes second
// after rivals have aimed weapons at the player, and 14 with 2 laps, where a mine reverses the steering.
#include "road.h"
#include "road_controller.h"
#include "road_course_config.h"
#include "road_feedback.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "road_weapons.h"
#include "../native/silent_host.h"
#include "track_files.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <optional>
#include <random>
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

// Every bit of a value, not a printed approximation.
template <class T> std::uint64_t word_of(T value)
{
    if constexpr (std::is_floating_point_v<T>) {
        static_assert(sizeof(T) == sizeof(std::uint64_t));
        std::uint64_t word;
        std::memcpy(&word, &value, sizeof word);
        return word;
    } else {
        return static_cast<std::uint64_t>(static_cast<std::int64_t>(value));
    }
}

struct Hash {
    std::uint64_t value = 14695981039346656037u;
    void add(std::uint64_t word) { value = (value ^ word) * 1099511628211u; }
    template <class... T> void all(T... values) { (add(word_of(values)), ...); }
};

struct Trace {
    std::vector<std::uint64_t> words;
    std::vector<std::string> names;

    template <class T> void add(const std::string& name, T value)
    {
        words.push_back(word_of(value));
        names.push_back(name);
    }
};

struct MovingHash {
    Hash& hash;
    template <class... T> void all(T... values) { hash.all(values...); }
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
    // The names stay as they are when a member gets another name, so that the two versions can be compared.
    for (int i = 0; i < road::cars; ++i) {
        const auto& car = sim.field[i];
        const auto add = [&](const char* name, auto value) { trace.add("car" + std::to_string(i) + "." + name, value); };
        add("id", car.id);
        add("progress", car.progress);
        add("lateral", car.lateral);
        add("steer", car.steer);
        add("speed", car.speed);
        add("steering_limit", car.steering_limit);
        add("timing.lap", car.timing.lap);
        add("timing.finish_rank", car.timing.finish_rank);
        add("timing.race_ticks", car.timing.race_ticks);
        add("timing.lap_ticks", car.timing.lap_ticks);
        add("timing.best_lap", car.timing.best_lap);
        add("items.cooldown", car.items.cooldown);
        add("items.last_bonus", car.items.last_bonus);
        add("items.boost_ticks", car.items.boost_ticks);
        add("items.reverse_ticks", car.items.reverse_ticks);
        add("items.protection_ticks", car.items.protection_ticks);
        add("items.selector", car.items.selector);
        add("items.last_attacker", car.items.last_attacker);
        add("items.hits_dealt", car.items.hits_dealt);
        add("items.hits_taken", car.items.hits_taken);
        add("contact.ticks", car.contact.ticks);
        add("contact.blocked_ahead", car.contact.blocked_ahead);
        add("contact.on_bump", car.contact.on_bump);
        add("contact.last", car.contact.last ? std::int64_t(*car.contact.last) : -1);
        add("start.preview", car.start.preview);
        add("start.boost_ticks", car.start.boost_ticks);
        add("start.slow_ticks", car.start.slow_ticks);
        add("water_depth", car.water_depth);
        add("spray_timer", car.spray_timer);
        add("spray", car.spray);
        add("height", car.height);
        add("ground_height", car.ground_height);
        add("ground_slope", car.ground_slope);
        add("height_offset", car.height_offset);
        add("height_correction", car.height_correction);
        add("object_height", car.object_height);
        add("arc_initial", car.arc_initial);
        add("arc_remaining", car.arc_remaining);
        add("vertical_effect", car.vertical_effect);
        add("bounces", car.bounces);
        add("height_flags", car.height_flags);
        add("prev_height_flags", car.prev_height_flags);
        add("grounded", car.grounded);
        add("recovery_delay", car.recovery_delay);
        add("recovery_distance", car.recovery_distance);
        add("recovery_cycle", car.recovery_cycle);
        add("recovery_blink", car.recovery_blink);
        add("edge_timer", car.edge_timer);
        add("controls.buttons()", car.controls.buttons());
        add("controls.steering()", car.controls.steering());
        add("pending_launch", car.pending_launch);
        add("ai_base_pace", car.ai_base_pace);
        add("ai_live_pace", car.ai_live_pace);
        add("ai_weave", car.ai_weave);
        add("ai_weave_dir", car.ai_weave_dir);
        add("steering_fp", car.steering_fp);
        add("turn_increment", car.turn_increment);
        add("turn_limit", car.turn_limit);
        add("turn_drag", car.turn_drag);
        add("turn_force", car.turn_force);
        add("lateral_adjustment", car.lateral_adjustment);
        add("lateral_target", car.lateral_target);
        add("lateral_timer", car.lateral_timer);
        add("turn_ticks", car.turn_ticks);
        add("prev_input_flags", car.prev_input_flags);
        add("prev_surface_key", car.prev_surface_key);
    }
    const auto& camera = sim.camera;
    trace.add("camera.x", camera.x);
    trace.add("camera.y", camera.y);
    trace.add("camera.slope", camera.slope);
    trace.add("camera.yaw", camera.yaw);
    trace.add("camera.target_yaw", camera.target_yaw);
    trace.add("camera.fly_in", camera.fly_in);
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
        MovingHash{effects}.all(hit.start_tick, hit.car_a, hit.car_b, hit.progress, hit.lateral, hit.height_fp, hit.x, hit.y, hit.active, hit.visible);
    for (const auto& event : events)
        MovingHash{effects}.all(event.kind, event.tick, event.id, event.value, event.x, event.y, event.distance, event.lateral,
                                event.speed_before, event.speed_after,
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

// Puts the cars where a drive rarely gets. Every random number comes straight from the generator, because
// the distributions of the standard library give other numbers with another library, and never twice in the
// arguments of one call, because each compiler chooses the order of those.
class Stunts {
public:
    Stunts(road::RaceSimulation& simulation, unsigned course) : sim(simulation), random(course), human_player(course % 4 != 3)
    {
        for (int row = 0; row < static_cast<int>(sim.track.rows.size()); ++row) {
            const auto& segment = sim.track.rows[row];
            if (!sim.track.decks[segment.group].empty()) decks.push_back(row);
            for (const int lateral : {-300, 0, 300})
                if (sim.track.surface_at(segment, lateral).type == 2) gaps.push_back({double(lateral), row * 64. + 32});
            for (const auto& obstacle : sim.track.obstacles[segment.group])
                if (obstacle.kind == road::ObjectKind::bonus_box || obstacle.kind == road::ObjectKind::low_launch)
                    ramps_and_boxes.push_back({(obstacle.left + obstacle.right) / 2., row * 64. + obstacle.near});
        }
        // Soon the list of the bonus boxes starts again.
        sim.weapons.bonus_index = 254;
        // The rivals need no lap before their first weapon.
        sim.weapons.ai_event_delay = 40;
        // The race must not end: the scene stops the simulation there. The dial has one digit for the laps.
        sim.race.lap_limit = 9;
        sim.player_controls().assign(human_player ? road::ControllerKind::human : road::ControllerKind::ai);
        sim.field[(sim.player + 3) % road::cars].controls.assign(road::ControllerKind::human);
    }

    void before_step(int ticks_left)
    {
        for (int i = 0; i < road::cars; ++i)
            if (sim.field[i].controls.is_human()) drive(sim.field[i], drivers[i]);
        if (sim.race.countdown) return;
        const int tick = sim.race.ticks;
        if (tick % 23 == 0) {
            const int index = below(road::cars);
            give_weapon(index, below(8));
        }
        if (tick % 70 == 0) stunt(tick / 70 % 9);
        if (tick % 70 == 5 && tick / 70 % 9 == 2) stunt(2);
        if (tick / 70 % 9 == 3) turn_hard(tick % 70);
        for (auto& car : sim.field) test_height(car);
        if (tick / 70 % 9 == 3) turn_hard(tick % 70);
        // Too high for the roof it stood on a moment ago.
        for (auto& car : sim.field)
            if (car.object_height != INT32_MAX && !car.airborne() && !below(20)) car.height = car.object_height + (100 << 16);
        if (ticks_left == 250) fill_pool();
    }

private:
    road::RaceSimulation& sim;
    std::mt19937 random;
    bool human_player;
    std::vector<int> decks;
    std::vector<road::Position> gaps, ramps_and_boxes;
    struct Driver {
        std::uint32_t held = 0;
        std::int32_t wheel = 0;
        int hold = 0;
    };
    std::array<Driver, road::cars> drivers;

    int below(int n) { return static_cast<int>(random() % static_cast<unsigned>(n)); }

    void drive(road::Car& car, Driver& driver)
    {
        if (--driver.hold <= 0) {
            auto& [held, wheel, hold] = driver;
            hold = 1 + below(40);
            held = road::kAccelerate;
            wheel = 0;
            const int what = below(12);
            if (what < 3) held |= road::kLeft;
            else if (what < 6) held |= road::kRight;
            else if (what < 8) wheel = below(2 * WRF_STEERING_FULL + 1) - WRF_STEERING_FULL;
            else if (what == 8) held |= road::kLeft | road::kRight;
            else if (what == 9) held |= road::kJump;
            else if (what == 10) held = road::kBrake;
            if (!below(3)) held |= road::kFire;
        }
        car.controls.set_buttons(driver.held);
        car.controls.set_steering(driver.wheel);
    }

    void give_weapon(int index, int selector)
    {
        auto& items = sim.field[index].items;
        items.cooldown = below(4) ? 0 : 5;
        items.selector = static_cast<road::WeaponSelector>(selector);
    }

    void fire(int index, road::WeaponSelector selector)
    {
        give_weapon(index, static_cast<int>(selector));
        sim.field[index].items.cooldown = 0;
        road::dispatch_weapon(sim, index);
    }

    // Stay in the same lap, so that no car finishes one it has not driven.
    void place(road::Car& car, double course_distance, double lateral)
    {
        const double length = sim.track.length();
        car.progress = std::floor(car.progress / length) * length + std::fmod(course_distance + length, length);
        car.lateral = lateral;
    }

    void stunt(int which)
    {
        const int index = below(2) ? sim.player : below(road::cars);
        auto& car = sim.field[index];
        const int other = (index + 1 + below(road::cars - 1)) % road::cars;
        auto& rival = sim.field[other];
        switch (which) {
        case 0: // A mine right in front of the car.
            place(rival, car.progress + 40 + below(100), car.lateral);
            fire(other, below(2) ? road::WeaponSelector::reverse_mine : road::WeaponSelector::rear_mine);
            break;
        case 1: // On, above or under a roof or a bridge.
            if (decks.empty()) break;
            for (auto& each : sim.field) {
                const double deck = decks[below(static_cast<int>(decks.size()))] * 64.;
                const double before = below(128);
                place(each, deck - before, below(401) - 200);
                each.height += (below(300) - 40) << 16;
            }
            break;
        case 2: { // All cars run into each other, the last one is the fastest.
            const double front = car.progress + 200;
            for (int i = 0; i < road::cars; ++i) {
                auto& each = sim.field[(index + i) % road::cars];
                place(each, front - 22 * i, below(40) - 20);
                each.speed = 0x20000 + i * 0x10000;
            }
            break;
        }
        case 3: // See turn_hard.
            break;
        case 4: // Mines, and then a car, where the course has no ground.
            if (gaps.empty()) break;
            for (const auto selector : {road::WeaponSelector::rear_mine, road::WeaponSelector::reverse_mine}) {
                const auto gap = gaps[below(static_cast<int>(gaps.size()))];
                place(rival, gap.progress, gap.lateral);
                fire(other, selector);
            }
            break;
        case 5: // High above the ground.
            car.height += (60 + below(200)) << 16;
            break;
        case 6: // Something that a car can push or break.
            for (const auto& object : sim.moving_objects)
                if (std::holds_alternative<road::IdleProp>(object.state) && !below(3)) {
                    place(car, object.distance - 150, object.lateral);
                    break;
                }
            break;
        case 7: // Over a small ramp, and through a bonus box or over it.
            if (ramps_and_boxes.empty()) break;
            {
                const auto box = ramps_and_boxes[below(static_cast<int>(ramps_and_boxes.size()))];
                place(car, box.progress - 100, box.lateral);
                car.height += below(2) * (150 << 16);
            }
            break;
        case 8: // A missile without a target, and one with a target.
            fire(index, road::WeaponSelector::homing_missile);
            place(car, rival.progress - 200, rival.lateral);
            fire(index, road::WeaponSelector::homing_missile);
            break;
        }
    }

    // The simulation compares the height of a car with a roof and with the ground, and has a limit at each of
    // these distances. Put the car on a limit, or one unit beside it.
    void test_height(road::Car& car)
    {
        constexpr std::array roof_limits{100, 48, 0, -16, -46, -48, -62};
        constexpr std::array ground_limits{78, 2, 0, -62};
        const auto lift = [&](std::int32_t surface, int limit) {
            car.height += surface - car.effective_height() + (limit + below(3) - 1) * 65536;
        };
        if (car.object_height != INT32_MAX) {
            if (!below(10)) lift(car.object_height, roof_limits[below(static_cast<int>(roof_limits.size()))]);
        } else if (!below(300)) {
            lift(car.ground_height, ground_limits[below(static_cast<int>(ground_limits.size()))]);
        }
    }

    // Full lock at full speed, until the car runs into one with a shield, which stops it.
    void turn_hard(int tick)
    {
        for (int i = 0; i < road::cars; ++i) {
            auto& car = sim.field[i];
            if (!car.controls.is_human()) continue;
            if (tick == 0) {
                // Back on the ground with a shield, whatever happened to it before.
                car.height = car.ground_height;
                car.height_offset = car.height_correction = 0;
                car.height_flags = car.prev_height_flags = road::HeightFlag::contact;
                car.contact = {};
                car.items.protection_ticks = 60;
                const bool right = below(2);
                const auto lock = static_cast<std::int32_t>(road::car_tuning(car.id).turn);
                car.steering_fp = right ? lock : -lock; // turning the wheel this far takes a second
                drivers[i] = {road::kAccelerate | (right ? road::kRight : road::kLeft), 0, 100};
            }
            if (tick < 60) {
                // Keep it on the road. One time it loses its speed at once while the tyres drag.
                car.lateral = 0;
                car.speed = tick == 58 ? 0x2000 : road::car_tuning(car.id).top;
            }
            else if (tick == 60) {
                auto& rival = sim.field[(i + 1) % road::cars];
                place(rival, car.progress + 25, car.lateral);
                rival.items.protection_ticks = 30;
            }
        }
    }

    // The course holds 256 moving things. The missiles explode after that and find no room.
    void fill_pool()
    {
        for (int i = 0; i < road::cars; ++i) fire(i, road::WeaponSelector::homing_missile);
        for (int i = 0; i < 300; ++i)
            fire(i % road::cars, i % 2 ? road::WeaponSelector::rear_mine : road::WeaponSelector::reverse_mine);
        for (auto& object : sim.moving_objects)
            if (std::holds_alternative<road::SlidingHazard>(object.state)) {
                object.state = road::ShatterPending{0, 0x40000};
                break;
            }
    }
};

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
    file << "{" << sim.track.course_id << ", " << laps << ", " << sim.field[sim.player].timing.finish_rank + 1 << ", {";
    for (std::size_t i = 0; i < turns.size(); ++i)
        file << (i % 14 ? " " : "\n    ") << '{' << turns[i].first << ", " << turns[i].second << "},";
    file << "\n}},\n";
    std::printf("course %u: place %d\n", sim.track.course_id, sim.field[sim.player].timing.finish_rank + 1);
}

} // namespace

int main(int argc, char** argv)
{
    if (argc != 5 && argc != 6) {
        std::fprintf(stderr, "Usage: race_trace GAME_ROOT COURSE TICKS OUTPUT [stunts]\n       race_trace GAME_ROOT COURSE LAPS OUTPUT good\n");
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
    sim.track = road::load_track(wrf::Host(host), *config);
    assets = road::load_assets(wrf::Host(host), *config, sim.track);
    const bool stunts = argc == 6 && std::string(argv[5]) == "stunts";
    const unsigned course = sim.track.course_id;
    // The same grid as the road scene, with the player at the back. The stunts begin anywhere on it.
    sim.player = stunts ? static_cast<int>(course % road::cars) : road::cars - 1;
    sim.player_controls().assign(road::ControllerKind::human);
    for (int i = 0; i < road::cars; ++i) {
        auto& car = sim.field[i];
        car.id = stunts ? static_cast<int>((i + course / 3) % road::cars) : i;
        car.steering_limit = road::car_tuning(car.id).turn / 65536.;
        car.progress = sim.track.length() - 1000 + (7 - i) * 64;
        car.lateral = i % 2 ? -128 : 128;
    }
    sim.race.player_rank = sim.player + 1;
    sim.init_car_heights();
    sim.init_moving_objects();
    sim.init_weapons();
    sim.init_opponents();
    sim.camera.advance(sim.track, sim.field[sim.player]);

    if (argc == 6 && !stunts) {
        drive_well(sim, std::atoi(argv[3]), out);
        return 0;
    }

    std::optional<Stunts> tricks;
    if (stunts) tricks.emplace(sim, course);
    std::ofstream values(out + ".bin", std::ios::binary);
    for (int left = std::atoi(argv[3]); left > 0; --left) {
        if (tricks) tricks->before_step(left);
        else drive(sim);
        sim.step();
        const auto strength = rumble.strength(sim);
        const auto events = std::move(sim.events);
        sim.events.clear();
        // Drawing takes most of the time, and the first drive compares every picture.
        if (!stunts || left % 8 == 1) renderer.draw_if_changed(sim, assets);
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
