#pragma once
#include "road.h"
#include "road_controller.h"
#include <cstddef>
#include <cstdint>

namespace road {

enum class WeaponDelivery : uint8_t {
    none = 0,
    rear_sliding_mine,
    rear_wave_mine,
    front_homing,
    self_boost,
    self_shield,
    global_quake,
    rear_sliding_burst,
};

enum class HazardContactAction : uint8_t {
    none = 0,
    shatter_and_recover,
    homing_threshold_recover,
    trigger_reverse_steer,
};

constexpr int no_weapon_icon = 8;

struct WeaponSpec {
    WeaponSelector selector{WeaponSelector::none};
    int hud_icon{no_weapon_icon};
    WeaponDelivery delivery{WeaponDelivery::none};
    unsigned effect_sprite_offset{};
    int spawn_clearance{}; // above the ground
    int duration_ticks{};
    int max_race_uses{};
    int min_lock_gap{}, max_lock_gap{};
    bool skip_at_rank_two{};
    bool require_grounded{};
};

struct WeaponHazardSpec {
    WeaponHazardParam param{WeaponHazardParam::sliding_mine};
    HazardContactAction action{HazardContactAction::none};
    int duration_ticks{};
    bool shatter_event_flag{false};
};

// Each bonus box of the course has its own number.
constexpr uint32_t bonus_box_id(int row, std::size_t index)
{
    return static_cast<uint32_t>(row) << 16 | static_cast<uint32_t>(index);
}

constexpr int spawn_grace_ticks = 12;

const WeaponSpec* find_weapon_spec(WeaponSelector selector) noexcept;
const WeaponHazardSpec* find_weapon_hazard_spec(WeaponHazardParam param) noexcept;

void init_weapons(RaceSimulation& sim);
void record_weapon_hit(CarField& field, int attacker, int victim);
// Use the weapon of a car. It is false when the car has none, or has to wait.
bool dispatch_weapon(RaceSimulation& sim, int car_index);
bool try_pickup_bonus(RaceSimulation& sim, int car_index, uint32_t box_uid);
// Warn of the next weapon of the rival ahead of the player, and fire it when its time has come.
void plan_rival_weapon(RaceSimulation& sim);
void step_rival_weapon(RaceSimulation& sim);
void step_weapons_before_move(RaceSimulation& sim, const FireRequests& fire);
void step_weapons_after_move(RaceSimulation& sim);

}  // namespace road
