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
constexpr std::array<uint8_t, 19> kFarCommands{{0, 3, 3, 3, 0, 0, 3, 0, 3, 0, 3, 3, 0, 0, 0, 3, 0, 0, 3}};
constexpr std::array<uint8_t, 19> kCloseCommands{{5, 3, 5, 3, 3, 5, 3, 5, 3, 5, 3, 5, 5, 3, 3, 5, 3, 3, 0}};

// ROAD.EXE LE 0x5ca70 course AI delay table.
constexpr std::array<int32_t, 20> kCourseDelay{{
    800, 600, 600, 600, 0,
    400, 200, 400, 800, 0,
    150, 250, 400, 200, 0,
    200, 200, 200, 200, 0,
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

void place_behind_car(RaceSimulation& sim, const Car& car, int16_t spread, bool stationary)
{
    if (sim.moving_objects.size() >= kMaxMovingPool)
        return;
    const int track_len = sim.track.length();
    const unsigned id = sim.track.effect_base() + (stationary ? 9u : 0u);
    const int16_t half = half_object_height(sim.track, id);
    const int dist = wrap_distance(int(std::floor(car.progress)) - 1, track_len);
    const int lat = int(std::floor(car.lateral)) + (spread >> 4);
    const int16_t h = car_relative_object_height(car, half, stationary ? 18 : 40);

    MovingObject obj{};
    obj.id = id;
    obj.lateral = lat;
    obj.height = h;
    obj.origin_height = h;
    obj.distance = dist;
    obj.alive = true;
    if (stationary) {
        obj.type = 5;
        obj.param = 0;
        obj.base_height = h;
        obj.wave_phase = 0;
    } else {
        obj.type = 3;
        obj.param = 0;
        obj.lateral_motion = int32_t(car.speed + 0x40000u);
        obj.half_height = half;
        obj.target_lateral = int16_t(lat + spread);
    }
    sim.moving_objects.push_back(obj);
}

void launch_front(RaceSimulation& sim, const Car& car)
{
    const int track_len = sim.track.length();
    const int origin = wrap_distance(int(std::floor(car.progress)) + 1, track_len);
    int nearest = 0x320;
    int target_idx = -1;
    for (int i = 0; i < cars; ++i) {
        const int d = wrap_distance(int(std::floor(sim.field[i].progress)), track_len);
        const int gap = wrap_distance(d - origin, track_len);
        if (gap >= 0x30 && gap <= nearest) {
            nearest = gap;
            target_idx = i;
        }
    }
    if (sim.moving_objects.size() >= kMaxMovingPool)
        return;

    const Car& target = target_idx >= 0 ? sim.field[target_idx] : car;
    const unsigned id = sim.track.effect_base() + 4;
    const int16_t half = half_object_height(sim.track, id);
    const int16_t h = car_relative_object_height(target, half, 15);
    const int even_gap = nearest & ~1;

    MovingObject obj{};
    obj.id = id;
    obj.lateral = int(std::floor(car.lateral));
    obj.height = h;
    obj.origin_height = h;
    obj.distance = wrap_distance(int(std::floor(car.progress)), track_len);
    obj.type = 4;
    obj.param = 0;
    obj.lateral_motion = int32_t(even_gap);
    obj.half_height = half;
    obj.target_lateral = int16_t(std::floor(target.lateral));
    obj.target_car = target_idx;
    obj.gap = even_gap;
    obj.alive = true;
    sim.moving_objects.push_back(obj);
}

void launch_burst(RaceSimulation& sim, const Car& car)
{
    if (sim.weapons.burst_uses >= 4)
        return;
    ++sim.weapons.burst_uses;
    for (int16_t spread : kBurstSpread) {
        if (sim.moving_objects.size() >= kMaxMovingPool)
            break;
        place_behind_car(sim, car, spread, false);
    }
}

}  // namespace

void init_weapons(RaceSimulation& sim)
{
    sim.weapons = WeaponState{};
    const unsigned idx = course_delay_index(sim.track.course_id);
    sim.weapons.ai_event_delay = kCourseDelay[idx] + int32_t(sim.track.rows.size()) - 10;
    for (Car& car : sim.field) {
        car.item_selector = -1;
        car.item_cooldown = 0;
        car.last_bonus = UINT32_MAX;
        car.boost_ticks = 0;
        car.reverse_ticks = 0;
        car.protection_ticks = 0;
    }
}

bool dispatch_weapon(RaceSimulation& sim, int car_index)
{
    Car& car = sim.field[car_index];
    if (car.item_cooldown > 0)
        return false;
    const int32_t selector = car.item_selector;
    if (selector < 0)
        return false;
    car.item_selector = -1;

    switch (selector) {
    case 0:
    case 3:
        place_behind_car(sim, car, 0, selector == 3);
        break;
    case 1:
        launch_front(sim, car);
        break;
    case 2:
        car.boost_ticks = int16_t(car.boost_ticks + 0x1c2);
        break;
    case 4:
        if (car.airborne() || sim.weapons.quake_owner >= 0) {
            car.item_selector = 4;
            return false;
        }
        sim.weapons.quake_owner = car_index;
        sim.weapons.quake_ticks = 0x78;
        break;
    case 5:
        car.protection_ticks = int16_t(car.protection_ticks + 0x2bc);
        break;
    case 6:
        launch_burst(sim, car);
        break;
    default:
        break;
    }

    if (car_index == sim.player) {
        RaceEvent ev{};
        ev.kind = RaceEventKind::weapon_use;
        ev.tick = sim.ticks;
        ev.value = selector;
        ev.distance = car.progress;
        ev.lateral = car.lateral;
        sim.events.push_back(ev);
    }
    return true;
}

bool try_pickup_bonus(RaceSimulation& sim, int car_index, uint32_t box_uid)
{
    if (car_index != sim.player)
        return false;
    Car& car = sim.field[car_index];
    if (car.last_bonus == box_uid || car.item_selector != -1)
        return false;

    car.item_cooldown = 0;
    car.last_bonus = box_uid;
    do {
        int32_t index = sim.weapons.bonus_index;
        if (index < 0)
            index = sim.ticks & 0xff;
        ++index;
        if (index >= int32_t(kBonusTable.size()))
            index = 0;
        sim.weapons.bonus_index = index;
        car.item_selector = int32_t(kBonusTable[size_t(index)]);
    } while (sim.rank == 2 && car.item_selector == 2);

    RaceEvent ev{};
    ev.kind = RaceEventKind::weapon_pickup;
    ev.tick = sim.ticks;
    ev.id = box_uid;
    ev.value = car.item_selector;
    ev.distance = car.progress;
    ev.lateral = car.lateral;
    sim.events.push_back(ev);
    return true;
}

void step_weapons_before_move(RaceSimulation& sim)
{
    for (Car& car : sim.field) {
        if (car.item_cooldown > 0)
            --car.item_cooldown;
    }
    if (sim.input & kFire)
        dispatch_weapon(sim, sim.player);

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
                sim.weapons.ai_event_command = int32_t(table[size_t(next)]);
                sim.weapons.ai_event_target = ahead_idx;
                sim.weapons.ai_event_timer = 35;
                sim.weapons.ai_event_pending = false;
                sim.weapons.ai_event_delay = kCourseDelay[course_delay_index(sim.track.course_id)];
                RaceEvent ev{};
                ev.kind = RaceEventKind::ai_weapon_warn;
                ev.tick = sim.ticks;
                ev.id = unsigned(ahead_idx);
                ev.value = sim.weapons.ai_event_command;
                ev.distance = player.progress;
                ev.lateral = player.lateral;
                sim.events.push_back(ev);
            }
        }
    }

    if (player.item_cooldown > 0) {
        sim.weapons.hud_icon = 8 + ((sim.ticks * 3 + int(std::floor(player.progress))) & 7);
    } else {
        sim.weapons.hud_icon = player.item_selector < 0 ? 8 : int(player.item_selector + 9);
    }
}

}  // namespace road
