// The limits of how a car stands, jumps, falls, bounces, sinks into water and comes back to the road.
#include "require.h"
#include "road_controller.h"
#include "road_height.h"
#include "road_sim_physics.h"

#include <algorithm>
#include <cstdint>
#include <tuple>
#include <utility>

namespace {

using road::HeightFlag;

constexpr int one = 0x10000, start = 640, rival = 3;
constexpr std::uint32_t top = 0x70000;
constexpr HeightFlag standing = HeightFlag::contact, falling = HeightFlag::descending, rising = HeightFlag::ascending;

bool has_deck(const road::Car& car) { return car.height.deck.has_value(); }
int deck_of(const road::Car& car) { return car.height.deck.value(); }

// A flat course with the player at 640 and the others far away.
struct Race : road::RaceSimulation {
    Race()
    {
        track.rows.resize(200);
        for (auto& row : track.rows) row.surface = {2, 2, 2};
        track.obstacles.resize(2);
        track.decks.resize(2);
        track.ai = {.full_pace_laps = 0, .lead_pace = 0x57000, .pace_factor = 0, .tactics = 0};
        demo_mode = false;
        player_controls().assign(road::ControllerKind::human);
        for (int i = 0; i < road::cars; ++i) {
            field[i].id = i;
            field[i].progress = 4000 + 1000 * i;
        }
        car().progress = start;
        init_car_heights();
        init_opponents();
    }
    road::Car& car() { return field[0]; }
    void run(int ticks = 1)
    {
        while (ticks-- > 0) road::step_vehicles(*this);
    }
    void press(std::uint32_t buttons) { car().controls.set_buttons(buttons); }
    void set(HeightFlag flags, int height)
    {
        car().height.flags = car().height.last_flags = flags;
        car().height.base = height;
    }
    bool rises() { return has_any_flag(car().height.flags, rising); }
    bool falls() { return has_any_flag(car().height.flags, falling); }
    bool reported(road::RaceEventKind kind, bool flag)
    {
        return std::ranges::any_of(events, [&](const auto& event) { return event.kind == kind && event.flag == flag; });
    }
};

void test_ground()
{
    Race race;
    race.track.rows[9].elevation = -10;
    race.track.rows[10].elevation = 20;
    race.track.rows[11].elevation = -15;
    for (const int way : {0, 1, 63}) {
        race.car().progress = start + way + .9;
        road::sample_ground(race.track, race.car());
        require(race.car().height.ground == 20 * one - 35 * way * 1024, "the ground between two rows");
        require(race.car().height.slope == (30 * 64 - 65 * way) * 16, "the slope between two rows");
    }
    // A damaged course has any elevation, and the numbers keep their low 32 bits.
    race.car().progress = start + 63;
    struct Case { int before, here, after, slope, ground; };
    for (const auto& [before, here, after, slope, ground] :
         {Case{0, 127, 127, 2032, 127 * one}, {0, 128, 128, -2048, 128 * one}, {0, -127, 0, -136160, -130048},
          {0, 30000, -30000, 166144, -1971748864}}) {
        race.track.rows[9].elevation = before;
        race.track.rows[10].elevation = here;
        race.track.rows[11].elevation = after;
        road::sample_ground(race.track, race.car());
        require(race.car().height.slope == slope && race.car().height.ground == ground, "a damaged course");
    }
}

void test_deck()
{
    struct Case { int behind, ahead; double lateral; bool found; };
    for (const auto& [behind, ahead, lateral, found] :
         {Case{9, 10, 0, true}, {0, 31, 0, true}, {0, 32, 0, false}, {10, 31, 0, false}, {0, 9, 0, false},
          {-21, 10, 0, true}, {0, 10, 141.9, true}, {0, 10, 142, false}, {0, 10, -131.9, true}, {0, 10, -132, false}}) {
        Race race;
        race.car().progress = start + 10.5;
        race.car().lateral = lateral;
        race.track.rows[10].group = 1;
        // The width comes from the point ahead: from -90 to 100.
        race.track.decks[1] = {{.lateral = 900, .height = 100, .z = behind},
                               {.lateral = 10, .height = 131, .z = ahead, .left = -100, .right = 90}};
        road::sample_deck(race.track, race.car());
        require(has_deck(race.car()) == found, "a deck under the car");
        if (found) {
            const int slope = -31 * one / (ahead - behind);
            require(deck_of(race.car()) == -100 * one + slope * (10 - behind), "the height of the deck");
        }
    }
    // Of two points at one place, the first ahead and the last behind count. The deck follows the ground.
    Race race;
    race.track.rows[10] = {.group = 1, .elevation = 64, .surface = {2, 2, 2}, .heading = 0};
    race.car().progress = start + 24;
    const auto point = [](int height, int z) { return road::DeckPoint{0, height, z, -10, 10}; };
    race.track.decks[1] = {point(1, 16), point(-16, 16), point(-32, 32), point(5, 32), point(7, 40), point(9, 8)};
    road::sample_deck(race.track, race.car());
    require(deck_of(race.car()) == 64 * one, "the nearest points");
    // The row before and the row after.
    race.track.rows[10].group = 0;
    race.track.rows[9].group = race.track.rows[11].group = 1;
    race.track.rows[10].elevation = 0;
    race.car().progress = start;
    race.track.decks[1] = {point(-50, 60), point(-50, 0)};
    road::sample_deck(race.track, race.car());
    require(!has_deck(race.car()), "too far apart");
    race.track.decks[1] = {point(-50, 60), point(-50, 80)};
    road::sample_deck(race.track, race.car());
    require(deck_of(race.car()) == 50 * one, "points of the row before");
    race.car().progress = start + 63;
    race.track.decks[1] = {point(-50, -10), point(-50, 2)};
    road::sample_deck(race.track, race.car());
    require(deck_of(race.car()) == 50 * one, "points of the next row");
}

void test_landing()
{
    struct Case { int height, deck, lands_at; }; // -1 when it falls on
    for (const auto& [height, deck, lands_at] :
         {Case{100 * one + 1, 100, -1}, {100 * one, 100, 100}, {54 * one, 100, 100}, {54 * one - 1, 100, -1},
          {1, 0, -1}, {0, 0, 0}, {-5, 0, 0}, {-5, 100, 0}}) {
        Race race;
        race.set(falling, height);
        race.car().height.bounces = 1;
        if (deck) race.car().height.deck = deck * one;
        race.run();
        require(race.falls() == (lands_at < 0), "falling on a deck or the ground");
        require(race.car().height.base == (lands_at < 0 ? height : lands_at * one), "height after the landing");
        require(race.reported(road::RaceEventKind::jump_land, false) == (lands_at >= 0), "sound of the landing");
    }
    Race race;
    race.set(falling, 80 * one);
    race.car().height.lift = 8 * one;
    race.run();
    require(race.car().height.base == 70 * one && race.falls(), "a car that jumped follows the ground");
}

void test_rising()
{
    enum Result { follows, stops, rises };
    struct Case { int height, deck; Result result; };
    for (const auto& [height, deck, result] :
         {Case{80 * one, 0, follows}, {38 * one - 4, 100, follows}, {38 * one, 100, stops}, {84 * one, 100, stops},
          {84 * one + 1, 100, rises}}) {
        Race race;
        race.set(rising, height);
        race.car().height.arc_start = race.car().height.arc = 4 * one;
        if (deck) race.car().height.deck = deck * one;
        race.run();
        require(race.rises() == (result != stops) && race.falls() == (result == stops), "a deck above the car");
        require(race.car().height.base == (result == follows ? height - height / 4 : height), "height on the way up");
        require(race.car().height.arc == (result == stops ? 0 : 0x38000), "the arc on the way up");
    }
}

void test_standing()
{
    struct Case { int height, deck, stands_at; }; // -1 when it falls
    for (const auto& [height, deck, stands_at] :
         {Case{52 * one, 100, 100}, {52 * one - 1, 100, 0}, {148 * one, 100, 100}, {148 * one + 1, 100, -1},
          {78 * one, 0, 0}, {78 * one + 1, 0, -1}, {-9 * one, 0, 0}}) {
        Race race;
        race.set(standing, height);
        if (deck) race.car().height.deck = deck * one;
        race.run();
        require(race.falls() == (stands_at < 0), "where the car stands");
        if (stands_at >= 0) require(race.car().height.base == stands_at * one, "height of a car that stands");
        else require(race.car().height.bounces == 4 && race.car().height.arc == 0x8000, "the start of a fall");
    }
    Race race;
    race.set(standing, 500 * one);
    race.car().height.last_flags = HeightFlag::return_offset;
    race.run();
    require(!race.falls() && race.car().height.base == 0, "the way back goes to the ground");
    for (const auto& [height, grounded] : {std::pair{2 * one, false}, {2 * one - 1, true}}) {
        race.set(falling, height);
        race.run();
        require(race.car().height.grounded == grounded && race.falls(), "close to the ground");
    }
}

// Over the top of a hill at full speed, when the road stops to fall within the next five rows.
void test_crest()
{
    struct Case { int row, elevation; std::uint32_t speed; bool falls; };
    for (const auto& [row, elevation, speed, falls] :
         {Case{0, 0, top, true}, {0, 0, top - 1, false}, {8, 10, top, false}, {8, 9, top, true}, {9, 5, top, false},
          {15, 0, top, false}, {11, 5, top, true}}) {
        Race race;
        for (int i = 8; const int height : {0, 10, 5, 4, 3, 2, 1, 1}) race.track.rows[i++].elevation = height;
        race.track.rows[row].elevation = elevation;
        race.set(standing, 5 * one);
        race.car().speed = speed;
        race.run();
        require(race.falls() == falls, "over a crest");
        if (falls) require(race.car().height.bounces == 2, "bounces after a crest");
    }
}

void test_void()
{
    for (const auto& [elevation, type, deep] :
         {std::tuple{-62, 0, false}, {-63, 0, true}, {0, 2, true}, {0, 1, false}}) {
        Race race;
        race.track.surfaces[1].type = static_cast<std::uint16_t>(type);
        for (auto& row : race.track.rows) row.elevation = elevation;
        race.set(standing, elevation * one);
        race.run();
        require(!race.falls() && race.car().height.over_void == deep, "a place where the car falls out of the world");
        race.run();
        require(race.falls() == deep && (!deep || race.car().height.bounces == 4), "and it falls");
    }
    Race race;
    race.car().height.over_void = true;
    race.set(falling, -220 * one + 1);
    race.run();
    require(race.falls() && !race.car().recovering(), "still falling");
    race.car().height.over_void = true;
    race.set(falling, -220 * one);
    race.run();
    require(race.car().recovering() && !race.car().airborne(), "deep enough");
    require(race.reported(road::RaceEventKind::recovery_start, true) &&
            !race.reported(road::RaceEventKind::recovery_start, false), "one sound of the fall");
    require(race.car().height.drop == 218 * one && race.car().height.arc == 0, "the way back up");
    race.run(2);
    require(race.car().height.base == 0 && race.car().height.drop == 214 * one, "2 in each tick");
    race.run(107);
    require(race.car().height.drop == 0, "up on the road");
    race.run();
    require(race.car().height.drop == 0, "and not higher");
}

void test_water()
{
    struct Case { int depth; std::uint32_t speed; HeightFlag flags; int water, after; };
    for (const auto& [depth, speed, flags, water, after] :
         {Case{14, 0, standing, 0, 0x4000}, {14, 0x3ffff, standing, 0, 0x4000}, {14, top, standing, one, one + 0x7000},
          {14, top, standing, 14 * one - 1, 14 * one}, {14, top, falling, one, one},
          {0, top, standing, 14 * one, 0xc4000},
          {0, top, standing, 0x1c000, 0}, {0, 0, standing, 5, 5},
          {0, top, standing | HeightFlag::recover, 5 * one, 4 * one}}) {
        Race race;
        race.track.surfaces[1].water_depth = depth;
        race.set(flags, flags == falling ? one : 0);
        race.car().speed = speed;
        race.car().water_depth = water;
        race.run();
        require(race.car().water_depth == static_cast<std::uint32_t>(after), "in and out of the water");
    }
    for (const auto& [water, jumps] : {std::pair{14 * one, true}, {14 * one - 1, false}}) {
        Race race;
        race.track.surfaces[1].water_depth = 14;
        race.car().water_depth = water;
        race.car().speed = top;
        race.press(road::kJump);
        race.run();
        require(race.rises() == jumps, "no jump on the way into the water");
    }
}

void test_edge_of_the_road()
{
    struct Case { double lateral; int from, to; bool edge; };
    for (const auto& [lateral, from, to, edge] :
         {Case{380, 0, -1, true}, {-380, 0, -1, true}, {380.5, 0, 209, true}, {-380.5, 0, 209, true},
          {400, 5, 4, false}, {400, 0, 0, false}, {0, 5, -1, false}}) {
        Race race;
        race.track.surfaces[1].edge_timer = edge ? 210 : 0;
        race.car().lateral = lateral;
        race.car().edge_timer = from;
        race.run();
        require(race.car().edge_timer == to, "the time beside the road");
    }
}

void test_recovery()
{
    for (const auto& [bad_rows, distance] : {std::pair{0, 64}, {2, 192}}) {
        Race race;
        race.track.surfaces[2].type = 2;
        for (int i = 0; i < bad_rows; ++i) race.track.rows[11 + i].surface[1] = 4;
        auto& car = race.car();
        car.height.flags |= HeightFlag::recover;
        car.speed = top;
        car.steer = 1;
        car.steering.lock_ticks = 3;
        car.steering.drag = car.steering.force = car.steering.wheel = 9;
        car.steering.slide = car.steering.slide_goal = car.steering.slide_time = 9;
        car.items.boost_ticks = 9;
        car.recovery.blink = true;
        race.run();
        require(car.recovery.delay == 79 && car.recovery.distance == distance * one && !car.recovery.blink &&
                car.recovery.cycle == 0, "the start of the way back");
        require(car.speed == 0 && car.steer == 0 && car.steering.lock_ticks == 0 && car.steering.drag == 0 && car.steering.force == 0 &&
                car.steering.wheel == 0 && car.steering.slide == 0 && car.steering.slide_goal == 0 &&
                car.steering.slide_time == 0 && car.items.boost_ticks == 0, "the car stops");
        require(race.reported(road::RaceEventKind::recovery_start, false), "sound of the way back");
        race.track.rows[10 + distance / 64].recovery_lateral = 60;
        race.run(79);
        require(car.progress == start && car.recovery.delay == 0, "it waits for 80 ticks");
        race.run();
        const int step = distance == 64 ? 2 : 4;
        require(car.progress == start + step && car.recovery.distance == (distance - step) * one, "the first step");
        require(car.lateral == 2, "a thirtieth of the way to the side");
        race.run(6);
        require(!car.recovery.blink && car.recovery.cycle == 7, "before it blinks");
        race.run();
        require(car.recovery.blink && car.recovery.cycle == 0, "it blinks");
    }
    struct Case { double lateral; int distance; bool done; };
    for (const auto& [lateral, distance, done] :
         {Case{2, 0, true}, {-2, 0, true}, {2.01, 0, false}, {-2.01, 0, false},
          {0, 0x10840, true}, {0, 0x10900, false}}) {
        Race race;
        race.set(standing | HeightFlag::recover, 0);
        race.car().recovery = {.delay = 0, .distance = distance, .cycle = 7, .blink = false};
        race.car().lateral = lateral;
        race.run();
        require(race.car().recovering() != done && race.car().recovery.blink != done, "the end of the way back");
        if (done) require(race.car().lateral == lateral && race.car().height.flags == standing, "on the road again");
    }
    Race race;
    race.set(falling | HeightFlag::recover, 90 * one);
    race.car().recovery.distance = 64 * one;
    race.run(3);
    require(race.car().recovery.delay == -3 && race.car().progress == start, "not before it lands");
}

void test_jumps()
{
    constexpr HeightFlag both = HeightFlag::launch | HeightFlag::low_launch;
    struct Case { std::uint32_t speed; HeightFlag launch; int arc; };
    for (const auto& [speed, launch, arc] :
         {Case{top, HeightFlag::none, 16 * one}, {top / 2, HeightFlag::none, 16 * one},
          {0x20000, HeightFlag::none, 599184},
          {0, HeightFlag::none, 0}, {0, HeightFlag::launch, 0}, {top, HeightFlag::launch, 8 * one},
          {top, HeightFlag::low_launch, 4 * one}, {top, both, 8 * one}}) {
        Race race;
        race.car().speed = speed;
        race.car().height.pending_launch = launch;
        race.car().height.lift = race.car().height.drop = 0;
        race.press(road::kAccelerate | (launch == HeightFlag::none ? road::kJump : 0));
        race.run();
        const auto& car = race.car();
        require(race.rises() == (arc != 0) && car.height.arc == arc && car.height.arc_start == arc,
                "the height of a jump");
        require(!arc || (car.height.bounces == 3 && !has_any_flag(car.height.flags, standing)), "the start of a jump");
        require(race.reported(road::RaceEventKind::jump_takeoff, launch == HeightFlag::none) == (arc != 0),
                "its sound");
        require(car.height.pending_launch == HeightFlag::none, "one launch");
        const bool slowed = has_any_flag(launch, HeightFlag::launch) && speed;
        require(slowed == (speed == top && car.speed < top * 3 / 4), "a bump takes half of the speed");
    }
    // A rival has its own pace in place of the top speed.
    for (const auto& [speed, pace, arc] :
         {std::tuple{0x20000u, 0x57000u, 0x40000 / 5 * 16}, {0x50000u, 0x57000u, 0x57000 / 5 * 16},
          {0x50000u, 0u, 0x70000 / 7 * 16}, {0x50000u, 0x8000u, 0x8000 * 16}}) {
        Race race;
        auto& car = race.field[rival];
        car.id = 2;
        car.speed = speed;
        car.ai_live_pace = pace;
        car.height.pending_launch = HeightFlag::low_launch;
        race.run();
        require(car.height.arc == arc / 4 && race.events.empty(), "the jump of a rival");
    }
}

void test_flight()
{
    Race race;
    auto& car = race.car();
    race.set(rising, 0);
    car.height.arc_start = car.height.arc = 16 * one;
    car.height.bounces = 3;
    race.run(32);
    require(race.rises() && car.height.arc == 0 && car.height.lift == 64 * one - one / 16, "just below the top");
    race.run();
    require(race.falls() && !race.rises() && car.height.arc == 0 && car.height.lift == 64 * one, "the top");
    race.run(33);
    require(race.falls() && car.effective_height() == 0 && car.height.arc == 0x108000, "just above the ground");
    race.run();
    require(race.rises() && car.height.bounces == 2 && car.height.arc == 0x63000 && car.height.arc_start == 0x63000,
            "a bounce");
    require(car.height.lift == 0 && car.height.drop == 0 && !has_any_flag(car.height.flags, standing),
            "from the ground");

    struct Case { int arc, bounces, water, left; };
    for (const auto& [arc, bounces, water, left] :
         {Case{0x180000, 2, 0, 1}, {0x180001, 2, 0, 2}, {0x180000, 1, 0, 0}, {0x180001, 0, 0, 0}, {0, 0, 0, 0},
          {0x180000, 4, 14, 0}, {0x180001, 4, 14, 1}}) {
        Race landing;
        landing.track.surfaces[1].water_depth = water;
        landing.set(falling, 0);
        landing.car().height.arc = arc;
        landing.car().height.bounces = bounces;
        landing.run();
        require(landing.car().height.bounces == left && landing.rises() == (left > 0), "bounces left");
        require(landing.car().height.flags == (left ? rising : standing), "after a landing");
    }
}

} // namespace

int main()
{
    test_ground();
    test_deck();
    test_landing();
    test_rising();
    test_standing();
    test_crest();
    test_void();
    test_water();
    test_edge_of_the_road();
    test_recovery();
    test_jumps();
    test_flight();
}
