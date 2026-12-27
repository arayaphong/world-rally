// The limits of how a car gets faster, turns, slides and moves, and how the camera follows it.
#include "require.h"
#include "road_controller.h"
#include "road_sim_physics.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <numbers>
#include <tuple>
#include <utility>

namespace {

using namespace road;

constexpr int one = 0x10000, start = 640, rival = 3;
constexpr std::uint32_t top = 0x70000, rate = 1536; // of the car with the number 0
constexpr int lock = 688128, wheel_step = 12032;
constexpr std::uint32_t gas_right = kAccelerate | kRight, gas_left = kAccelerate | kLeft;

// A flat, straight course with the player at 640 and the others far away.
struct Race : RaceSimulation {
    explicit Race(std::uint32_t speed = top)
    {
        track.rows.resize(200);
        for (auto& row : track.rows) row.surface = {2, 2, 2};
        track.obstacles.resize(1);
        track.decks.resize(1);
        track.ai = {.full_pace_laps = 0, .lead_pace = 0x57000, .pace_factor = 0, .tactics = 0};
        demo_mode = false;
        player_controls().assign(ControllerKind::human);
        for (int i = 0; i < cars; ++i) {
            field[i].id = i;
            field[i].progress = 4000 + 1000 * i;
        }
        car().progress = start;
        init_car_heights();
        init_opponents();
        run(); // The car gets to know the surface.
        car().progress = start;
        car().speed = speed;
        events.clear();
    }
    Car& car() { return field[0]; }
    Surface& surface() { return track.surfaces[1]; }
    void run(std::uint32_t buttons = 0)
    {
        car().controls.set_buttons(buttons);
        step_vehicles(*this);
    }
    void climb(int rise)
    {
        for (int i = 0; i < 200; ++i) track.rows[i].elevation = rise * i;
        sample(car());
        car().height.base = car().height.ground;
    }
    void sample(Car& car) const { car.height.ground = track.segment_at(10).elevation * one; }
    void fly()
    {
        car().height.base = 50 * one;
        car().height.flags = car().height.last_flags = HeightFlag::descending;
    }
};

bool near(double a, double b) { return std::abs(a - b) < 1e-9; }

void test_start()
{
    struct Case { std::uint32_t revs, buttons, after; };
    for (const auto& [revs, buttons, after] :
         {Case{0, kAccelerate, rate}, {top - 1, kAccelerate, top}, {9000, 0, 9000 - rate},
          {9000, kBrake, 9000 - 4 * rate},
          {rate - 1, 0, 0}, {0, kBrake, 0}}) {
        StartState state{.preview = revs};
        state.rev(0, buttons);
        require(state.preview == after, "revs before the start");
    }
    struct Launch { std::uint32_t revs; int boost, slow; };
    for (const auto& [revs, boost, slow] :
         {Launch{0xefff, 0, 4}, {0xf000, 200, 4}, {0x12000, 200, 4}, {0x12001, 0, 200}}) {
        StartState state{.preview = revs, .boost_ticks = 1, .slow_ticks = 5};
        require(state.launch() == (revs < 0xf000 ? 0 : revs) && state.preview == 0, "revs at the start");
        require(state.boost_ticks == boost && state.slow_ticks == slow, "a good and a bad start");
        require(state.launch() == 0 && state.boost_ticks == std::max(0, boost - 1), "only one start");
    }
    require(StartState{}.acceleration(80) == 80 && StartState{.boost_ticks = 1}.acceleration(80) == 320 &&
            StartState{.slow_ticks = 1}.acceleration(80) == 20 && StartState{.slow_ticks = 1}.acceleration(3) == 1,
            "the acceleration after the start");
    for (const auto& [revs, buttons, speed] :
         {std::tuple{0xf000u, kAccelerate, 4 * rate}, {0x12001u, kAccelerate, rate / 4}, {0xf000u, 0u, 0u}}) {
        Race race(0);
        race.car().start.preview = revs;
        race.run(buttons);
        require(race.car().speed == speed, "speed after the start");
        require(race.events.size() == 1 && race.events[0].kind == RaceEventKind::rocket_start &&
                race.events[0].id == revs && race.events[0].flag == (revs == 0xf000), "the start is told");
    }
}

void test_speed()
{
    struct Case { std::uint32_t buttons, speed, after; };
    for (const auto& [buttons, speed, after] :
         {Case{kAccelerate, 0, rate}, {kAccelerate, top - 1, top}, {kAccelerate, top, top}, {kAccelerate, top + 5, top},
          {kAccelerate, top + 2000, top + 2000 - rate}, {0, top + 2000, top + 2000 - rate},
          {kAccelerate | kBrake, 1000, 1000 + rate}, {0, 9000, 9000 - rate}, {0, rate, 0}, {0, rate - 1, 0},
          {kBrake, 4 * rate + 1, 1}, {kBrake, 4 * rate - 1, 0}}) {
        Race race(speed);
        race.run(buttons);
        require(race.car().speed == after, "speed on a good road");
    }

    // With a boost, on a bad surface, uphill, and where the limits have a lower end.
    struct Road { int boost; double factor; int rise; std::uint32_t buttons, limit, rate; };
    for (const auto& [boost, factor, rise, buttons, limit, change] :
         {Road{1, 1, 0, kAccelerate, top + top / 4, 2 * rate}, {0, .5, 0, kAccelerate, top / 2, rate / 2},
          {0, 1, 20, kAccelerate, top - 20 * 512, rate - 80}, {0, 1, -20, kAccelerate, top + 20 * 512, rate + 80},
          {0, 1, 20, 0, top - 20 * 512, rate + 80}, {0, 1, 100, kAccelerate, top - 100 * 512, rate - 400},
          {0, 0, 0, kAccelerate, 0x10000, 128}, {0, .1, 1, kAccelerate, 0x10000, 149}}) {
        Race race(limit - change);
        race.surface().speed_factor = factor;
        race.climb(rise);
        race.car().items.boost_ticks = boost;
        race.run(buttons);
        require(race.car().speed == (buttons ? limit : limit - 2 * change), "up to the limit of this road");
        race.car().speed = limit + change + 1;
        race.car().progress = start;
        race.climb(rise);
        race.run(buttons);
        require(race.car().speed == limit + 1, "and down to it");
    }
    // In the air the car only gets slower, and the surface below does not count.
    for (const auto& [speed, after] : {std::pair{1000u, 1000u}, {top, top}, {top + 2000, top + 2000 - rate}}) {
        Race race(speed);
        race.surface().speed_factor = .5;
        race.fly();
        race.run(kAccelerate);
        require(race.car().speed == after, "speed in the air");
    }
    // The slope does not count in the air.
    for (const auto& [speed, after] : {std::pair{top - 9000, top - 9000}, {top + 2000, top + 2000 - rate}}) {
        Race race(speed);
        race.climb(20);
        race.fly();
        race.car().height.base += race.car().height.ground;
        race.run(kAccelerate);
        require(race.car().speed == after, "speed above a slope");
    }
    // In the tick in which a car comes back to the road, it still stands.
    for (const int index : {0, rival}) {
        Race race;
        auto& car = race.field[index];
        car.height.flags = car.height.last_flags = HeightFlag::contact | HeightFlag::recover;
        race.run(gas_right);
        require(!car.recovering() && car.speed == 0 && (index != 0 || car.steering.last_buttons == 3),
                "back on the road");
        race.run(gas_right);
        require(car.speed != 0, "and then it drives");
    }
    struct Rival { std::uint32_t pace, speed, after; bool flies; };
    for (const auto& [pace, speed, after, flies] :
         {Rival{0x50000, 1000, 1000 + 0xa00, false}, {0x50000, 0x50000 - 1, 0x50000, false},
          {0x50000, 0x51000, 0x51000 - 0xa00, false}, {0, 0x74000 - 1, 0x74000, false}, {0x50000, 1000, 1000, true},
          {0x50000, 0x51000, 0x51000 - 0xa00, true}}) {
        Race race;
        auto& car = race.field[rival];
        car.speed = speed;
        car.ai_live_pace = pace;
        if (flies) {
            car.height.base = 50 * one;
            car.height.flags = car.height.last_flags = HeightFlag::descending;
        }
        race.run();
        require(car.speed == after, "speed of a rival");
    }
}

void test_wheel()
{
    struct Case { std::uint32_t speed, buttons; int wheel, after; };
    for (const auto& [speed, buttons, wheel, after] :
         {Case{top, gas_right, 0, wheel_step}, {top, gas_left, 0, -wheel_step}, {top, gas_right, -90000, wheel_step},
          {top, gas_left, 90000, -wheel_step}, {top, gas_right, lock - 5, lock}, {top, gas_left, 5 - lock, -lock},
          {top, gas_right, lock + 90000, lock}, {top, kRight, lock + lock / 4 - 5, lock + lock / 4},
          {top, kAccelerate, 90000, 90000 - wheel_step}, {top, kAccelerate, -90000, wheel_step - 90000},
          {top, kAccelerate, 5, 0}, {top, kAccelerate, -5, 0}, {top, gas_right | kLeft, 90000, 90000 - wheel_step},
          {top / 2 - rate, gas_right, 0, wheel_step / 2}, {0x5000, gas_right, 0, 0x51e}, {0, kRight, 90000, 0},
          {top + 90000, gas_right, 0, wheel_step}}) {
        Race race(speed);
        race.car().steering.wheel = wheel;
        race.run(buttons);
        require(race.car().steering.wheel == after && race.car().steer == after / 65536., "the wheel");
        const auto both = kLeft | kRight;
        const auto last = race.car().steering.last_buttons;
        require(last == ((buttons & both) == both ? buttons & ~both : buttons), "the last buttons");
    }
    // A stick chooses where the wheel stops.
    constexpr int half = lock / 2;
    for (const auto& [stick, wheel, after] :
         {std::tuple{0x8000, half + 5000, half}, {0x8000, half - 5000, half},
          {0x8000, half + 20000, half + 20000 - wheel_step},
          {0x8000, half - 20000, half - 20000 + wheel_step}, {-0x8000, 5000, -wheel_step}, {-0x8000, -half - 5, -half},
          {0x10000, lock, lock}}) {
        Race race;
        race.car().controls.set_steering(stick);
        race.car().steering.wheel = wheel;
        race.run(kAccelerate);
        require(race.car().steering.wheel == after, "the wheel of a stick");
    }
}

// A wheel that is at its lock for some time makes the car slide, and the slide takes speed.
void test_lock()
{
    struct Case { std::uint32_t speed; int wheel, ticks; std::uint32_t last; int ticks_after; std::uint32_t drag; };
    constexpr std::uint32_t enough = top - 0x28000 - rate;
    for (const auto& [speed, wheel, ticks, last, ticks_after, drag] :
         {Case{top, lock, 50, gas_right, 51, 700}, {top, lock, 51, gas_right, 52, 700 + 8192},
          {top, lock, 600, gas_right, 601, 700 + 8192}, {top, lock - wheel_step, 51, gas_right, 0, 0},
          {top, lock - wheel_step + 1, 51, gas_right, 52, 700 + 8192}, {top, lock, 51, kAccelerate, 0, 0},
          {enough, lock, 51, gas_right, 52, 700 + 8192}, {enough - 1, lock, 51, gas_right, 0, 0}}) {
        for (const int side : {1, -1}) {
            const auto turned = [&](std::uint32_t b) { return side > 0 || !(b & kRight) ? b : (b & ~kRight) | kLeft; };
            Race race(speed);
            auto& steering = race.car().steering;
            steering.wheel = side * wheel;
            steering.lock_ticks = ticks;
            steering.last_buttons = turned(last);
            steering.drag = 700;
            race.run(turned(gas_right));
            require(steering.lock_ticks == ticks_after && steering.drag == drag, "time at the lock");
            require(steering.force == (drag > 700 ? side * -lock : 0), "the force of the slide");
            const std::uint32_t faster = std::min(speed + rate, top);
            require(race.car().speed == (ticks_after ? faster : faster - 700), "it costs speed at its end");
        }
    }
    Race race;
    auto& steering = race.car().steering;
    const auto turn_on = [&](std::uint32_t drag, int ticks) {
        steering.wheel = lock;
        steering.last_buttons = gas_right;
        steering.drag = drag;
        steering.lock_ticks = ticks;
        race.run(gas_right);
        return steering.drag;
    };
    require(turn_on(top / 4 - 100, 60) == top / 4, "at most a quarter of the speed");
    race.surface().turn_drag_divisor = 0x3800;
    require(turn_on(0, 60) == (rate << 16) / 0x3800, "a surface with its own drag");
    race.surface().turn_delay_factor = 0x20000;
    require(turn_on(0, 138) == 0 && turn_on(0, 139) != 0, "a surface with its own delay");
    race.surface() = {};
    race.surface().speed_factor = 0;
    race.car().speed = 0x10000;
    require(turn_on(99999, 1) == 0x10000, "no more drag than speed");
    race.car().speed = 5000;
    race.surface() = {};
    steering.drag = 6000;
    race.run(kAccelerate);
    require(race.car().speed == 5000 + rate - 6000 && steering.drag == 0, "the end of the slide");
    race.car().speed = 100;
    steering.drag = 6000;
    race.run(kAccelerate);
    require(race.car().speed == 0, "a slide that stops the car");

    Race flying;
    flying.fly();
    flying.car().steering.drag = 700;
    flying.car().steering.force = flying.car().steering.lock_ticks = 9;
    flying.car().steering.wheel = 5;
    flying.run(gas_right);
    const auto& air = flying.car().steering;
    require(flying.car().speed == top - 700 && air.drag == 0 && air.force == 0 && air.lock_ticks == 0 &&
            air.wheel == 5 && air.last_buttons == gas_right, "no slide in the air");
}

// After the wheel turns to another side, the car goes on in its old way for a moment.
void test_change_of_direction()
{
    Race race;
    auto& steering = race.car().steering;
    steering.last_buttons = gas_right;
    steering.slide = 0x3000;
    race.run(gas_left);
    require(steering.slide == 0 && steering.slide_goal == 0x1000 - wheel_step && steering.slide_time == 0x5a000,
            "a new side");
    race.run(gas_left);
    require(steering.slide == 0x1000 && steering.slide_time == 0x4a000, "the old way");
    race.run(gas_left);
    require(steering.slide == 0x1000 + wheel_step && steering.wheel == -3 * wheel_step, "still the old way");
    steering.slide_time = 0x8000;
    steering.slide_goal = 0;
    race.run(gas_left);
    require(steering.slide == 3 * wheel_step && steering.slide_time == 0, "the last moment");
    race.run(gas_left);
    require(steering.slide == 3 * wheel_step - 0x2000, "and it ends slowly");
    steering.slide = -0x2001;
    race.run(gas_left);
    require(steering.slide == -1, "from both sides");
    race.run(gas_left);
    require(steering.slide == 0, "to the end");
    // Another surface ends it at once.
    const auto change = [&](auto&& edit) {
        steering.slide = steering.slide_goal = steering.slide_time = 0x50000;
        edit(race.surface());
        race.run(kAccelerate);
        return steering.slide == 0 && steering.slide_goal == 0 && steering.slide_time == 0;
    };
    require(!change([](Surface&) {}), "the same surface");
    require(change([](Surface& s) { s.id = 5; }), "another number");
    require(change([](Surface& s) { s.turn_drag_divisor = 0x4000; }), "another drag");
    require(change([](Surface& s) { s.turn_delay_factor = 0x20000; }), "another delay");
    require(!change([](Surface& s) { s.speed_factor = .9; }), "the speed does not count");
}

void test_way_of_the_player()
{
    // Eight steps of the heading for each row are a turn of 1/1440 of the circle.
    for (const int bend : {0, 40, -90}) {
        for (const auto& [wheel, drag, force] : {std::tuple{0, 0, 0}, {200000, 0, 5000}, {-300000, 30000, -70000}}) {
            Race race;
            for (int i = 0; i < 200; ++i) race.track.rows[i].heading = bend * i;
            race.fly(); // so that the wheel and the speed stay
            auto& steering = race.car().steering;
            steering.wheel = wheel - force;
            steering.slide = force;
            race.car().speed += drag;
            steering.drag = drag;
            race.run(kAccelerate);
            require(race.car().speed == top, "speed");
            const double turn = bend * 7. / 64 * 2 * std::numbers::pi / 11520;
            const auto drift = static_cast<std::int64_t>(std::abs(std::llround(turn * 94 * 65536) - wheel));
            require(race.car().progress == start + (top - (drift * 7 >> 5)) / 65536., "the way ahead");
            require(near(race.car().lateral, wheel / 65536. - turn * 94), "the way to the side");
        }
    }
    for (const int side : {1, -1}) {
        Race race;
        race.car().lateral = side * 799.9;
        race.car().steering.wheel = side * lock;
        race.run(side > 0 ? gas_right : gas_left);
        require(race.car().lateral == side * 800, "the edge of the world");
    }
    // So slow that the slide holds it: a slide of more than 32 for each unit of speed takes all of the way.
    Race slow(0x10000);
    slow.fly();
    slow.car().steering.wheel = 32 * one;
    slow.run();
    require(slow.car().progress == start && slow.car().lateral == 32, "no way back");

    // An obstacle that holds the car.
    struct Case { std::uint32_t buttons; bool blocked, flies; double way; };
    for (const auto& [buttons, blocked, flies, way] :
         {Case{gas_right, true, false, 2}, {gas_left, true, false, -2}, {gas_right, false, false, 0x51e / 65536.},
          {gas_right, true, true, 0}, {kAccelerate, true, false, 0}, {gas_right | kLeft, true, false, 0}}) {
        Race race(100);
        if (flies) race.fly();
        race.car().contact.blocked_ahead = blocked;
        race.run(buttons);
        require(race.car().lateral == way, "beside an obstacle");
    }
    Race fast(0x20000);
    fast.car().contact.blocked_ahead = true;
    fast.car().steering.wheel = 3 * one;
    fast.car().steering.last_buttons = gas_right;
    fast.run(gas_right);
    require(fast.car().lateral > 3, "enough way of its own");
    Race brakes(0x20000);
    brakes.car().contact.blocked_ahead = true;
    brakes.run(kRight);
    require(brakes.car().lateral < 1, "only with gas");
}

void test_way_of_a_rival()
{
    for (const auto& [line, limit, step, steer] :
         {std::tuple{100, 10., 8., 4.}, {-100, 10., -8., -4.}, {3, 10., 3., 1.5},
          {100, 2., 8., 2.}, {-100, 2., -8., -2.}}) {
        Race race;
        auto& car = race.field[rival];
        for (auto& row : race.track.rows) row.recovery_lateral = line;
        car.speed = car.ai_live_pace = 0x50000;
        car.steering_limit = limit;
        const double before = car.progress;
        race.run();
        require(car.lateral == step && car.steer == steer && car.progress == before + 5, "the way of a rival");
    }
    Race race;
    auto& car = race.field[rival];
    for (int i = 0; i < 200; ++i) race.track.rows[i].heading = 900 * i;
    car.speed = car.ai_live_pace = 0x50000;
    car.steering_limit = 10;
    race.run();
    require(near(car.steer, 900 * 5. / 64 * 2 * std::numbers::pi / 11520 * 12) && car.lateral == 0,
            "it steers with the road");
}

void test_spray()
{
    Race race;
    race.track.setup.dust = true;
    race.surface().spray = TyreSpray::water;
    auto& car = race.car();
    int seen = 0;
    for (int i = 0; i < 40; ++i) {
        step_surfaces(race);
        const bool sprays = i >= 4 && (i - 4) % 20 < 16;
        require(car.spray == (sprays ? TyreSpray::water : TyreSpray::none), "16 ticks of 20");
        seen += static_cast<int>(race.events.size());
        race.events.clear();
    }
    require(seen == 2, "each start is told");
    const auto sprays = [&] {
        car.spray_timer = 9;
        step_surfaces(race);
        require((car.spray != TyreSpray::none) == (car.spray_timer == 8), "a rest does not count");
        return car.spray != TyreSpray::none;
    };
    require(sprays(), "a car that drives");
    car.speed = 0;
    require(!sprays(), "a car that stands");
    car.speed = 1;
    car.height.grounded = false;
    require(!sprays(), "a car in the air");
    car.height.grounded = true;
    car.height.flags |= HeightFlag::recover;
    require(!sprays(), "a car on its way back");
    car.height.flags = HeightFlag::contact;
    race.track.setup.dust = false;
    require(!sprays(), "not with this setting");
}

void test_camera_height()
{
    Race race;
    race.track.rows[9].elevation = -10;
    race.track.rows[10].elevation = 20;
    race.track.rows[11].elevation = -15;
    auto& car = race.car();
    car.progress = start + 200 * 64 + 5.9; // one round later
    car.height.base = 77 * one;
    Camera camera;
    camera.slope = 1000;
    camera.advance(race.track, car);
    require(camera.slope == 1000 + (((30 * 59 - 35 * 5) * 16 - 1000) >> 3), "the camera tilts slowly");
    require(camera.fly_in == 200 * one - 200 * one / 32, "it comes down to the grid");
    const int above = 99 + (camera.fly_in >> 16);
    require(camera.y == 20 + ((-35 * 5) >> 6) + above, "above the road");
    const auto height = [&] {
        Camera other;
        other.advance(race.track, car);
        return other.y - above;
    };
    car.height.deck = 77 * one;
    require(height() == 77, "above a deck");
    car.height.deck = {};
    car.height.flags = HeightFlag::ascending;
    require(height() == 77, "above a jump");
    camera.fly_in = 2 * one;
    require(camera.at_grid(), "at the grid");
    ++camera.fly_in;
    require(!camera.at_grid(), "still above it");
}

void test_camera_turns()
{
    Race race;
    race.track.setup.camera = 3;
    auto& car = race.car();
    car.lateral = -100.5;
    car.steer = 2;
    Camera camera;
    camera.fly_in = 0;
    // It follows in the first two ticks and then in every other one.
    int x = 0;
    for (int tick = 1; tick <= 8; ++tick) {
        camera.advance(race.track, car);
        if (tick <= 2 || tick % 2 == 0) x += (101 - x) >> 1;
        require(camera.x == x && camera.ticks == tick, "to the side");
        require(camera.yaw == 0, "the wheel comes later");
    }
    for (int tick = 9; tick <= 13; ++tick) camera.advance(race.track, car);
    require(camera.yaw == 0, "12 ticks later");
    camera.advance(race.track, car);
    require(camera.yaw == 2 * one * 12 * 3 / 4, "a quarter of the way");
    camera.advance(race.track, car);
    camera.advance(race.track, car);
    require(camera.yaw == 72 * one / 4 + (72 * one - 72 * one / 4) / 4, "and a quarter of the rest");
    Camera later;
    car.steer = 0;
    later.advance(race.track, car);
    car.steer = 2;
    for (int tick = 2; tick <= 14; ++tick) later.advance(race.track, car);
    require(later.yaw == 72 * one / 4, "not later than 12 ticks");
    require(camera.front_scroll == -std::int64_t{camera.yaw} * 2 && camera.back_scroll == -std::int64_t{camera.yaw} * 3,
            "the pictures behind the road");
}

void test_camera_around_the_circle()
{
    constexpr int circle = 1440 * one;
    struct Case { int here, next, sub, target; };
    const auto wrapped = [](std::int64_t position) {
        if (position >> 17 > 0) return position - std::int64_t{320} * 131072;
        return position >> 17 <= -320 ? position + std::int64_t{320} * 131072 : position;
    };
    const auto test_turn = [&](Camera& camera, const Race& race, int goal) {
        // The camera turns the shorter way.
        const std::int64_t delta = goal <= -circle / 2 ? goal + circle : goal >= circle / 2 ? goal - circle : goal;
        camera.advance(race.track, race.field[0]);
        require(camera.yaw == goal, "the first turn is whole");
        require(camera.front_scroll == wrapped(-delta * 2) && camera.back_scroll == wrapped(-delta * 3),
                "the sky turns");
    };
    for (const auto& [here, next, sub, target] :
         {Case{800, 800, 0, -100 * one}, {800, 1600, 32, -150 * one}, {80, 11440, 32, 0}, {11440, 80, 32, -1440 * one},
          {0, 5760, 32, 360 * one}, {5760, 0, 32, -1080 * one}, {0, 5752, 32, -(359 * one + one / 2)},
          {807, 807, 0, -100 * one}}) {
        Race race;
        race.track.rows[10].heading = here;
        race.track.rows[11].heading = next;
        race.car().progress = start + sub;
        Camera camera;
        camera.advance(race.track, race.car());
        require(camera.target_yaw == target && camera.yaw == 0, "the heading of the road");
        test_turn(camera, race, target % circle);
    }
    for (const int goal : {circle / 2, circle / 2 - 1, -circle / 2, 1 - circle / 2, 320 * one, 319 * one / 2}) {
        Camera camera;
        camera.target_yaw = goal;
        test_turn(camera, Race(), goal);
    }
}

} // namespace

int main()
{
    test_start();
    test_speed();
    test_wheel();
    test_lock();
    test_change_of_direction();
    test_way_of_the_player();
    test_way_of_a_rival();
    test_spray();
    test_camera_height();
    test_camera_turns();
    test_camera_around_the_circle();
}
