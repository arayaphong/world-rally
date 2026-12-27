// The limits of the weapons and of the objects that move: distances, times, and the room for objects.
#include "require.h"
#include "road_moving.h"
#include "road_weapons.h"

#include <algorithm>
#include <tuple>
#include <utility>
#include <variant>

namespace {

using road::WeaponSelector;

constexpr int player = 0, rival = 1;

// A flat course with ten types of objects. The cars stand 2000 units and more ahead of the player's car.
struct Race : road::RaceSimulation {
    Race()
    {
        track.rows.resize(100);
        track.object_descriptors.resize(10);
        for (auto& type : track.object_descriptors) type.sprite_height = 30;
        track.ai.weapon_delay = 50;
        for (int i = 0; i < road::cars; ++i) {
            field[i].id = i;
            field[i].progress = i ? 2600 + 100 * i : 640;
        }
        race.player_rank = 8;
        race.ticks = 1;
        init_weapons();
        weapons.ai.delay = 1000;
    }
    bool use(int car, WeaponSelector weapon)
    {
        events.clear();
        field[car].items.selector = weapon;
        return road::dispatch_weapon(*this, car);
    }
    void add(int count) { moving_objects.resize(moving_objects.size() + static_cast<std::size_t>(count)); }
    road::MovingObject& put(road::MovingObjectState state)
    {
        moving_objects = {{.distance = 640, .owner_car = 3, .state = state}};
        return moving_objects.front();
    }
    // The number of ticks until no object is left.
    int run_out()
    {
        for (int tick = 1; tick < 1000; ++tick) {
            road::step_moving_objects(*this);
            if (moving_objects.empty()) return tick;
        }
        return -1;
    }
};

void test_bonus_wheel()
{
    // The wheel goes on from its last place, or starts at the clock, and the last place is before the first.
    for (const auto& [place, ticks, next, weapon] :
         {std::tuple{15, 1, 16, WeaponSelector::turbo_boost}, {254, 1, 255, WeaponSelector::homing_missile},
          {255, 1, 0, WeaponSelector::homing_missile}, {-1, 15, 16, WeaponSelector::turbo_boost},
          {-1, 0x1ff, 0, WeaponSelector::homing_missile}}) {
        Race race;
        race.weapons.bonus_index = place;
        race.race.ticks = ticks;
        require(road::try_pickup_bonus(race, player, 7), "pick up");
        require(race.weapons.bonus_index == next && race.field[player].items.selector == weapon,
                "next on the wheel");
        require(race.field[player].items.cooldown == 24 && race.events.size() == 1, "a rival waits before it fires");
    }
    // The second car never gets a boost, and the wheel turns past it.
    Race race;
    race.field[rival].progress = 3250;
    race.weapons.bonus_index = 15;
    require(road::try_pickup_bonus(race, rival, 7), "pick up");
    require(race.weapons.bonus_index == 18 && race.field[rival].items.selector == WeaponSelector::homing_missile &&
            race.events.empty(), "no boost for the second car");
    require(!road::try_pickup_bonus(race, rival, 8), "a car holds one weapon");
    race.field[rival].items.selector = WeaponSelector::none;
    require(!road::try_pickup_bonus(race, rival, 7) && road::try_pickup_bonus(race, rival, 8), "not the same box again");
}

void test_mines()
{
    Race race;
    race.field[player].lateral = 100.5;
    race.field[player].speed = 0x50000;
    require(race.use(player, WeaponSelector::rear_mine) && race.moving_objects.size() == 1, "a mine");
    const auto& mine = race.moving_objects[0];
    const auto& state = std::get<road::SlidingHazard>(mine.state);
    require(mine.id == 0 && mine.distance == 639 && mine.lateral == 100 && mine.height == -15 - 40,
            "place of a mine");
    require(mine.owner_car == player && mine.spawn_grace_ticks == 12, "owner of a mine");
    require(state.vertical_speed == 0x90000 && state.half_height == 15 && state.target_lateral == 100,
            "speed of a mine");
    require(race.events.size() == 1 && race.field[player].items.selector == WeaponSelector::none, "event of a weapon");

    require(race.use(player, WeaponSelector::reverse_mine), "a reverse mine");
    const auto& wave = race.moving_objects[1];
    require(wave.id == 9 && wave.height == -15 - 18 && std::get<road::WaveMine>(wave.state).base_height == -33,
            "wave");

    // Four bursts in a race. The fifth is used up with no effect.
    for (int i = 1; i <= 5; ++i) {
        race.moving_objects.clear();
        require(race.use(player, WeaponSelector::mine_burst) && race.moving_objects.size() == (i < 5 ? 7 : 0),
                "bursts");
        if (i == 1)
            require(race.moving_objects[0].lateral == 118 && race.moving_objects[1].lateral == 100 - 19 &&
                    std::get<road::SlidingHazard>(race.moving_objects[0].state).target_lateral == 418, "spread");
    }
    race.weapons.burst_uses = 0;
    race.add(253);
    require(race.use(player, WeaponSelector::mine_burst) && race.moving_objects.size() == 256,
            "no more than 256 objects");
    require(race.use(player, WeaponSelector::rear_mine) && race.moving_objects.size() == 256, "no room for a mine");
    require(race.use(player, WeaponSelector::homing_missile) && race.moving_objects.size() == 256, "or a missile");
    race.field[player].items.cooldown = 1;
    require(!race.use(player, WeaponSelector::rear_mine) &&
            race.field[player].items.selector == WeaponSelector::rear_mine, "a weapon waits");
}

void test_missile_lock()
{
    // The gap to the target counts from one unit ahead of the car.
    for (const auto& [ahead, target] : {std::pair{0x30, -1}, {0x31, rival}, {0x321, rival}, {0x322, -1}}) {
        Race race;
        race.field[rival].progress = 640 + ahead;
        race.field[rival].height.ground = -20 * 0x10000;
        require(race.use(player, WeaponSelector::homing_missile), "a missile");
        const auto& missile = race.moving_objects.at(0);
        const auto& state = std::get<road::HomingProjectile>(missile.state);
        require(state.target_car == target && missile.distance == 640 && missile.id == 4, "target");
        require(state.gap == (target < 0 ? 0x320 : (ahead - 1) & ~1) && state.initial_gap == state.gap, "gap");
        require(missile.height == (target < 0 ? -30 : -50) && state.origin_height == missile.height, "height");
    }
    // The last of two cars at the same distance.
    Race race;
    race.field[2].progress = race.field[5].progress = 840;
    race.use(player, WeaponSelector::homing_missile);
    require(std::get<road::HomingProjectile>(race.moving_objects.at(0).state).target_car == 5, "the last one");
}

void test_effects_on_cars()
{
    Race race;
    auto& items = race.field[player].items;
    race.use(player, WeaponSelector::turbo_boost);
    race.use(player, WeaponSelector::turbo_boost);
    race.use(player, WeaponSelector::shield);
    require(items.boost_ticks == 900 && items.protection_ticks == 700, "boost and shield");

    race.field[2].height.flags = road::HeightFlag::ascending;
    race.field[3].height.flags = road::HeightFlag::recover;
    require(!race.use(2, WeaponSelector::quake) && race.use(player, WeaponSelector::quake), "a quake from the ground");
    for (int i = 0; i < road::cars; ++i)
        require(race.field[i].items.hits_taken == (i == player || i == 2 || i == 3 ? 0 : 1), "who feels the quake");
    require(items.hits_dealt == 5 && !race.use(rival, WeaponSelector::quake), "one quake at a time");
    for (int tick = 1; tick <= 120; ++tick) {
        require(race.weapons.quake_owner == player, "a quake lasts 120 ticks");
        road::step_weapons_after_move(race);
    }
    require(race.weapons.quake_owner == -1 && items.boost_ticks == 780, "the quake is over");
}

void test_rivals_queue()
{
    struct Case { double gap; bool warned; WeaponSelector weapon; };
    for (const auto& [gap, warned, weapon] :
         {Case{127.5, false, {}}, {128, true, WeaponSelector::reverse_mine}, {255.5, true, WeaponSelector::reverse_mine},
          {256, true, WeaponSelector::rear_mine}, {640, true, WeaponSelector::rear_mine}, {640.5, false, {}}}) {
        Race race;
        race.field[rival].progress = 640 + gap;
        race.weapons.ai.delay = 0;
        // The second place of the table for a small gap, and the first one, after the last, for a large gap.
        race.weapons.ai.index = gap < 256 ? 0 : 18;
        road::step_weapons_after_move(race);
        require((race.weapons.ai.target == rival) == warned && race.events.size() == warned,
                "distance to the car ahead");
        if (!warned) continue;
        require(race.weapons.ai.command == weapon && race.weapons.ai.delay == 50, "command");
        for (int tick = 1; tick <= 36; ++tick) {
            require(race.moving_objects.empty(), "35 ticks after the warning");
            road::step_weapons_before_move(race, {});
        }
        require(race.moving_objects.size() == 1 && race.moving_objects[0].owner_car == rival, "the rival fires");
    }
    // The delay goes down with each row that the player passes, or goes back over, and by the number of rows.
    Race race;
    road::step_weapons_after_move(race);
    require(race.weapons.ai.delay == 1000, "the first row does not count");
    for (const auto& [progress, delay] : {std::pair{703.9, 1000}, {704., 999}, {832., 997}, {831., 996}}) {
        race.field[player].progress = progress;
        road::step_weapons_after_move(race);
        require(race.weapons.ai.delay == delay, "rows of the player");
    }
    // The first command follows the clock.
    Race start;
    start.field[rival].progress = 900;
    start.weapons.ai.delay = 0;
    start.race.ticks = 0x1f;
    road::step_weapons_after_move(start);
    require(start.weapons.ai.index == 16, "place in the table at the start");
    // The first car has nobody ahead, and a car with a driver gets no command.
    for (const bool first : {true, false}) {
        Race other;
        other.field[rival].progress = 900;
        other.weapons.ai.delay = 0;
        if (first) other.race.player_rank = 1;
        else other.field[rival].controls.assign(road::ControllerKind::human);
        road::step_weapons_after_move(other);
        require(other.weapons.ai.target == -1 && other.events.empty(), "no warning");
    }
}

void test_icon()
{
    Race race;
    race.field[player].items.selector = WeaponSelector::shield;
    road::step_weapons_after_move(race);
    require(race.weapons.hud_icon == 14, "icon of the weapon");
    race.field[player].items.selector = WeaponSelector::none;
    road::step_weapons_after_move(race);
    require(race.weapons.hud_icon == 8, "no weapon");
    race.field[player].items.cooldown = 1;
    road::step_weapons_after_move(race);
    require(race.weapons.hud_icon == 8 + ((3 + 640) & 7), "the icons turn while the weapon waits");
}

void test_drifting()
{
    Race race;
    race.put(road::DriftingProp{.lateral_motion = -0x30000, .forward_motion = 0x7fff});
    road::step_moving_objects(race);
    require(std::holds_alternative<road::IdleProp>(race.moving_objects[0].state) &&
            race.moving_objects[0].lateral == -1 && race.moving_objects[0].distance == 640, "the last push");
    race.put(road::DriftingProp{.lateral_motion = 0x600000, .forward_motion = 0x4000000}).distance = 6399;
    road::step_moving_objects(race);
    const auto& state = std::get<road::DriftingProp>(race.moving_objects[0].state);
    require(race.moving_objects[0].lateral == 3 && race.moving_objects[0].distance == 31, "across the start line");
    require(state.lateral_motion == 0x5d0000 && state.forward_motion == 0x3e00000, "drag");
}

void test_breaking()
{
    // Pattern 0 has eight parts and pattern 2 has one.
    for (const auto& [pattern, others, parts] : {std::tuple{0, 0, 8}, {2, 0, 1}, {4, 0, 8}, {0, 250, 6}}) {
        Race race;
        race.put(road::ShatterPending{.pattern = static_cast<std::uint8_t>(pattern), .impact_speed = 0x40000}).id = 7;
        race.add(others);
        road::step_moving_objects(race);
        require(race.moving_objects.size() == static_cast<std::size_t>(others + parts), "parts");
        const auto& part = race.moving_objects[0];
        require(part.id == 8 && part.owner_car == 3 && part.lateral == (pattern == 2 ? -2 : -60) && part.height == -5,
                "the first part");
        if (parts == 8) require(race.moving_objects[4].id == 9, "no part has a number beyond the last type");
        std::erase_if(race.moving_objects, [](const auto& object) { return object.id == 0; });
        require(race.run_out() > 1, "parts go away");
    }
}

void test_parts()
{
    Race race;
    race.put(road::ShatterPending{.pattern = 0, .impact_speed = 0x40000});
    road::step_moving_objects(race);
    // Each part has its own way.
    struct Case { std::size_t part; int lateral, forward, span; };
    for (const auto& [part, lateral, forward, span] :
         {Case{0, -0xfc0000, 0x3c0000, 63}, {1, 0xe10000, 0x3c0000, 74}, {3, 0x770000, 0xa00000, 96}}) {
        const auto& state = std::get<road::Fragment>(race.moving_objects[part].state);
        require(state.lateral_motion == lateral && state.forward_motion == forward && state.arc_span == span &&
                state.bounces_left == 4, "a part");
    }
    // One part from the moment when it flies off to the moment when it goes away.
    race.put(road::Fragment{.forward_motion = 0x2000000, .height_limit = 15, .origin_height = -35, .bounces_left = 4,
                            .arc_span = 63, .visible_ticks = 8});
    road::step_moving_objects(race);
    require(std::get<road::Fragment>(race.moving_objects[0].state).forward_motion == 0x2000000 - 0x80000, "top speed");
    int hidden = 0, on_ground = 0, ticks = 1, top = 0, end = 0;
    for (; !race.moving_objects.empty(); ++ticks) {
        const auto& object = race.moving_objects[0];
        hidden += object.height == 0x4000;
        on_ground += object.height == -15;
        top = std::min(top, object.height);
        end = object.distance;
        road::step_moving_objects(race);
    }
    require(ticks == 125 && hidden == 11 && on_ground == 2, "a part jumps and blinks");
    require(top == -95 && end == 1138, "the way of a part");
    race.put(road::Fragment{.bounces_left = 4, .arc_span = 63, .hidden_ticks = 15, .visible_ticks = 15});
    road::step_moving_objects(race);
    require(std::get<road::Fragment>(race.moving_objects[0].state).hidden_ticks == 15, "it never stays away for good");
}

void test_mine_on_the_road()
{
    Race race;
    race.put(road::SlidingHazard{.vertical_speed = 0x40000, .half_height = 15, .target_lateral = 160}).height = -55;
    for (int tick = 0; tick < 100; ++tick) road::step_moving_objects(race);
    require(race.moving_objects[0].height == -15 && race.moving_objects[0].lateral == 145, "a mine lies on the road");
    // Beside the road there is nothing under it.
    for (auto& row : race.track.rows) row.surface = {24, 0, 24};
    auto& mine = race.put(road::SlidingHazard{.vertical_speed = 0x3c000, .half_height = 15, .target_lateral = 500});
    mine.lateral = 500;
    mine.height = 45;
    road::step_moving_objects(race);
    require(race.moving_objects[0].height == 49 &&
            std::holds_alternative<road::SlidingHazard>(race.moving_objects[0].state), "still falling");
    require(std::get<road::SlidingHazard>(race.moving_objects[0].state).vertical_speed == 0x40000, "gravity");
    road::step_moving_objects(race);
    require(std::holds_alternative<road::ShatterPending>(race.moving_objects[0].state), "it breaks below the road");

    race.put(road::WaveMine{.base_height = -33, .wave_phase = 0x400, .triggered = false});
    road::step_moving_objects(race);
    require(race.moving_objects[0].height == -33 + 8, "a wave");
    std::get<road::WaveMine>(race.moving_objects[0].state).triggered = true;
    require(race.run_out() == 1, "a mine that went off");
}

void test_missile_flight()
{
    for (const auto& [target, others] : {std::pair{rival, 0}, {-1, 0}, {rival, 250}, {rival, 251}}) {
        Race race;
        race.field[rival].progress = 1000;
        race.put(road::HomingProjectile{.initial_gap = 80, .gap = 80, .origin_height = -30, .target_car = target});
        race.add(others);
        for (int tick = 0; tick < 10; ++tick) road::step_moving_objects(race);
        require(race.moving_objects[0].distance == (target < 0 ? 680 : 960), "half of the way");
        require(race.moving_objects[0].height == -30 - (40 * 40 >> 7), "the top of the flight");
        for (int tick = 0; tick < 10; ++tick) road::step_moving_objects(race);
        require(race.moving_objects[0].distance == (target < 0 ? 720 : 1000) && race.events.empty(),
                "the end of the way");
        road::step_moving_objects(race);
        const bool room = others <= 250;
        require(race.moving_objects.size() == static_cast<std::size_t>(1 + others + (room ? 5 : 0)), "explosion");
        require(race.events.size() == room && race.moving_objects[0].id == (room ? 6 : 0), "event of the explosion");
        if (others) continue;
        require(race.moving_objects[0].lateral == -33 && race.moving_objects[5].height == -30 + 32, "places");
        for (int tick = 0; tick < 7; ++tick) road::step_moving_objects(race);
        require(race.moving_objects[0].id == 7 && race.moving_objects[3].id == 6, "second picture");
        // The slowest of the six shows two pictures at four places, each for its 8 ticks and one more.
        require(race.run_out() + 7 == 2 * 4 * 9, "the explosion ends");
    }
}

} // namespace

int main()
{
    test_bonus_wheel();
    test_mines();
    test_missile_lock();
    test_effects_on_cars();
    test_rivals_queue();
    test_icon();
    test_drifting();
    test_breaking();
    test_parts();
    test_mine_on_the_road();
    test_missile_flight();
}
