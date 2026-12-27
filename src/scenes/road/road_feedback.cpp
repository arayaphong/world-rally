#include "road_feedback.h"
#include "road_controller.h"
#include "trace.h"
#include <algorithm>

namespace road {
namespace {
// Sounds that module_abi.h has no name for.
constexpr std::uint32_t engine_startup = 1, red_light = 30, green_light = 31;

// The sound of hitting something on the course, or 0.
std::uint32_t object_sound(const TrackData& track, unsigned object)
{
    if (object >= 0x2000) return 0;
    if (object >= 0x1000) return WRF_ROAD_HIT_WALL;
    if (object >= track.object_descriptors.size()) return 0;
    const unsigned sound = track.object_descriptors[object].sound;
    const bool known = (sound >= 1 && sound <= 7) || (sound >= 9 && sound <= 12);
    return known ? WRF_ROAD_CRASH_ROCK - 1 + sound : 0;
}

class Reporter {
public:
    Reporter(const wrf::Host& host, const RaceSimulation& sim) : host_(host), sim_(sim) {}
    void report(const RaceEvent& event) const;

private:
    void play(std::uint32_t sound) const
    {
        if (sound && sim_.track.setup.effects_enabled()) host_.play_effect(sound);
    }
    void play_object(const RaceEvent& event) const { play(object_sound(sim_.track, event.id)); }
    bool is_near(const RaceEvent& event) const { return sim_.is_within_camera_hearing(event.distance); }

    void car_impact(const RaceEvent& event) const;
    void weapon_use(const RaceEvent& event) const;
    void moving_contact(const RaceEvent& event) const;

    const wrf::Host& host_;
    const RaceSimulation& sim_;
};

void Reporter::report(const RaceEvent& event) const
{
    using enum RaceEventKind;
    const int tick = event.tick;
    const double distance = event.distance, lateral = event.lateral;
    switch (event.kind) {
    case countdown_light:
        if (event.flag) wrf::trace("road_first_red");
        play(event.id ? red_light : green_light);
        if (!event.id) wrf::trace("road_green");
        break;
    case car_impact:
        this->car_impact(event);
        break;
    case track_contact:
        play_object(event);
        wrf::trace("road_contact tick={} object={} distance={:.2f} lateral={:.2f} speed={}->{}", tick,
                   wrf::hex(event.id), distance, lateral, kmh(event.speed_before), kmh(event.speed_after));
        break;
    case collision_stop:
        wrf::trace("road_collision_stop tick={} speed={}->{}", tick, kmh(event.speed_before), kmh(event.speed_after));
        break;
    case rival_track_contact:
        if (!is_near(event)) break;
        play_object(event);
        wrf::trace("road_rival_contact tick={} car={} object={} bump={:d} distance={:.2f} lateral={:.2f}", tick,
                   event.victim, wrf::hex(event.id), event.flag, distance, lateral);
        break;
    case bump:
        play_object(event);
        wrf::trace("road_bump tick={} distance={:.2f}", tick, distance);
        break;
    case tyre_spray:
        wrf::trace("road_spray tick={} kind={} distance={:.2f} lateral={:.2f}", tick,
                   event.spray == TyreSpray::water ? "water" : "dust", distance, lateral);
        break;
    case lap_advance:
        if (event.flag) play(sim_.race.player_rank <= 3 ? WRF_ROAD_FINISH_CHEER : WRF_ROAD_FINISH_BOO);
        else if (event.id >= 2) play(WRF_ROAD_LAP_BEEP);
        break;
    case rocket_start:
        wrf::trace("road_rocket_start tick={} kind={} preview={}", tick, event.flag ? "boost" : "stall",
                   wrf::hex(event.id));
        break;
    case weapon_pickup:
        play(WRF_ROAD_COLLECT_WEAPON);
        wrf::trace("road_weapon_pickup tick={} selector={} box={} distance={:.2f} lateral={:.2f}", tick, event.value,
                   event.id, distance, lateral);
        break;
    case weapon_use:
        this->weapon_use(event);
        break;
    case ai_weapon_warn:
        play(WRF_ROAD_AI_WEAPON);
        wrf::trace("road_ai_weapon_warn tick={} target={} cmd={}", tick, event.id, event.value);
        break;
    case jump_takeoff:
        if (event.flag) play(WRF_ROAD_JUMP_UP);
        wrf::trace("road_jump_takeoff tick={} distance={:.2f} lateral={:.2f}", tick, distance, lateral);
        break;
    case jump_land:
        // The cars also fall onto the grid before the start.
        if (sim_.race.countdown <= 0) play(WRF_ROAD_LANDING);
        wrf::trace("road_jump_land tick={} distance={:.2f} lateral={:.2f}", tick, distance, lateral);
        break;
    case recovery_start:
        if (event.flag) play(WRF_ROAD_LONG_FALL);
        wrf::trace("road_recovery tick={} distance={:.2f} lateral={:.2f}", tick, distance, lateral);
        break;
    case moving_contact:
        this->moving_contact(event);
        break;
    case bomb_explode:
        if (!is_near(event)) break;
        play_object(event);
        wrf::trace("road_bomb_explode tick={} id={} distance={:.2f} lateral={:.2f} owner={}", tick, event.id, distance,
                   lateral, event.attacker);
        break;
    }
}

// The player hears their own car at all times, and the others only near the camera.

void Reporter::car_impact(const RaceEvent& event) const
{
    const bool own = event.attacker == sim_.player || event.victim == sim_.player;
    if (!own && !is_near(event)) return;
    play(WRF_ROAD_CAR_IMPACT);
    if (own)
        wrf::trace("road_car_impact tick={} x={} y={} visible={:d}", event.tick, event.x, event.y, event.flag);
    else
        wrf::trace("road_rival_car_impact tick={} cars={},{} distance={:.2f} lateral={:.2f}", event.tick, event.attacker,
                   event.victim, event.distance, event.lateral);
}

void Reporter::weapon_use(const RaceEvent& event) const
{
    const bool own = event.attacker == sim_.player;
    if (!own && !is_near(event)) return;
    play(WRF_ROAD_USE_WEAPON);
    if (own)
        wrf::trace("road_weapon_use tick={} selector={} distance={:.2f} lateral={:.2f}", event.tick, event.value,
                   event.distance, event.lateral);
    else
        wrf::trace("road_rival_weapon_use tick={} car={} selector={} distance={:.2f} lateral={:.2f}", event.tick,
                   event.attacker, event.value, event.distance, event.lateral);
}

void Reporter::moving_contact(const RaceEvent& event) const
{
    const bool own = event.victim == sim_.player;
    if (!own && !is_near(event)) return;
    play_object(event);
    if (own)
        wrf::trace("road_moving_contact tick={} id={} shatter={:d} distance={:.2f} lateral={:.2f} owner={}", event.tick,
                   event.id, event.flag, event.distance, event.lateral, event.attacker);
    else
        wrf::trace("road_rival_moving_contact tick={} car={} id={} shatter={:d} distance={:.2f} lateral={:.2f} owner={}",
                   event.tick, event.victim, event.id, event.flag, event.distance, event.lateral, event.attacker);
}

std::uint32_t skid_sound(const RaceSimulation& sim, bool driving)
{
    const Car& car = sim.field[sim.player];
    if (!driving || sim.demo_mode || sim.race.countdown > 0 || car.airborne() || car.recovering() || car.speed == 0) return 0;
    if (car.controls.buttons() & kBrake) return WRF_ROAD_SKID_BRAKE;
    return car.steering.force != 0 ? WRF_ROAD_SKID_TURN : 0;
}
}  // namespace

unsigned RoadRumble::strength(const RaceSimulation& sim)
{
    if (sim.demo_mode || sim.track.setup.rumble_disabled || sim.race.countdown) return 0;

    unsigned peak = 0;
    for (const auto& event : sim.events) {
        const bool own = event.victim == sim.player;
        switch (event.kind) {
        case RaceEventKind::track_contact:
            // This is a wall or a car that changed the speed. A car_impact also tells of a helpful push
            // from behind, and of other cars.
            if (own && event.speed_after < event.speed_before)
                peak = std::max(peak, std::min(100u, 30 + kmh(event.speed_before - event.speed_after)));
            break;
        case RaceEventKind::collision_stop:
            if (own) peak = 100;
            break;
        case RaceEventKind::moving_contact:
            if (own && event.penalized) peak = std::max(peak, 70u);
            break;
        case RaceEventKind::jump_takeoff:
            jumping_ = true;
            break;
        case RaceEventKind::jump_land:
            if (!jumping_) break;
            peak = std::max(peak, 55u);
            jumping_ = sim.field[sim.player].airborne(); // it bounces again
            break;
        case RaceEventKind::recovery_start:
            jumping_ = false;
            break;
        default:
            break;
        }
    }
    return peak;
}

void report_events(const wrf::Host& host, const RaceSimulation& sim)
{
    const Reporter reporter(host, sim);
    for (const auto& event : sim.events) reporter.report(event);
}

DrivingSounds::Engine DrivingSounds::engine_of(const RaceSimulation& sim, bool driving)
{
    const Car& car = sim.field[sim.player];
    // On the grid the throttle only revs the engine.
    const bool revving = sim.race.countdown > 0 && car.start.preview > 0;
    return {revving ? std::min(240u, kmh(car.start.preview * 5)) : kmh(car.speed),
            driving && (car.controls.buttons() & kAccelerate)};
}

void DrivingSounds::start(const wrf::Host& host, const RaceSimulation& sim)
{
    if (!sim.track.setup.effects_enabled()) return;
    engine_ = engine_of(sim, true);
    host.set_engine(engine_.speed, engine_.throttle);
    host.play_effect(engine_startup);
}

void DrivingSounds::update(const wrf::Host& host, const RaceSimulation& sim, bool paused)
{
    if (!sim.track.setup.effects_enabled()) return;
    const bool driving = !paused && !sim.race.finished();
    if (const auto skid = skid_sound(sim, driving); skid != skid_) {
        skid_ = skid;
        host.play_effect(skid ? skid : std::uint32_t{WRF_ROAD_SKID_STOP});
    }
    if (const auto engine = engine_of(sim, driving); engine != engine_) {
        engine_ = engine;
        host.set_engine(engine.speed, engine.throttle);
    }
}

}  // namespace road
