#include "road_weapons.h"
#include "road_sim_physics.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <limits>
#include <numeric>

namespace road {
namespace {

constexpr size_t kMaxMovingPool = 256;

// ROAD.EXE LE 0x4cea6 (256-entry bonus selector wheel).
constexpr std::array<uint8_t, 256> kBonusTable{{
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

// ROAD.EXE LE 0x52f13 spread offsets for selector 6 burst.
constexpr std::array<int16_t, 7> kBurstSpread{{300, -300, 200, -200, 100, -100, 0}};

// ROAD.EXE LE 0x5c574 (gap >= 256) and LE 0x5c587 (gap < 256) AI commands.
constexpr auto kRear = WeaponSelector::rear_mine;
constexpr auto kReverse = WeaponSelector::reverse_mine;
constexpr auto kShield = WeaponSelector::shield;

constexpr std::array<WeaponSelector, 19> kFarCommands{{
    kRear, kReverse, kReverse, kReverse, kRear, kRear, kReverse, kRear, kReverse, kRear,
    kReverse, kReverse, kRear, kRear, kRear, kReverse, kRear, kRear, kReverse,
}};
constexpr std::array<WeaponSelector, 19> kCloseCommands{{
    kShield, kReverse, kShield, kReverse, kReverse, kShield, kReverse, kShield, kReverse, kShield,
    kReverse, kShield, kShield, kReverse, kReverse, kShield, kReverse, kReverse, kRear,
}};

// ROAD.EXE LE 0x5ca70 course AI delay table.
constexpr std::array<int32_t, 20> kCourseDelay{{
    800, 600, 600, 600, 0,
    400, 200, 400, 800, 0,
    150, 250, 400, 200, 0,
    200, 200, 200, 200, 0,
}};

constexpr std::array<WeaponSpec, 8> kWeaponSpecs{{
    {WeaponSelector::rear_mine,      "rear_mine",      9,  WeaponDelivery::rear_sliding_mine,  0, 40, kDefaultSpawnGraceTicks, 0,     0, 0,    0,     false, false},
    {WeaponSelector::homing_missile, "homing_missile", 10, WeaponDelivery::front_homing,       4, 15, kDefaultSpawnGraceTicks, 0,     0, 0x30, 0x320, false, false},
    {WeaponSelector::turbo_boost,    "turbo_boost",    11, WeaponDelivery::self_boost,         0, 0,  0,                       0x1c2, 0, 0,    0,     true,  false},
    {WeaponSelector::reverse_mine,   "reverse_mine",   12, WeaponDelivery::rear_wave_mine,     9, 18, kDefaultSpawnGraceTicks, 0,     0, 0,    0,     false, false},
    {WeaponSelector::quake,          "quake",          13, WeaponDelivery::global_quake,       0, 0,  0,                       0x78,  0, 0,    0,     false, true},
    {WeaponSelector::shield,         "shield",         14, WeaponDelivery::self_shield,        0, 0,  0,                       0x2bc, 0, 0,    0,     false, false},
    {WeaponSelector::mine_burst,     "mine_burst",     15, WeaponDelivery::rear_sliding_burst, 0, 40, kDefaultSpawnGraceTicks, 0,     4, 0,    0,     false, false},
    {WeaponSelector::clear_slot,     "clear_slot",     16, WeaponDelivery::none,               0, 0,  0,                       0,     0, 0,    0,     false, false},
}};

constexpr std::array<WeaponHazardSpec, 3> kWeaponHazardSpecs{{
    {WeaponHazardParam::sliding_mine,      HazardContactAction::shatter_and_recover,      0,     true},
    {WeaponHazardParam::homing_projectile, HazardContactAction::homing_threshold_recover, 0,     false},
    {WeaponHazardParam::reverse_mine,      HazardContactAction::trigger_reverse_steer,    0x13b, false},
}};

int wrap_distance(int d, int track_len)
{
    if (track_len <= 0) return d;
    return (d % track_len + track_len) % track_len;
}

unsigned course_delay_index(uint32_t course_id)
{
    const uint32_t zero_based = std::clamp<uint32_t>(course_id, 1, 16) - 1;
    return (zero_based / 4u) * 5u + (zero_based % 4u);
}

int16_t half_object_height(const TrackData& track, unsigned id)
{
    if (id < track.object_descriptors.size())
        return int16_t(track.object_descriptors[id].sprite_height >> 1);
    return 8;
}

int16_t car_relative_object_height(const Car& car, int16_t half, int clearance)
{
    const int32_t rel_fp = car.ground_height - car.effective_height();
    return int16_t((rel_fp >> 16) - int(half) - clearance);
}

void place_behind_car(RaceSimulation& sim, int car_index, const WeaponSpec& spec, int16_t spread)
{
    if (sim.moving_objects.size() >= kMaxMovingPool)
        return;
    const Car& car = sim.field[car_index];
    const int track_len = sim.track.length();
    const unsigned id = sim.track.effect_base() + spec.effect_sprite_offset;
    const int16_t half = half_object_height(sim.track, id);
    const int dist = wrap_distance(int(std::floor(car.progress)) - 1, track_len);
    const int lat = int(std::floor(car.lateral)) + (spread >> 4);
    const int16_t h = car_relative_object_height(car, half, spec.spawn_clearance);

    MovingObject obj{};
    obj.id = id;
    obj.lateral = lat;
    obj.height = h;
    obj.distance = dist;
    obj.owner_car = static_cast<int8_t>(car_index);
    obj.spawn_grace_ticks = spec.spawn_grace_ticks;
    obj.alive = true;
    if (spec.delivery == WeaponDelivery::rear_wave_mine) {
        obj.state = WaveMine{h, 0, false};
    } else {
        obj.state = SlidingHazard{int32_t(car.speed + 0x40000u), half, int16_t(lat + spread)};
    }
    sim.moving_objects.push_back(obj);
}

void launch_front(RaceSimulation& sim, int car_index, const WeaponSpec& spec)
{
    const Car& car = sim.field[car_index];
    const int track_len = sim.track.length();
    const int origin = wrap_distance(int(std::floor(car.progress)) + 1, track_len);
    int nearest = spec.max_lock_gap;
    int target_idx = -1;
    for (int i = 0; i < cars; ++i) {
        if (i == car_index)
            continue;
        const int d = wrap_distance(int(std::floor(sim.field[i].progress)), track_len);
        const int gap = wrap_distance(d - origin, track_len);
        if (gap >= spec.min_lock_gap && gap <= nearest) {
            nearest = gap;
            target_idx = i;
        }
    }
    if (sim.moving_objects.size() >= kMaxMovingPool)
        return;

    const Car& target = target_idx >= 0 ? sim.field[target_idx] : car;
    const unsigned id = sim.track.effect_base() + spec.effect_sprite_offset;
    const int16_t half = half_object_height(sim.track, id);
    const int16_t h = car_relative_object_height(target, half, spec.spawn_clearance);
    const int even_gap = nearest & ~1;

    MovingObject obj{};
    obj.id = id;
    obj.lateral = int(std::floor(car.lateral));
    obj.height = h;
    obj.distance = wrap_distance(int(std::floor(car.progress)), track_len);
    obj.owner_car = static_cast<int8_t>(car_index);
    obj.spawn_grace_ticks = spec.spawn_grace_ticks;
    obj.state = HomingProjectile{int32_t(even_gap), even_gap, h, target_idx};
    obj.alive = true;
    sim.moving_objects.push_back(obj);
}

int car_rank(const RaceSimulation& sim, int car_index)
{
    const Car& car = sim.field[car_index];
    if (car.finish_rank >= 0)
        return car.finish_rank + 1;
    int rank = 1;
    for (int i = 0; i < cars; ++i) {
        if (i != car_index && sim.field[i].progress > car.progress)
            ++rank;
    }
    return rank;
}

void launch_burst(RaceSimulation& sim, int car_index, const WeaponSpec& spec)
{
    if (spec.max_race_uses > 0 && sim.weapons.burst_uses >= spec.max_race_uses)
        return;
    ++sim.weapons.burst_uses;
    for (int16_t spread : kBurstSpread) {
        if (sim.moving_objects.size() >= kMaxMovingPool)
            break;
        place_behind_car(sim, car_index, spec, spread);
    }
}

}  // namespace

const WeaponSpec* find_weapon_spec(WeaponSelector selector) noexcept
{
    const int idx = static_cast<int>(selector);
    if (idx < 0 || idx >= static_cast<int>(kWeaponSpecs.size()))
        return nullptr;
    return &kWeaponSpecs[static_cast<size_t>(idx)];
}

const WeaponHazardSpec* find_weapon_hazard_spec(WeaponHazardParam param) noexcept
{
    for (const auto& spec : kWeaponHazardSpecs) {
        if (spec.param == param)
            return &spec;
    }
    return nullptr;
}

void init_weapons(RaceSimulation& sim)
{
    sim.weapons = WeaponState{};
    const unsigned idx = course_delay_index(sim.track.course_id);
    sim.weapons.ai_event_delay = kCourseDelay[idx] + int32_t(sim.track.rows.size()) - 10;
    for (Car& car : sim.field) {
        car.item_selector = WeaponSelector::none;
        car.item_cooldown = 0;
        car.last_bonus = UINT32_MAX;
        car.boost_ticks = 0;
        car.reverse_ticks = 0;
        car.protection_ticks = 0;
        car.last_attacker = -1;
        car.weapon_hits_dealt = 0;
        car.weapon_hits_taken = 0;
    }
}

bool dispatch_weapon(RaceSimulation& sim, int car_index)
{
    Car& car = sim.field[car_index];
    if (car.item_cooldown > 0)
        return false;
    const WeaponSelector selector = car.item_selector;
    if (static_cast<int8_t>(selector) < 0)
        return false;
    const WeaponSpec* spec = find_weapon_spec(selector);
    if (spec) {
        if ((spec->require_grounded && car.airborne()) ||
            (spec->delivery == WeaponDelivery::global_quake && sim.weapons.quake_owner >= 0)) {
            return false;
        }
    }
    car.item_selector = WeaponSelector::none;

    if (spec) {
        switch (spec->delivery) {
        case WeaponDelivery::rear_sliding_mine:
        case WeaponDelivery::rear_wave_mine:
            place_behind_car(sim, car_index, *spec, 0);
            break;
        case WeaponDelivery::front_homing:
            launch_front(sim, car_index, *spec);
            break;
        case WeaponDelivery::self_boost:
            car.boost_ticks = int16_t(car.boost_ticks + spec->duration_ticks);
            break;
        case WeaponDelivery::self_shield:
            car.protection_ticks = int16_t(car.protection_ticks + spec->duration_ticks);
            break;
        case WeaponDelivery::global_quake:
            sim.weapons.quake_owner = car_index;
            sim.weapons.quake_ticks = spec->duration_ticks;
            for (int j = 0; j < cars; ++j) {
                if (j == car_index)
                    continue;
                Car& rival = sim.field[j];
                if (!rival.airborne() && !rival.recovering()) {
                    rival.last_attacker = static_cast<int8_t>(car_index);
                    ++rival.weapon_hits_taken;
                    ++car.weapon_hits_dealt;
                }
            }
            break;
        case WeaponDelivery::rear_sliding_burst:
            launch_burst(sim, car_index, *spec);
            break;
        case WeaponDelivery::none:
            break;
        }
    }

    RaceEvent ev{};
    ev.kind = RaceEventKind::weapon_use;
    ev.tick = sim.ticks;
    ev.value = static_cast<int32_t>(selector);
    ev.attacker = static_cast<int8_t>(car_index);
    ev.distance = car.progress;
    ev.lateral = car.lateral;
    sim.events.push_back(ev);
    return true;
}

bool try_pickup_bonus(RaceSimulation& sim, int car_index, uint32_t box_uid)
{
    if (car_index < 0 || car_index >= cars)
        return false;
    Car& car = sim.field[car_index];
    if (car.last_bonus == box_uid || car.item_selector != WeaponSelector::none)
        return false;

    const bool human = sim.is_human_car(car_index);
    car.item_cooldown = human ? 0 : 24;
    car.last_bonus = box_uid;
    const int rank = (car_index == sim.player && sim.ticks == 0) ? sim.rank : car_rank(sim, car_index);
    const WeaponSpec* spec = nullptr;
    do {
        int32_t index = sim.weapons.bonus_index;
        if (index < 0)
            index = sim.ticks & 0xff;
        ++index;
        if (index >= int32_t(kBonusTable.size()))
            index = 0;
        sim.weapons.bonus_index = index;
        car.item_selector = static_cast<WeaponSelector>(kBonusTable[size_t(index)]);
        spec = find_weapon_spec(car.item_selector);
    } while (rank == 2 && spec && spec->skip_at_rank_two);

    if (car_index == sim.player) {
        RaceEvent ev{};
        ev.kind = RaceEventKind::weapon_pickup;
        ev.tick = sim.ticks;
        ev.id = box_uid;
        ev.value = static_cast<int32_t>(car.item_selector);
        ev.attacker = static_cast<int8_t>(car_index);
        ev.distance = car.progress;
        ev.lateral = car.lateral;
        sim.events.push_back(ev);
    }
    return true;
}

void step_weapons_before_move(RaceSimulation& sim)
{
    for (Car& car : sim.field) {
        if (car.item_cooldown > 0)
            --car.item_cooldown;
    }
    for (int i = 0; i < cars; ++i) {
        const uint32_t buttons = sim.is_human_car(i) ? sim.human_buttons(i) : sim.field[i].controller_input;
        if (buttons & kFire)
            dispatch_weapon(sim, i);
    }

    if (sim.weapons.ai_event_timer >= 0) {
        --sim.weapons.ai_event_timer;
        if (sim.weapons.ai_event_timer < 0 && sim.weapons.ai_event_target >= 0) {
            const int target = sim.weapons.ai_event_target;
            sim.field[target].item_selector = sim.weapons.ai_event_command;
            dispatch_weapon(sim, target);
            sim.weapons.ai_event_target = -1;
        }
    }
}

void step_weapons_after_move(RaceSimulation& sim)
{
    for (MovingObject& obj : sim.moving_objects) {
        if (obj.alive && obj.spawn_grace_ticks > 0)
            --obj.spawn_grace_ticks;
    }
    for (Car& car : sim.field) {
        if (car.boost_ticks > 0) --car.boost_ticks;
        if (car.reverse_ticks > 0) --car.reverse_ticks;
        if (car.protection_ticks > 0) --car.protection_ticks;
    }
    if (sim.weapons.quake_owner >= 0) {
        --sim.weapons.quake_ticks;
        if (sim.weapons.quake_ticks <= 0) {
            sim.weapons.quake_ticks = 0;
            sim.weapons.quake_owner = -1;
        }
    }

    const Car& player = sim.field[sim.player];
    const int player_row = int(std::floor(player.progress / section));
    if (sim.weapons.last_player_row >= 0 && player_row != sim.weapons.last_player_row)
        sim.weapons.ai_event_delay -= std::max(1, std::abs(player_row - sim.weapons.last_player_row));
    sim.weapons.last_player_row = player_row;

    if (sim.weapons.ai_event_delay <= 0)
        sim.weapons.ai_event_pending = true;

    if (sim.weapons.ai_event_pending && !sim.finished && sim.rank > 1) {
        std::array<int, cars> order{};
        std::iota(order.begin(), order.end(), 0);
        std::sort(order.begin(), order.end(), [&](int a, int b) {
            return sim.field[a].progress > sim.field[b].progress;
        });
        size_t pos = 0;
        while (pos < order.size() && order[pos] != sim.player)
            ++pos;
        if (pos > 0) {
            const int ahead_idx = order[pos - 1];
            const double gap = sim.field[ahead_idx].progress - player.progress;
            if (gap >= 128.0 && gap <= 640.0) {
                int32_t next = sim.weapons.ai_event_index < 0
                                   ? (sim.ticks & 15)
                                   : sim.weapons.ai_event_index;
                if (++next >= 19) next = 0;
                sim.weapons.ai_event_index = next;
                const auto& table = gap < 256.0 ? kCloseCommands : kFarCommands;
                sim.weapons.ai_event_command = table[size_t(next)];
                sim.weapons.ai_event_target = ahead_idx;
                sim.weapons.ai_event_timer = 35;
                sim.weapons.ai_event_pending = false;
                sim.weapons.ai_event_delay = kCourseDelay[course_delay_index(sim.track.course_id)];
                RaceEvent ev{};
                ev.kind = RaceEventKind::ai_weapon_warn;
                ev.tick = sim.ticks;
                ev.id = unsigned(ahead_idx);
                ev.value = static_cast<int32_t>(sim.weapons.ai_event_command);
                ev.attacker = static_cast<int8_t>(ahead_idx);
                ev.distance = player.progress;
                ev.lateral = player.lateral;
                sim.events.push_back(ev);
            }
        }
    }

    if (player.item_cooldown > 0) {
        sim.weapons.hud_icon = 8 + ((sim.ticks * 3 + int(std::floor(player.progress))) & 7);
    } else {
        const WeaponSpec* spec = find_weapon_spec(player.item_selector);
        sim.weapons.hud_icon = spec ? spec->hud_icon : 8;
    }
}

}  // namespace road
