#include "road_weapons.h"

#include <algorithm>
#include <array>

namespace road {
namespace {

constexpr std::array<WeaponSpec, 8> weapon_specs{{
    {.selector = WeaponSelector::rear_mine, .hud_icon = 9, .delivery = WeaponDelivery::rear_sliding_mine,
     .spawn_clearance = 40},
    {.selector = WeaponSelector::homing_missile, .hud_icon = 10, .delivery = WeaponDelivery::front_homing,
     .effect_sprite_offset = 4, .spawn_clearance = 15, .min_lock_gap = 0x30, .max_lock_gap = 0x320},
    {.selector = WeaponSelector::turbo_boost, .hud_icon = 11, .delivery = WeaponDelivery::self_boost,
     .duration_ticks = 450, .skip_at_rank_two = true},
    {.selector = WeaponSelector::reverse_mine, .hud_icon = 12, .delivery = WeaponDelivery::rear_wave_mine,
     .effect_sprite_offset = 9, .spawn_clearance = 18},
    {.selector = WeaponSelector::quake, .hud_icon = 13, .delivery = WeaponDelivery::global_quake,
     .duration_ticks = 120, .require_grounded = true},
    {.selector = WeaponSelector::shield, .hud_icon = 14, .delivery = WeaponDelivery::self_shield,
     .duration_ticks = 700},
    {.selector = WeaponSelector::mine_burst, .hud_icon = 15, .delivery = WeaponDelivery::rear_sliding_burst,
     .spawn_clearance = 40, .max_race_uses = 4},
    {.selector = WeaponSelector::clear_slot, .hud_icon = 16},
}};

constexpr std::array<WeaponHazardSpec, 3> hazard_specs{{
    {.param = WeaponHazardParam::sliding_mine, .action = HazardContactAction::shatter_and_recover,
     .shatter_event_flag = true},
    {.param = WeaponHazardParam::homing_projectile, .action = HazardContactAction::homing_threshold_recover},
    {.param = WeaponHazardParam::reverse_mine, .action = HazardContactAction::trigger_reverse_steer,
     .duration_ticks = 315},
}};

}  // namespace

const WeaponSpec* find_weapon_spec(WeaponSelector selector) noexcept
{
    const auto spec = std::ranges::find(weapon_specs, selector, &WeaponSpec::selector);
    return spec != weapon_specs.end() ? &*spec : nullptr;
}

const WeaponHazardSpec* find_weapon_hazard_spec(WeaponHazardParam param) noexcept
{
    const auto spec = std::ranges::find(hazard_specs, param, &WeaponHazardSpec::param);
    return spec != hazard_specs.end() ? &*spec : nullptr;
}

}  // namespace road
