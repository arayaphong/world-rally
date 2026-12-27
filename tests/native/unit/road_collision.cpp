// The limits of each contact: the edges of the boxes, and the speeds, heights and times at which something happens.
#include "require.h"
#include "road_collision.h"

#include <array>
#include <tuple>
#include <utility>

namespace {

using road::HeightFlag;
using road::ObjectKind;

constexpr int player = 0, rival = 1, row = 10, row_start = row * road::section;
constexpr std::uint32_t speed = 0x40000;

// A flat course. The cars stand far apart, and the test drives one or two of them.
struct Course {
    road::RaceSimulation sim;
    std::array<road::Position, road::cars> before{};
    std::array<std::uint32_t, road::cars> speeds{};

    Course()
    {
        sim.track.rows.resize(100);
        sim.track.obstacles.resize(2);
        sim.track.rows[row].group = 1;
        sim.track.obstacle_reach = road::section;
        sim.player = player;
        for (int i = 0; i < road::cars; ++i) {
            sim.field[i].id = i;
            sim.field[i].progress = 2000 + 500 * i;
        }
        for (int i = 0; i < road::cars; ++i) before[i] = {0, sim.field[i].progress};
    }
    road::Car& drive(int car, road::Position from, road::Position to, std::uint32_t at_speed = speed)
    {
        before[car] = from;
        speeds[car] = at_speed;
        sim.field[car].lateral = to.lateral;
        sim.field[car].progress = to.progress;
        sim.field[car].speed = at_speed;
        return sim.field[car];
    }
    void add(ObjectKind kind, unsigned id = 7, int left = 100, int right = 140, int near = 0, int far = 10)
    {
        sim.track.obstacles[1].push_back({id, left, -50, right, 0, near, far, kind});
    }
    road::CollidingPairList resolve()
    {
        sim.events.clear();
        return road::resolve_collisions(sim, before, speeds);
    }
    int count(road::RaceEventKind kind) const
    {
        int found = 0;
        for (const auto& event : sim.events) found += event.kind == kind;
        return found;
    }
};

void test_solid_obstacle()
{
    // The car is 41 wide on each side and 20 long. A car that only touches the side of a box passes it.
    for (const auto& [lateral, hit] : {std::pair{59., false}, {59.5, true}, {180.5, true}, {181., false}}) {
        Course course;
        course.add(ObjectKind::solid);
        const auto& car = course.drive(player, {lateral, 600}, {lateral, 630});
        course.resolve();
        require(car.progress == (hit ? row_start - 20 : 630) && car.speed == (hit ? speed / 4 : speed),
                "front of a box");
        require(car.contact.blocked_ahead == hit && car.contact.last.has_value() == hit, "contact");
        require(course.count(road::RaceEventKind::track_contact) == hit &&
                course.count(road::RaceEventKind::collision_stop) == hit, "events of a front contact");
    }
    // Against the side, the car goes on along the box, and then hits the next one with its front.
    Course course;
    course.add(ObjectKind::wall, 7, 100, 140, 0, 60);
    course.add(ObjectKind::solid, 8, 40, 90, 40, 60);
    const auto& car = course.drive(player, {50, 600}, {70, 690});
    course.sim.track.obstacles[1][0].near = -64;
    course.resolve();
    require(car.lateral == 59 && car.progress == row_start + 40 - 20, "the side and then the front");
    require(car.speed == (speed - speed / 16) / 4 && car.contact.last == 8u, "speed after two contacts");
}

void test_height_of_a_box()
{
    // Above the top of the box, or with the roof below its bottom, the car passes. The heights go down.
    for (const auto& [height, hit] : {std::pair{50, true}, {51, false}, {-46, true}, {-47, false}}) {
        Course course;
        course.add(ObjectKind::solid);
        auto& car = course.drive(player, {100, 600}, {100, 630});
        car.height.base = height * 0x10000;
        course.resolve();
        require(car.contact.last.has_value() == hit, "height of a box");
    }
}

void test_long_contact()
{
    Course course;
    course.add(ObjectKind::solid);
    auto& car = course.drive(rival, {100, 600}, {100, 630});
    for (int tick = 1; tick <= 16; ++tick) {
        course.drive(rival, {100, 600}, {100, 630});
        course.resolve();
        require(course.count(road::RaceEventKind::rival_track_contact) == (tick == 1), "one event for one contact");
        require(car.recovering() == (tick == 16), "a car that stays against a box is put back after 16 ticks");
    }
    course.resolve();
    require(!car.contact.last && car.contact.ticks == 0, "a car on its way back touches nothing");
}

void test_bumps()
{
    struct Case { double lateral, from, to; std::uint32_t speed; bool hit; };
    for (const auto& [lateral, from, to, at_speed, hit] :
         {Case{59, 600, 630, 0x28000, true}, {59, 600, 630, 0x27fff, false}, {58.9, 600, 630, 0x28000, false},
          {100, 600, 620, 0x28000, true}, {100, 600, 619.9, 0x28000, false},
          // A car that leaves the box from its very edge does not touch it.
          {100, 650, 660, 0x28000, false}, {100, 649.9, 660, 0x28000, true}}) {
        for (const auto kind : {ObjectKind::bump, ObjectKind::low_launch}) {
            Course course;
            course.add(kind);
            const auto& car = course.drive(player, {lateral, from}, {lateral, to}, at_speed);
            course.resolve();
            const auto flag = kind == ObjectKind::bump ? HeightFlag::launch : HeightFlag::low_launch;
            require(car.height.pending_launch == (hit ? flag : HeightFlag::none), "launch from a bump");
            require(course.count(road::RaceEventKind::bump) == (hit && kind == ObjectKind::bump), "event of a bump");
        }
    }
    // Only the first object on the way counts, and the first in the list when two are at the same place.
    Course course;
    course.add(ObjectKind::solid);
    course.add(ObjectKind::bump);
    auto& car = course.drive(player, {100, 600}, {100, 630});
    course.resolve();
    require(car.height.pending_launch == HeightFlag::none && car.contact.last == 7u, "the first in the list");
    std::swap(course.sim.track.obstacles[1][0], course.sim.track.obstacles[1][1]);
    course.drive(player, {100, 600}, {100, 630});
    course.resolve();
    require(car.height.pending_launch == HeightFlag::launch && car.progress == 630, "the other in the list");
    // The same bump does not launch the car again before the car has left it.
    car.height.pending_launch = HeightFlag::none;
    course.sim.track.obstacles[1].pop_back();
    course.drive(player, {100, 630}, {100, 632});
    course.resolve();
    require(car.height.pending_launch == HeightFlag::none && car.contact.on_bump, "still on the bump");
    // A bump does nothing to a car that has just been on the edge of the road.
    car.contact = {};
    car.edge_timer = 1;
    course.drive(player, {100, 600}, {100, 630});
    course.resolve();
    require(car.height.pending_launch == HeightFlag::none, "a bump at the edge of the road");
}

void test_bonus_box()
{
    for (const auto& [lateral, hit] : {std::pair{59., true}, {58.9, false}}) {
        Course course;
        course.add(ObjectKind::solid, 7, 300, 310);
        course.add(ObjectKind::bonus_box);
        auto& car = course.drive(player, {lateral, 6400 + 600}, {lateral, 6400 + 630});
        car.controls.assign(road::ControllerKind::human);
        course.resolve();
        require((car.items.last_bonus == (row << 16 | 1)) == hit, "a bonus box in the second lap");
        require(car.progress == 6400 + 630 && car.speed == speed, "a bonus box does not stop the car");
    }
}

// One moving object of 20 by 30 in front of the player's car, 5 deep.
struct Prop : Course {
    Prop(ObjectKind kind, int distance, road::MovingObjectState state, std::uint32_t at_speed = speed, int param = 0)
    {
        sim.track.object_descriptors = {{kind, static_cast<std::uint8_t>(param), 0, 5, 30, {{-10, -30, 10, 0}}}};
        sim.moving_objects.push_back({.id = 0, .distance = distance, .owner_car = 3, .state = state});
        drive(player, {0, 600}, {0, 603.5}, at_speed);
    }
    road::Car& car() { return sim.field[player]; }
    road::MovingObject& object() { return sim.moving_objects.front(); }
    int contacts() const { return count(road::RaceEventKind::moving_contact); }
};

void test_props()
{
    // The front of the object can be from 0 to 25 ahead: the length of the car and the depth of the object.
    for (const auto& [distance, hit] : {std::pair{602, false}, {603, true}, {628, true}, {629, false}}) {
        Prop course(ObjectKind::drifting_prop, distance, road::IdleProp{});
        course.resolve();
        require(course.contacts() == hit, "distance to a moving object");
    }
    for (const auto& [lateral, hit] : {std::pair{51., true}, {51.5, false}, {-51., true}, {-51.5, false}}) {
        Prop course(ObjectKind::drifting_prop, 610, road::IdleProp{});
        course.car().lateral = lateral;
        course.resolve();
        require(course.contacts() == hit, "side of a moving object");
    }
    for (const auto& [at_speed, launched] : {std::pair{0x18000u, true}, {0x17fffu, false}}) {
        Prop course(ObjectKind::drifting_prop, 610, road::IdleProp{}, at_speed);
        course.car().steer = .5;
        course.resolve();
        require((course.car().height.pending_launch == HeightFlag::launch) == launched, "launch from a drifting object");
        const auto& state = std::get<road::DriftingProp>(course.object().state);
        require(state.forward_motion == static_cast<int>(at_speed) * 70 && state.lateral_motion == 20 * 0x10000,
                "push");
        require(course.object().owner_car == player && course.sim.events[0].attacker == player &&
                course.sim.events[0].penalized == launched && !course.sim.events[0].flag, "event of a drifting object");
        // The car can't touch the object that it has just pushed.
        course.resolve();
        require(!course.contacts(), "grace time");
    }
    Prop course(ObjectKind::breakable_prop, 610, road::IdleProp{}, 1, 2);
    course.resolve();
    require(course.car().height.pending_launch == HeightFlag::launch && course.sim.events[0].flag,
            "a barrel launches at any speed");
    require(std::get<road::ShatterPending>(course.object().state).pattern == 2, "pattern of the parts");
    course.resolve();
    require(!course.contacts(), "a broken object can't be hit again");
}

void test_weapons_on_the_road()
{
    using Param = road::WeaponHazardParam;
    const auto weapon = [](road::MovingObjectState state, Param param) {
        return Prop(ObjectKind::weapon_hazard, 610, state, speed, static_cast<int>(param));
    };
    for (const bool shield : {false, true}) {
        const auto hit = [&](Prop& course) {
            course.car().items.protection_ticks = shield;
            course.resolve();
            const auto& items = course.car().items;
            require(items.hits_taken == !shield && course.sim.field[3].items.hits_dealt == !shield &&
                    items.last_attacker == (shield ? -1 : 3), "a shield takes the hit");
            require(course.contacts() == 1 && course.sim.events[0].penalized == !shield, "event of a weapon");
        };
        auto mine = weapon(road::SlidingHazard{}, Param::sliding_mine);
        hit(mine);
        require(mine.car().recovering() == !shield && mine.sim.events[0].flag, "a mine");
        require(std::get<road::ShatterPending>(mine.object().state).impact_speed == speed / 2, "parts of a mine");

        auto missile = weapon(road::HomingProjectile{.initial_gap = 201, .gap = 100}, Param::homing_projectile);
        hit(missile);
        require(missile.car().recovering() == !shield && !missile.sim.events[0].flag, "a missile");

        auto wave = weapon(road::WaveMine{}, Param::reverse_mine);
        hit(wave);
        require(wave.car().items.reverse_ticks == (shield ? 0 : 0x13b), "a reverse mine");
        require(std::get<road::WaveMine>(wave.object().state).triggered, "a mine goes off");
    }
    auto far = weapon(road::HomingProjectile{.initial_gap = 201, .gap = 101}, Param::homing_projectile);
    far.resolve();
    require(!far.car().recovering() && far.sim.events.empty(), "a missile passes in the first half of its way");
    // One object at most for each car in a tick, and the missile that passed was it.
    far.sim.moving_objects.push_back({.id = 0, .distance = 610, .owner_car = 3, .state = road::HomingProjectile{}});
    far.resolve();
    require(!far.contacts(), "one object for each car");
}

void test_two_cars()
{
    // The one behind hits the other. The other has the higher number, or the lower one.
    for (const bool player_behind : {true, false}) {
        Course course;
        const int back = player_behind ? player : rival, front = player_behind ? rival : player;
        auto& behind = course.drive(back, {0, 600}, {0, 606}, 0x60000);
        auto& ahead = course.drive(front, {30, 622}, {30, 623}, 0x10000);
        const auto pairs = course.resolve();
        require(pairs.count == 1 && pairs.pairs[0] == std::pair{player, rival}, "the pair in order");
        require(behind.progress == 603 && ahead.progress == 623, "the car behind stays behind");
        require(behind.speed == 0xc000 && ahead.speed == 0x10000 + 0x50000 / 4, "speeds");
        require(course.sim.field[player].contact.last == 0x2000u + rival, "the contact names the other car");
    }
    // A shield keeps the speed of its car, and costs the other more.
    for (const auto& [shield_behind, shield_ahead, behind_speed, ahead_speed] :
         {std::tuple{true, false, 0x60000u, 0x8000u}, {false, true, 0u, 0x10000u}, {true, true, 0x60000u, 0x10000u}}) {
        Course course;
        auto& behind = course.drive(player, {0, 600}, {0, 606}, 0x60000);
        auto& ahead = course.drive(rival, {30, 622}, {30, 623}, 0x10000);
        behind.items.protection_ticks = shield_behind;
        ahead.items.protection_ticks = shield_ahead;
        course.resolve();
        require(behind.speed == behind_speed && ahead.speed == ahead_speed, "a shield between two cars");
    }
    // Side by side, each car gives way by half.
    Course course;
    auto& left = course.drive(player, {0, 600}, {4, 606});
    auto& right = course.drive(rival, {84, 600}, {80, 606});
    course.resolve();
    require(left.lateral == 1 && right.lateral == 83 && left.speed == speed - speed / 8 && right.speed == left.speed,
            "side by side");
    // One car above the other: they touch up to the height of a car.
    for (const auto& [height, hit] : {std::pair{46 * 0x10000, true}, {46 * 0x10000 + 1, false}}) {
        Course flying;
        flying.drive(player, {0, 600}, {0, 606});
        flying.drive(rival, {0, 622}, {0, 623}, 0).height.base = height;
        require(flying.resolve().count == hit, "height between two cars");
    }
    // The cars meet across the start line, and three cars in a row give their pairs in a fixed order.
    Course line;
    line.drive(3, {0, 6380}, {0, 6390});
    line.drive(2, {0, 6404}, {0, 6405}, 0);
    line.sim.field[2].progress = 5;
    line.before[2].progress = 4;
    line.drive(player, {0, 6428}, {0, 6420}, 0);
    const auto pairs = line.resolve();
    require(pairs.count == 2 && pairs.pairs[0] == std::pair{0, 2} && pairs.pairs[1] == std::pair{2, 3},
            "the player's pairs come first");
}

} // namespace

int main()
{
    test_solid_obstacle();
    test_height_of_a_box();
    test_long_contact();
    test_bumps();
    test_bonus_box();
    test_props();
    test_weapons_on_the_road();
    test_two_cars();
}
