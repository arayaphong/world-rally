#include "road_collision.h"
#include "road_weapons.h"

#include <algorithm>
#include <cmath>
#include <optional>
#include <variant>

namespace road {
namespace {

constexpr std::uint32_t launching_speed = 0x18000;

// What a car did to an object, for the scene.
struct Contact {
    bool breaks{};
};

bool can_be_hit(const MovingObject& object, ObjectKind kind, int car)
{
    if (!object.alive || (object.owner_car == car && object.spawn_grace_ticks > 0)) return false;
    if (std::holds_alternative<Fragment>(object.state) || std::holds_alternative<ExplosionFx>(object.state))
        return false;
    switch (kind) {
    case ObjectKind::weapon_hazard: return true;
    case ObjectKind::drifting_prop:
    case ObjectKind::breakable_prop: return !std::holds_alternative<ShatterPending>(object.state);
    default: return false;
    }
}

bool touches(const TrackData& track, const Car& car, const MovingObject& object, const ObjectDescriptor& type)
{
    const double ahead = track.shortest_way(std::floor(car.progress), object.distance);
    if (ahead < 0 || ahead - type.depth > car_length) return false;
    const double bottom = track.elevation_at(object.distance) - from_fixed(car.effective_height());
    return std::ranges::any_of(type.boxes, [&](const ObjectBox& box) {
        return object.lateral + box.left <= car.lateral + car_half_width &&
               object.lateral + box.right >= car.lateral - car_half_width &&
               car_reaches(bottom, object.height + box.top, object.height + box.bottom);
    });
}

Contact push(MovingObject& object, Car& car, int index)
{
    if (car.items.protection_ticks <= 0 && car.speed >= launching_speed) car.pending_launch |= HeightFlag::launch;
    object.owner_car = static_cast<std::int8_t>(index);
    object.spawn_grace_ticks = kDefaultSpawnGraceTicks;
    object.state = DriftingProp{.lateral_motion = to_fixed(car.steer * 40),
                                .forward_motion = static_cast<std::int32_t>(car.speed) * 70};
    return {};
}

Contact smash(MovingObject& object, const ObjectDescriptor& type, Car& car, int index)
{
    if (car.items.protection_ticks <= 0) car.pending_launch |= HeightFlag::launch;
    object.owner_car = static_cast<std::int8_t>(index);
    object.state = ShatterPending{.pattern = type.param, .impact_speed = static_cast<std::int32_t>(car.speed)};
    return {.breaks = true};
}

// Empty when the car goes past the weapon with no effect on either.
std::optional<Contact> run_into_weapon(RaceSimulation& sim, MovingObject& object, const ObjectDescriptor& type,
                                       int index)
{
    const auto* weapon = find_weapon_hazard_spec(static_cast<WeaponHazardParam>(type.param));
    if (!weapon) return std::nullopt;

    Car& car = sim.field[index];
    const bool shielded = car.items.protection_ticks > 0;
    switch (weapon->action) {
    case HazardContactAction::shatter_and_recover:
        object.state = ShatterPending{.impact_speed = static_cast<std::int32_t>(car.speed >> 1)};
        if (!shielded) car.height_flags |= HeightFlag::recover;
        break;
    case HazardContactAction::homing_threshold_recover: {
        // A missile hits only in the second half of its way.
        const auto* missile = std::get_if<HomingProjectile>(&object.state);
        if (!missile || missile->gap > missile->initial_gap >> 1) return std::nullopt;
        if (!shielded) car.height_flags |= HeightFlag::recover;
        break;
    }
    case HazardContactAction::trigger_reverse_steer:
        if (auto* mine = std::get_if<WaveMine>(&object.state)) mine->triggered = true;
        if (!shielded) car.items.reverse_ticks = weapon->duration_ticks;
        break;
    case HazardContactAction::none: return std::nullopt;
    }
    if (!shielded) record_weapon_hit(sim.field, object.owner_car, index);
    return Contact{.breaks = weapon->shatter_event_flag};
}

std::optional<Contact> run_into(RaceSimulation& sim, MovingObject& object, const ObjectDescriptor& type, int index)
{
    switch (type.kind) {
    case ObjectKind::drifting_prop: return push(object, sim.field[index], index);
    case ObjectKind::breakable_prop: return smash(object, type, sim.field[index], index);
    default: return run_into_weapon(sim, object, type, index);
    }
}

}  // namespace

void resolve_moving_contacts(RaceSimulation& sim)
{
    const auto& types = sim.track.object_descriptors;
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        if (car.recovering()) continue;
        // A car runs into one object at most in a tick.
        const auto object = std::ranges::find_if(sim.moving_objects, [&](const MovingObject& candidate) {
            return candidate.id < types.size() && can_be_hit(candidate, types[candidate.id].kind, i) &&
                   touches(sim.track, car, candidate, types[candidate.id]);
        });
        if (object == sim.moving_objects.end()) continue;

        const auto launch_before = car.pending_launch;
        const auto reverse_before = car.items.reverse_ticks;
        const auto contact = run_into(sim, *object, types[object->id], i);
        if (!contact) continue;
        sim.report({.kind = RaceEventKind::moving_contact, .id = object->id,
                    .distance = double(object->distance), .lateral = double(object->lateral),
                    .attacker = object->owner_car, .victim = i, .flag = contact->breaks,
                    .penalized = car.recovering() || car.pending_launch != launch_before ||
                                 car.items.reverse_ticks > reverse_before});
    }
}

}  // namespace road
