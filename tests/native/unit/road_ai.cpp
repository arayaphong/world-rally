// The limits of what the rivals decide: when they fire and jump, how fast they want to go, and where they steer.
#include "require.h"
#include "road_ai.h"
#include "road_weapons.h"

#include <algorithm>
#include <utility>

namespace {

using road::ObjectKind;
using road::WeaponSelector;

constexpr int me = 2, other = 5, player = 7, start = 640;
constexpr std::uint32_t limit = 0x50000;

// A flat course. The car under test is at 640, and the others stand far from it and from each other.
struct Race : road::RaceSimulation {
    explicit Race(std::uint8_t tactics = 0)
    {
        track.rows.resize(200);
        for (auto& row : track.rows) row.surface = {2, 2, 2};
        track.obstacles.resize(2);
        track.decks.resize(2);
        track.object_descriptors.resize(3);
        track.object_descriptors[0].kind = ObjectKind::weapon_hazard;
        track.object_descriptors[1].kind = ObjectKind::drifting_prop;
        track.object_descriptors[2].kind = ObjectKind::decorative;
        track.ai = {.full_pace_laps = 4, .lead_pace = 0x57000, .pace_factor = 0x1ea, .tactics = tactics};
        race.player_rank = road::cars;
        demo_mode = false;
        this->road::RaceSimulation::player = ::player;
        player_controls().assign(road::ControllerKind::human);
        for (int i = 0; i < road::cars; ++i) {
            field[i].id = i;
            field[i].progress = 4000 + 1000 * i;
            field[i].speed = limit;
        }
        car().progress = start;
        init_car_heights();
        init_opponents();
    }
    road::Car& car() { return field[me]; }
    road::Car& place(int index, double ahead, double lateral = 0)
    {
        field[index].progress = start + ahead;
        field[index].lateral = lateral;
        return field[index];
    }
    void add_object(unsigned id, int ahead, int lateral, road::MovingObjectState state, int owner = other)
    {
        moving_objects = {
            {.id = id, .lateral = lateral, .distance = start + ahead, .owner_car = owner, .state = state}};
    }
    void add_obstacle(ObjectKind kind, int left, int right, int near, int far)
    {
        track.rows[start / road::section].group = 1;
        track.obstacles[1].push_back({7, left, -50, right, 0, near, far, kind});
    }
    bool fires(WeaponSelector weapon)
    {
        car().items.selector = weapon;
        return road::ai_wants_fire(*this, me);
    }
    bool jumps() const { return road::ai_input(*this, me) & road::kJump; }
    // Where the car wants to be, when that is at most 8 to its side. The step has a limit.
    double step() { return road::ai_steering_step(*this, me, limit); }
};

void test_pace()
{
    Race race;
    require(race.field[0].ai_base_pace == 0x57000 && race.field[1].ai_base_pace == 0x54300 &&
            race.field[player].ai_base_pace == 0, "pace of the grid");
    race.race.lap_limit = 3;
    race.init_opponents();
    require(race.field[0].ai_base_pace == 0x4f000, "a short race is slower");
    race.race.lap_limit = 4;
    race.init_opponents();
    race.race.ticks = 700;
    // Where the first car should be: its place on the grid, and its way in this time.
    const int expected = race.track.length() - 1000 + 7 * 64 + (0x57000 * 700 >> 16) + (0x1ea * 0x57000 >> 16);
    for (const auto& [ahead, change] : {std::pair{0., 0}, {.9, 0}, {1., -0x400}, {-1., 0x400}, {127., -0x1fc00},
                                        {128., -0x20000}, {129., -0x20000}, {-128., 0x20000}, {-129., 0x20000}}) {
        race.field[0].progress = expected + ahead;
        road::update_opponents_pace(race);
        require(race.field[0].ai_live_pace == static_cast<std::uint32_t>(0x57000 + change), "a rival catches up");
    }
    race.field[6].progress = 100000;
    road::update_opponents_pace(race);
    require(race.field[6].ai_live_pace == 0x30000 && race.field[player].ai_live_pace == 0, "the lowest pace");
}

void test_jumps()
{
    for (const auto& [speed, jumps] : {std::pair{0x78000u, true}, {0x77fffu, false}}) {
        Race race;
        race.track.rows[start / 64 + 1].ai_jump = true;
        race.car().speed = speed;
        require(race.jumps() == jumps, "a fast car looks one row further");
    }
    const road::MovingObjectState mine = road::SlidingHazard{}, wave = road::WaveMine{}, idle = road::IdleProp{};
    struct Case { unsigned id; road::MovingObjectState state; int ahead, lateral; bool jumps; };
    for (const auto& [id, state, ahead, lateral, jumps] :
         {Case{0, mine, 7, 0, false}, {0, mine, 8, 0, true}, {0, mine, 140, 57, true}, {0, wave, 140, -57, true},
          {0, mine, 141, 0, false}, {0, mine, 50, 58, false}, {0, wave, 50, -58, false}, {1, idle, 200, 57, true},
          {1, idle, 201, 0, false}, {2, idle, 50, 0, false}, {0, road::HomingProjectile{}, 50, 0, false}}) {
        Race race;
        race.add_object(id, ahead, lateral, state);
        require(race.jumps() == jumps, "jump over an object");
    }
    Race race;
    race.add_object(0, 50, 0, mine, me);
    race.moving_objects[0].spawn_grace_ticks = 1;
    require(!race.jumps(), "its own mine");
    race.moving_objects[0].spawn_grace_ticks = 0;
    require(race.jumps(), "its own mine later");
    race.moving_objects[0].alive = false;
    require(!race.jumps(), "an object that is gone");
}

void test_fire_at_cars()
{
    struct Case { WeaponSelector weapon; double ahead, lateral; bool fires; };
    constexpr auto missile = WeaponSelector::homing_missile, mine = WeaponSelector::rear_mine,
                   wave = WeaponSelector::reverse_mine, burst = WeaponSelector::mine_burst,
                   shield = WeaponSelector::shield;
    for (const auto& [weapon, ahead, lateral, fires] :
         {Case{missile, 48, 160, true}, {missile, 47.5, 0, false},
          {missile, 800, -160, true}, {missile, 800.5, 0, false},
          {missile, 100, 160.5, false}, {mine, -36, 240, true}, {mine, -35.5, 0, false}, {mine, -480, -240, true},
          {mine, -480.5, 0, false}, {mine, -100, 240.5, false}, {wave, -36, 240, true}, {wave, -100, 240.5, false},
          {burst, -36, 360, true}, {burst, -480, -360, true}, {burst, -100, 360.5, false}, {burst, 100, 0, false},
          {shield, 220, 180, true}, {shield, -220, -180, true}, {shield, 220.5, 0, false}, {shield, -220.5, 0, false},
          {shield, 100, 180.5, false}}) {
        Race race;
        race.place(other, ahead, lateral);
        require(race.fires(weapon) == fires, "distance to fire at a car");
        race.field[other].height.flags = road::HeightFlag::recover;
        require(!race.fires(weapon), "not at a car on its way back");
        race.field[other].height.flags = road::HeightFlag::contact;
        race.car().items.cooldown = 1;
        require(!race.fires(weapon), "a weapon waits");
        race.car().items.cooldown = 0;
        race.car().height.flags = road::HeightFlag::recover;
        require(!race.fires(weapon), "not on its own way back");
    }
    Race race;
    require(!race.fires(WeaponSelector::none) && race.fires(WeaponSelector::clear_slot),
            "no weapon, and the empty one");
    require(race.fires(WeaponSelector::quake), "a quake is always good");
    for (auto& car : race.field) car.height.flags = road::HeightFlag::ascending;
    race.car().height.flags = road::HeightFlag::contact;
    require(!race.fires(WeaponSelector::quake), "nobody on the ground to feel it");
    race.field[other].height.flags = road::HeightFlag::contact;
    race.weapons.quake_owner = other;
    require(!race.fires(WeaponSelector::quake), "one quake at a time");
    race.weapons.quake_owner = -1;
    race.car().height.flags = road::HeightFlag::ascending;
    require(!race.fires(WeaponSelector::quake), "not in the air");
}

void test_boost_and_shield()
{
    Race race;
    require(race.fires(WeaponSelector::turbo_boost), "a boost on a good road");
    race.car().items.boost_ticks = 1;
    require(!race.fires(WeaponSelector::turbo_boost), "one boost at a time");
    race.car().items.boost_ticks = 0;
    race.car().height.grounded = false;
    require(!race.fires(WeaponSelector::turbo_boost), "not in the air");
    race.car().height.grounded = true;
    for (const auto& [factor, fires] : {std::pair{.95, true}, {.9499, false}}) {
        race.track.surfaces[1].speed_factor = factor;
        require(race.fires(WeaponSelector::turbo_boost) == fires, "not on a slow road");
    }
    struct Case { int ahead, lateral; bool fires; };
    for (const auto& [ahead, lateral, fires] :
         {Case{180, 80, true}, {0, -80, true}, {181, 0, false}, {100, 81, false}, {100, -81, false}, {-1, 0, false}}) {
        Race near;
        near.add_object(0, ahead, lateral, road::SlidingHazard{});
        require(near.fires(WeaponSelector::shield) == fires, "a shield against a mine");
        near.moving_objects[0].id = 1;
        require(!near.fires(WeaponSelector::shield), "a sheep is no danger");
    }
    Race aimed;
    aimed.add_object(1, 3000, 500, road::HomingProjectile{.target_car = me});
    require(aimed.fires(WeaponSelector::shield), "a missile on its way");
    aimed.car().items.protection_ticks = 1;
    require(!aimed.fires(WeaponSelector::shield), "one shield at a time");
    aimed.car().items.protection_ticks = 0;
    aimed.moving_objects[0].owner_car = me;
    require(!aimed.fires(WeaponSelector::shield), "its own missile");
}

void test_lane()
{
    // The line of the course goes on evenly from row to row.
    Race line;
    line.track.rows[10].recovery_lateral = 100;
    line.track.rows[11].recovery_lateral = 164;
    line.car().progress = start + 32.9;
    line.car().lateral = 130;
    require(line.step() == 2, "between two rows");
    line.car().lateral = 0;
    require(line.step() == 8, "the longest step");
    line.car().speed = limit / 2;
    require(line.step() == 4, "a slow car takes smaller steps");
    require(road::ai_lateral_step(line, me, 0) == 0, "no step at no speed");

    // Room for the car ahead or behind, unless it is faster, or the player's. A car with an even number goes left.
    struct Case { int car; double ahead; std::uint8_t tactics; bool aside; };
    for (const auto& [car, ahead, tactics, aside] :
         {Case{other, 150, 0, true}, {other, 150.5, 0, false}, {other, -40, 0, true}, {other, -40.5, 0, false},
          {player, 150, 0, false}, {player, 150, 1, true}, {player, -40, 0, false}, {player, -40, 1, true},
          {0, 150, 1, false}, {0, -40, 1, false}}) {
        for (const std::uint32_t course : {1u, 2u}) {
            Race race(tactics);
            race.track.course_id = course;
            race.place(car, ahead);
            require(race.step() == (aside ? course == 2 ? -8 : 8 : 0), "room beside another car");
        }
    }
    Race race;
    race.place(other, 150).ai_base_pace = race.car().ai_base_pace;
    require(race.step() == 8, "a car of the same pace");
}

void test_weaving()
{
    Race race(1);
    race.place(player, -199.5);
    auto& car = race.car();
    car.ai_weave = 247;
    require(race.step() == 8 && car.ai_weave == 249 && car.ai_weave_dir == 1, "in front of the player");
    race.step();
    require(car.ai_weave == 250 && car.ai_weave_dir == -1, "back at the edge");
    car.ai_weave = -249;
    race.step();
    require(car.ai_weave == -250 && car.ai_weave_dir == 1, "and at the other edge");
    race.place(player, -200);
    race.step();
    require(car.ai_weave == -248, "the player is too far behind");
    for (const auto& [from, to] : {std::pair{3, 1}, {2, 0}, {1, 0}, {-1, 0}, {-3, -1}}) {
        car.ai_weave = static_cast<std::int16_t>(from);
        require(race.step() == to && car.ai_weave == to, "back to the middle");
    }
}

void test_obstacles()
{
    // The step tells the side on which the car passes, or 0 for the lane in the middle of the road.
    struct Case { int left, right, near, far; double lateral, step; };
    for (const auto& [left, right, near, far, lateral, step] :
         {Case{-10, 20, 100, 110, 0, -8}, {-20, 10, 100, 110, 0, 8}, {-10, 10, 100, 110, 0, -8},
          // Its sides are 57 wide, and it looks 192 ahead.
          {57, 90, 100, 110, 0, 0}, {56, 90, 100, 110, 0, -8}, {-90, -57, 100, 110, 0, 0}, {-90, -56, 100, 110, 0, 8},
          {-10, 20, 192, 200, 0, -8}, {-10, 20, 193, 200, 0, 0}, {-10, 20, -9, 0, 0, -8}, {-10, 20, -9, -1, 0, 0},
          // The road is 360 wide on each side.
          {-291, 0, 100, 110, -200, -8}, {-292, 0, 100, 110, -200, 8}, {0, 291, 100, 110, 200, 8},
          {0, 292, 100, 110, 200, -8}, {-300, 300, 100, 110, 5, -5}}) {
        for (const auto kind : {ObjectKind::solid, ObjectKind::wall}) {
            Race race;
            race.car().lateral = lateral;
            race.add_obstacle(kind, left, right, near, far);
            require(race.step() == step, "the way around an obstacle");
            race.car().height.base = 51 * 0x10000;
            require(race.step() == std::clamp(-lateral, -8., 8.), "above the obstacle");
        }
    }
    Race far;
    far.track.rows[start / 64 + 3].group = 1;
    far.track.obstacles[1].push_back({7, -10, -50, 20, 0, 0, 10, ObjectKind::solid});
    require(far.step() == -8, "an obstacle three rows ahead");
    // The nearest obstacle decides, and the first of two at the same place.
    Race race;
    race.add_obstacle(ObjectKind::solid, -10, 20, 100, 110);
    race.add_obstacle(ObjectKind::solid, -20, 10, 99, 110);
    race.add_obstacle(ObjectKind::solid, -10, 20, 99, 110);
    require(race.step() == 8, "the nearest obstacle");
}

void test_bonus_boxes()
{
    struct Case { int middle, near; bool wanted; };
    for (const auto& [middle, near, wanted] :
         {Case{140, 12, true}, {141, 12, false}, {-140, 192, true}, {-141, 100, false}, {50, 11, false},
          {50, 193, false}}) {
        Race race;
        race.add_obstacle(ObjectKind::bonus_box, middle - 10, middle + 10, near, near + 10);
        require(race.step() == (wanted ? middle < 0 ? -8 : 8 : 0), "a box beside the way");
        race.car().items.selector = WeaponSelector::shield;
        require(race.step() == 0, "a car with a weapon needs no box");
        race.car().items.selector = WeaponSelector::none;
        race.car().items.last_bonus = road::bonus_box_id(start / 64, 0);
        require(race.step() == 0, "the box it has had");
    }
    Race race;
    race.add_obstacle(ObjectKind::bonus_box, 90, 110, 60, 70);
    race.add_obstacle(ObjectKind::bonus_box, -110, -90, 50, 60);
    require(race.step() == -8, "the nearest box");
    race.add_obstacle(ObjectKind::solid, -20, 10, 150, 160);
    require(race.step() == 8, "an obstacle comes before a box");
}

} // namespace

int main()
{
    test_pace();
    test_jumps();
    test_fire_at_cars();
    test_boost_and_shield();
    test_lane();
    test_weaving();
    test_obstacles();
    test_bonus_boxes();
}
