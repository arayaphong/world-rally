#include "require.h"
#include "road_weapons.h"

int main()
{
    require(road::find_weapon_spec(road::WeaponSelector::none) == nullptr, "none has no WeaponSpec");
    for (int s = 0; s <= 7; ++s) {
        const auto sel = static_cast<road::WeaponSelector>(s);
        const road::WeaponSpec* spec = road::find_weapon_spec(sel);
        require(spec != nullptr, "missing WeaponSpec for selector " + std::to_string(s));
        require(spec->selector == sel, "WeaponSpec selector mismatch");
        require(spec->hud_icon == 9 + s, "WeaponSpec HUD icon mismatch");
    }
    require(road::find_weapon_spec(road::WeaponSelector::turbo_boost)->skip_at_rank_two,
            "turbo_boost must skip at rank 2");
    require(road::find_weapon_spec(road::WeaponSelector::quake)->require_grounded,
            "quake must require grounded car");
    require(road::find_weapon_spec(road::WeaponSelector::mine_burst)->max_race_uses == 4,
            "mine_burst must cap at 4 uses");
    require(road::find_weapon_hazard_spec(road::WeaponHazardParam::sliding_mine)->action ==
                road::HazardContactAction::shatter_and_recover,
            "sliding_mine action mismatch");
    require(road::find_weapon_hazard_spec(road::WeaponHazardParam::homing_projectile)->action ==
                road::HazardContactAction::homing_threshold_recover,
            "homing_projectile action mismatch");
    require(road::find_weapon_hazard_spec(road::WeaponHazardParam::reverse_mine)->action ==
                road::HazardContactAction::trigger_reverse_steer,
            "reverse_mine action mismatch");
}
