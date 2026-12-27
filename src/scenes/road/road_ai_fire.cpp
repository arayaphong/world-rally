#include "road_ai.h"
#include "road_weapons.h"

#include <algorithm>
#include <cmath>

namespace road {
namespace {

// Is there another car on the road that the weapon could reach?
template <typename Reach>
bool reaches_a_car(const RaceSimulation& sim, int index, Reach reach)
{
    return std::ranges::any_of(sim.field, [&](const Car& other) {
        return &other != &sim.field[index] && !other.recovering() && reach(other);
    });
}

double beside(const Car& car, double lateral) { return std::abs(lateral - car.lateral); }

bool has_target_ahead(const RaceSimulation& sim, int index, const WeaponSpec& spec)
{
    const Car& car = sim.field[index];
    return reaches_a_car(sim, index, [&](const Car& other) {
        const double gap = sim.track.way_ahead(car.progress, other.progress);
        return gap >= spec.min_lock_gap && gap <= spec.max_lock_gap && beside(car, other.lateral) <= 160;
    });
}

bool has_target_behind(const RaceSimulation& sim, int index, double width)
{
    const Car& car = sim.field[index];
    return reaches_a_car(sim, index, [&](const Car& other) {
        const double gap = sim.track.way_ahead(other.progress, car.progress);
        return gap >= 36 && gap <= 480 && beside(car, other.lateral) <= width;
    });
}

bool can_use_boost(const RaceSimulation& sim, const Car& car)
{
    const Segment& segment = sim.track.segment_at(row_of(car.progress));
    return car.height.grounded && car.items.boost_ticks <= 0 &&
           sim.track.surface_at(segment, car.lateral).speed_factor >= 0.95;
}

// A missile that has this car as its target, or any weapon close ahead.
bool is_threatened(const RaceSimulation& sim, int index)
{
    const Car& car = sim.field[index];
    const auto& types = sim.track.object_descriptors;
    return std::ranges::any_of(sim.moving_objects, [&](const MovingObject& object) {
        if (!object.alive || object.owner_car == index) return false;
        if (const auto* missile = std::get_if<HomingProjectile>(&object.state); missile && missile->target_car == index)
            return true;
        return object.id < types.size() && types[object.id].kind == ObjectKind::weapon_hazard &&
               sim.track.way_ahead(car.progress, object.distance) <= 180 && beside(car, object.lateral) <= 80;
    });
}

bool is_crowded(const RaceSimulation& sim, int index)
{
    const Car& car = sim.field[index];
    return reaches_a_car(sim, index, [&](const Car& other) {
        return (sim.track.way_ahead(car.progress, other.progress) <= 220 ||
                sim.track.way_ahead(other.progress, car.progress) <= 220) &&
               beside(car, other.lateral) <= 180;
    });
}

bool can_use_quake(const RaceSimulation& sim, int index)
{
    return !sim.field[index].airborne() && sim.weapons.quake_owner < 0 &&
           reaches_a_car(sim, index, [](const Car& other) { return !other.airborne(); });
}

}  // namespace

bool ai_wants_fire(const RaceSimulation& sim, int index)
{
    const Car& car = sim.field[index];
    const WeaponSpec* spec = find_weapon_spec(car.items.selector);
    if (!spec || car.ai_base_pace == 0 || car.recovering() || car.items.cooldown > 0) return false;

    switch (spec->delivery) {
    case WeaponDelivery::front_homing: return has_target_ahead(sim, index, *spec);
    case WeaponDelivery::rear_sliding_mine:
    case WeaponDelivery::rear_wave_mine: return has_target_behind(sim, index, 240);
    case WeaponDelivery::rear_sliding_burst: return has_target_behind(sim, index, 360);
    case WeaponDelivery::self_boost: return can_use_boost(sim, car);
    case WeaponDelivery::self_shield:
        return car.items.protection_ticks <= 0 && (is_threatened(sim, index) || is_crowded(sim, index));
    case WeaponDelivery::global_quake: return can_use_quake(sim, index);
    case WeaponDelivery::none: return true;
    }
    return false;
}

}  // namespace road
