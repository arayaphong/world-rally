#include "road_weapons.h"

#include <algorithm>
#include <array>
#include <cstdlib>
#include <utility>

namespace road {
namespace {

// ROAD.EXE LE 0x5c574 (gap >= 256) and LE 0x5c587 (gap < 256) AI commands.
constexpr auto rear = WeaponSelector::rear_mine;
constexpr auto reverse = WeaponSelector::reverse_mine;
constexpr auto shield = WeaponSelector::shield;

constexpr std::array<WeaponSelector, 19> far_commands{{
    rear, reverse, reverse, reverse, rear, rear, reverse, rear, reverse, rear,
    reverse, reverse, rear, rear, rear, reverse, rear, rear, reverse,
}};
constexpr std::array<WeaponSelector, 19> close_commands{{
    shield, reverse, shield, reverse, reverse, shield, reverse, shield, reverse, shield,
    reverse, shield, shield, reverse, reverse, shield, reverse, reverse, rear,
}};

constexpr double nearest_rival = 128, close_rival = 256, farthest_rival = 640;
constexpr int warning_ticks = 35;

}  // namespace

void plan_rival_weapon(RaceSimulation& sim)
{
    RivalWeapon& plan = sim.weapons.ai;
    const Car& player = sim.field[sim.player];
    const int row = row_of(player.progress);
    if (plan.last_player_row >= 0) plan.delay -= std::abs(row - plan.last_player_row);
    plan.last_player_row = row;
    if (plan.delay <= 0) plan.pending = true;
    if (!plan.pending || sim.race.finished() || sim.race.player_rank <= 1) return;

    const auto order = running_order(sim.field);
    const std::size_t place = place_in(order, sim.player);
    if (place == 0) return;
    const int rival = order[place - 1];
    const double gap = sim.field[rival].progress - player.progress;
    if (sim.field[rival].controls.is_human() || gap < nearest_rival || gap > farthest_rival) return;

    const auto& commands = gap < close_rival ? close_commands : far_commands;
    plan.index = ((plan.index < 0 ? sim.race.ticks & 15 : plan.index) + 1) % static_cast<int>(commands.size());
    plan.command = commands[static_cast<std::size_t>(plan.index)];
    plan.target = rival;
    plan.timer = warning_ticks;
    plan.pending = false;
    plan.delay = sim.track.ai.weapon_delay;
    sim.report({.kind = RaceEventKind::ai_weapon_warn, .id = static_cast<unsigned>(rival),
                .value = std::to_underlying(plan.command),
                .distance = player.progress, .lateral = player.lateral, .attacker = rival});
}

void step_rival_weapon(RaceSimulation& sim)
{
    RivalWeapon& plan = sim.weapons.ai;
    if (plan.timer < 0 || --plan.timer >= 0 || plan.target < 0) return;
    const int rival = std::exchange(plan.target, -1);
    // The driver may have changed during the warning interval.
    if (sim.field[rival].controls.is_human()) return;
    sim.field[rival].items.selector = plan.command;
    dispatch_weapon(sim, rival);
}

}  // namespace road
