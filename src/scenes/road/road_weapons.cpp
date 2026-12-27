#include "road_weapons.h"
#include "road_sim_physics.h"

#include <algorithm>
#include <array>
#include <limits>
#include <utility>

namespace road {
namespace {

// ROAD.EXE LE 0x4cea6 (256-entry bonus selector wheel).
constexpr std::array<std::uint8_t, 256> bonus_wheel{{
    1, 2, 6, 1, 1, 0, 0, 2, 1, 2, 6, 5, 1, 5, 1, 1,
    2, 2, 1, 2, 5, 1, 0, 6, 5, 2, 2, 1, 5, 2, 1, 0,
    1, 1, 5, 2, 5, 5, 6, 0, 2, 5, 1, 0, 5, 2, 0, 5,
    0, 1, 1, 2, 6, 2, 2, 2, 0, 1, 0, 2, 5, 1, 2, 1,
    2, 2, 6, 0, 2, 5, 1, 5, 5, 5, 1, 1, 0, 5, 1, 0,
    2, 5, 1, 5, 1, 1, 5, 2, 0, 1, 1, 5, 0, 1, 1, 5,
    5, 2, 0, 2, 1, 6, 0, 5, 5, 1, 2, 1, 2, 2, 2, 2,
    0, 1, 0, 0, 2, 0, 2, 1, 1, 2, 5, 5, 1, 1, 0, 5,
    1, 2, 2, 5, 0, 1, 0, 2, 2, 0, 5, 2, 5, 1, 5, 0,
    5, 1, 2, 0, 1, 5, 0, 1, 0, 2, 1, 6, 0, 0, 2, 0,
    2, 5, 2, 0, 1, 5, 5, 0, 5, 2, 2, 1, 1, 0, 0, 1,
    5, 0, 5, 2, 1, 1, 2, 2, 1, 2, 0, 1, 0, 0, 2, 1,
    0, 1, 0, 0, 1, 1, 0, 5, 0, 1, 0, 0, 0, 5, 0, 0,
    2, 2, 0, 5, 1, 5, 5, 1, 0, 0, 0, 0, 1, 5, 0, 1,
    1, 0, 1, 0, 5, 1, 5, 1, 5, 0, 1, 5, 0, 1, 0, 1,
    5, 0, 6, 1, 5, 1, 1, 5, 0, 1, 0, 1, 0, 2, 0, 1,
}};
constexpr int rival_pickup_wait = 24; // ticks before a rival can use what it picked up

// ROAD.EXE LE 0x52f13 spread offsets for selector 6 burst.
constexpr std::array<int, 7> burst_spread{300, -300, 200, -200, 100, -100, 0};

// Give the object to the race, unless there is no room.
void launch(RaceSimulation& sim, int owner, MovingObject object)
{
    if (sim.moving_objects.size() >= max_moving_objects) return;
    object.owner_car = owner;
    object.spawn_grace_ticks = spawn_grace_ticks;
    sim.moving_objects.push_back(object);
}

int launch_height(const Car& car, int half_height, const WeaponSpec& spec)
{
    return ((car.ground_height - car.effective_height()) >> 16) - half_height - spec.spawn_clearance;
}

void drop_mine(RaceSimulation& sim, int index, const WeaponSpec& spec, int spread = 0)
{
    const Car& car = sim.field[index];
    const unsigned id = sim.track.effect_base() + spec.effect_sprite_offset;
    const int half_height = sim.track.half_height(id);
    MovingObject mine{.id = id, .lateral = floor_to_int(car.lateral) + (spread >> 4),
                      .height = launch_height(car, half_height, spec),
                      .distance = sim.track.wrap_distance(floor_to_int(car.progress) - 1)};
    if (spec.delivery == WeaponDelivery::rear_wave_mine)
        mine.state = WaveMine{.base_height = mine.height};
    else
        mine.state = SlidingHazard{.vertical_speed = static_cast<std::int32_t>(car.speed + 0x40000),
                                   .half_height = half_height, .target_lateral = mine.lateral + spread};
    launch(sim, index, mine);
}

struct Lock {
    int car, gap;
};

// The nearest car ahead. A missile with no target flies as far as it can.
Lock find_target(const RaceSimulation& sim, int index, const WeaponSpec& spec)
{
    const int from = floor_to_int(sim.field[index].progress) + 1;
    Lock lock{-1, spec.max_lock_gap};
    for (int i = 0; i < cars; ++i) {
        const int gap = sim.track.wrap_distance(floor_to_int(sim.field[i].progress) - from);
        if (i != index && gap >= spec.min_lock_gap && gap <= lock.gap) lock = {i, gap};
    }
    return lock;
}

void launch_missile(RaceSimulation& sim, int index, const WeaponSpec& spec)
{
    const Car& car = sim.field[index];
    const Lock lock = find_target(sim, index, spec);
    const unsigned id = sim.track.effect_base() + spec.effect_sprite_offset;
    const int height = launch_height(sim.field[lock.car >= 0 ? lock.car : index], sim.track.half_height(id), spec);
    const int even_gap = lock.gap & ~1;
    launch(sim, index, {.id = id, .lateral = floor_to_int(car.lateral), .height = height,
                        .distance = sim.track.wrap_distance(floor_to_int(car.progress)),
                        .state = HomingProjectile{.initial_gap = even_gap, .gap = even_gap, .origin_height = height,
                                                  .target_car = lock.car}});
}

void drop_burst(RaceSimulation& sim, int index, const WeaponSpec& spec)
{
    if (sim.weapons.burst_uses >= spec.max_race_uses) return;
    ++sim.weapons.burst_uses;
    for (const int spread : burst_spread) drop_mine(sim, index, spec, spread);
}

void start_quake(RaceSimulation& sim, int index, const WeaponSpec& spec)
{
    sim.weapons.quake_owner = index;
    sim.weapons.quake_ticks = spec.duration_ticks;
    for (int i = 0; i < cars; ++i)
        if (i != index && !sim.field[i].airborne() && !sim.field[i].recovering())
            record_weapon_hit(sim.field, index, i);
}

void step_quake(WeaponState& weapons)
{
    if (weapons.quake_owner >= 0 && --weapons.quake_ticks <= 0) {
        weapons.quake_ticks = 0;
        weapons.quake_owner = -1;
    }
}

int weapon_icon(const RaceSimulation& sim)
{
    const Car& car = sim.field[sim.player];
    // The icons turn while the weapon can't be used yet.
    if (car.items.cooldown > 0) return no_weapon_icon + ((sim.race.ticks * 3 + floor_to_int(car.progress)) & 7);
    const auto* spec = find_weapon_spec(car.items.selector);
    return spec ? spec->hud_icon : no_weapon_icon;
}

}  // namespace

void init_weapons(RaceSimulation& sim)
{
    sim.weapons = {};
    sim.weapons.ai.delay = sim.track.ai.weapon_delay + static_cast<int>(sim.track.rows.size()) - 10;
    for (Car& car : sim.field) car.items = {};
}

void record_weapon_hit(CarField& field, int attacker, int victim)
{
    CarItems& items = field[victim].items;
    ++items.hits_taken;
    items.last_attacker = attacker;
    if (attacker >= 0 && attacker < cars && attacker != victim) ++field[attacker].items.hits_dealt;
}

bool dispatch_weapon(RaceSimulation& sim, int car_index)
{
    Car& car = sim.field[car_index];
    const auto* spec = find_weapon_spec(car.items.selector);
    if (!spec || car.items.cooldown > 0 || (spec->require_grounded && car.airborne()) ||
        (spec->delivery == WeaponDelivery::global_quake && sim.weapons.quake_owner >= 0))
        return false;

    car.items.selector = WeaponSelector::none;
    switch (spec->delivery) {
    case WeaponDelivery::rear_sliding_mine:
    case WeaponDelivery::rear_wave_mine: drop_mine(sim, car_index, *spec); break;
    case WeaponDelivery::rear_sliding_burst: drop_burst(sim, car_index, *spec); break;
    case WeaponDelivery::front_homing: launch_missile(sim, car_index, *spec); break;
    case WeaponDelivery::self_boost: car.items.boost_ticks += spec->duration_ticks; break;
    case WeaponDelivery::self_shield: car.items.protection_ticks += spec->duration_ticks; break;
    case WeaponDelivery::global_quake: start_quake(sim, car_index, *spec); break;
    case WeaponDelivery::none: break;
    }
    sim.report({.kind = RaceEventKind::weapon_use, .value = std::to_underlying(spec->selector),
                .distance = car.progress, .lateral = car.lateral, .attacker = car_index});
    return true;
}

bool try_pickup_bonus(RaceSimulation& sim, int car_index, std::uint32_t box_uid)
{
    Car& car = sim.field[car_index];
    if (car.items.last_bonus == box_uid || car.items.selector != WeaponSelector::none) return false;

    car.items.cooldown = car.controls.is_human() ? 0 : rival_pickup_wait;
    car.items.last_bonus = box_uid;
    const int rank = car_index == sim.player && sim.race.ticks == 0 ? sim.race.player_rank
                                                                    : RaceProgress::rank_of(sim.field, car_index);
    int& place = sim.weapons.bonus_index;
    if (place < 0) place = sim.race.ticks & 0xff;
    const WeaponSpec* spec{};
    do {
        place = (place + 1) % static_cast<int>(bonus_wheel.size());
        spec = find_weapon_spec(static_cast<WeaponSelector>(bonus_wheel[static_cast<std::size_t>(place)]));
    } while (rank == 2 && spec->skip_at_rank_two);
    car.items.selector = spec->selector;

    if (car_index == sim.player)
        sim.report({.kind = RaceEventKind::weapon_pickup, .id = box_uid,
                    .value = std::to_underlying(car.items.selector),
                    .distance = car.progress, .lateral = car.lateral, .attacker = car_index});
    return true;
}

void step_weapons_before_move(RaceSimulation& sim, const FireRequests& fire)
{
    for (Car& car : sim.field)
        if (car.items.cooldown > 0) --car.items.cooldown;
    for (int i = 0; i < cars; ++i)
        if (fire[i]) dispatch_weapon(sim, i);
    step_rival_weapon(sim);
}

void step_weapons_after_move(RaceSimulation& sim)
{
    for (MovingObject& object : sim.moving_objects)
        if (object.alive && object.spawn_grace_ticks > 0) --object.spawn_grace_ticks;
    for (Car& car : sim.field) car.items.tick_effects();
    step_quake(sim.weapons);
    plan_rival_weapon(sim);
    sim.weapons.hud_icon = weapon_icon(sim);
}

}  // namespace road
