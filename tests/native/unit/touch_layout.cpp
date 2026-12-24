#include "touch_layout.h"
#include "require.h"

#include <cmath>
#include <string>
#include <utility>
#include <vector>

// Everything queued so far, such as "+5 -5".
static std::string drain(ControllerInput& input)
{
    std::string text;
    for (wrf_key_event event{}; input.next(event);)
        text += (event.pressed ? "+" : "-") + std::to_string(event.key) + " ";
    return text;
}
static std::string down(wrf_key key) { return "+" + std::to_string(key) + " "; }
static std::string up(wrf_key key) { return "-" + std::to_string(key) + " "; }
static float mid_x(const Area& a) { return a.x + a.width / 2.f; }
static float mid_y(const Area& a) { return a.y + a.height / 2.f; }

struct Phone {
    ControllerInput input;
    TouchLayout touch{input};
    explicit Phone(const ScreenShape& shape, bool driving = false)
    {
        touch.set_screen(shape);
        touch.set_driving(driving);
    }
    std::int64_t clock = 0; // milliseconds
    void down(int finger, float x, float y) { touch.down(finger, x, y, clock); }
    // Get there after this many milliseconds.
    void move(int finger, float x, float y, int after = 16) { touch.move(finger, x, y, clock += after); }
    // Get there from another point at an even speed, with an event every 8 ms as on a real screen.
    void drag(int finger, float x0, float y0, float x1, float y1, int duration)
    {
        for (int t = 8; t < duration; t += 8)
            move(finger, x0 + (x1 - x0) * t / duration, y0 + (y1 - y0) * t / duration, 8);
        move(finger, x1, y1, 8);
    }
    void press(int finger, int control) { down(finger, mid_x(touch.area(control)), mid_y(touch.area(control))); }
    void slide(int finger, int control) { move(finger, mid_x(touch.area(control)), mid_y(touch.area(control))); }
    // The middle of the floating pad, or a point off the screen without one.
    std::pair<int, int> pad() const
    {
        for (const auto& s : touch.sprites())
            if (s.control == CONTROL_GAS) return {s.area.x + s.area.width / 2, s.area.y + s.area.height / 2};
        return {-1, -1};
    }
    bool lit(int control) const
    {
        for (const auto& s : touch.sprites()) if (s.control == control) return s.pressed;
        return false;
    }
};

static void check_places(const ScreenShape& shape, bool beside_picture)
{
    const Phone phone(shape);
    const auto picture = shape.picture.width ? shape.picture : picture_area(shape.width, shape.height);
    const bool upright = shape.height > shape.width;
    const int smallest = static_cast<int>(48 * shape.dp);
    const std::vector<int> menu{ACTION_PAUSE, ACTION_LEFT, ACTION_RIGHT, ACTION_UP, ACTION_DOWN, ACTION_CONFIRM};
    const std::vector<int> race{ACTION_PAUSE, CONTROL_WHEEL, CONTROL_BRAKE};
    for (const auto& controls : {menu, race}) {
        for (const int control : controls) {
            const auto& a = phone.touch.area(control);
            require(a.width >= smallest && a.height >= smallest, "at least 48 dp");
            require(a.x >= shape.left && a.y >= shape.top && a.x + a.width <= shape.width - shape.right &&
                    a.y + a.height <= shape.height - shape.bottom, "clear of the camera and on the screen");
            const bool beside = a.x + a.width <= picture.x || a.x >= picture.x + picture.width ||
                                a.y >= picture.y + picture.height;
            require(beside || !beside_picture, "beside the picture");
            for (const int other : controls) {
                const auto& b = phone.touch.area(other);
                // Confirm covers the inner ends of up and down.
                const bool same_place = control == other || control == ACTION_CONFIRM || other == ACTION_CONFIRM;
                require(same_place || a.x + a.width <= b.x || b.x + b.width <= a.x || a.y + a.height <= b.y ||
                        b.y + b.height <= a.y, "buttons apart");
            }
        }
    }
    const auto &brake = phone.touch.area(CONTROL_BRAKE), &pause = phone.touch.area(ACTION_PAUSE);
    require(shape.width - shape.right - brake.x - brake.width == pause.x - shape.left &&
            shape.height - shape.bottom - brake.y - brake.height == pause.y - (upright ? picture.y + picture.height : shape.top), "opposite corners");
}

int main()
{
    // Pixel 11 Pro XL with the camera on either side, a smaller tall phone, a 16:9 phone and a tablet.
    const ScreenShape pixel{2992, 1344, 200, 0, 0, 0, 3}, turned{2992, 1344, 0, 0, 200, 0, 3};
    check_places(pixel, true);
    check_places(turned, true);
    check_places({2404, 1080, 0, 0, 0, 0, 2.625f}, true);
    check_places({1280, 720, 0, 0, 0, 0, 2}, false);
    check_places({2560, 1600, 0, 0, 0, 0, 2}, false);
    // Browsers show the picture wider, and at the top of an upright phone.
    check_places({2745, 1236, 0, 0, 0, 0, 3, {384, 0, 1978, 1236}}, true);
    check_places({1179, 1992, 0, 0, 0, 0, 3, {0, 0, 1179, 737}}, true);
    check_places({2360, 1640, 0, 0, 0, 0, 2, {0, 82, 2360, 1475}}, false);

    {
        Phone phone({1179, 1992, 0, 0, 0, 0, 3, {0, 0, 1179, 737}}, true);
        phone.down(1, 900, 700);
        phone.down(2, 200, 700);
        require(drain(phone.input).empty() && phone.pad().first < 0 && phone.input.steering() == 0,
                "the picture is no button on an upright phone");
        phone.down(1, 900, 800);
        phone.down(2, 100, 1500);
        require(drain(phone.input) == down(WRF_KEY_UP) && phone.pad().second == 800 && phone.input.steering() < 0,
                "below it both thumbs drive");
    }
    {
        Phone phone(pixel);
        phone.press(1, ACTION_CONFIRM);
        phone.touch.up(1);
        require(drain(phone.input) == down(WRF_KEY_ENTER) + up(WRF_KEY_ENTER), "tap shorter than a frame");
        phone.press(1, ACTION_LEFT);
        phone.slide(1, ACTION_RIGHT);
        phone.touch.up(1);
        require(drain(phone.input) == down(WRF_KEY_LEFT) + up(WRF_KEY_LEFT) + down(WRF_KEY_RIGHT) + up(WRF_KEY_RIGHT),
                "slide between the menu arrows");
        phone.down(1, 1496, 672);
        phone.slide(1, ACTION_UP);
        require(drain(phone.input).empty(), "a finger from the picture presses nothing");
        // Two fingers on one button: the first to leave does not release it.
        phone.press(2, ACTION_UP);
        phone.press(3, ACTION_UP);
        phone.touch.up(2);
        require(drain(phone.input) == down(WRF_KEY_UP), "still held");
        phone.touch.up(3);
        require(drain(phone.input) == up(WRF_KEY_UP), "last finger releases");
    }
    {
        // Steering, over the full height of the screen.
        Phone phone(turned, true);
        const auto strip = phone.touch.area(CONTROL_WHEEL);
        const auto at = [&](double share) { return static_cast<float>(strip.x + strip.width * (1 + share) / 2); };
        for (const float y : {250.f, mid_y(strip), 1340.f}) {
            phone.down(2, at(.07), y);
            require(phone.input.steering() == 0, "rest zone");
            phone.move(2, at(-.86), y);
            require(phone.input.steering() == -WRF_STEERING_FULL, "full lock before the end");
            phone.touch.up(2);
            require(phone.input.steering() == 0, "straight on");
        }
        // The strip follows the thumb up and down, and its centre stays. A sweep across it changes sides at once.
        const auto shown = [&] {
            for (const auto& s : phone.touch.sprites()) if (s.control == CONTROL_WHEEL) return s.area;
            return Area{};
        };
        phone.down(2, at(-.9), 700);
        const int before = shown().y;
        phone.drag(2, at(-.9), 700, at(.9), 600, 80);
        require(phone.input.steering() == WRF_STEERING_FULL, "sweep from left to right");
        require(shown().y == before - 100 && shown().x == strip.x, "up and down only");
        phone.touch.up(2);
        require(shown().y == before - 100, "it stays where the thumb was");
        for (const float y : {0.f, 1343.f}) {
            phone.down(2, at(.5), std::max(y, 250.f));
            phone.move(2, at(.5), y);
            const auto a = shown(), pause = phone.touch.area(ACTION_PAUSE);
            require(a.y >= pause.y + pause.height && a.y + a.height <= turned.height, "on the screen and off the pause button");
            phone.touch.up(2);
        }
        phone.down(1, 2400, 600);
        phone.down(2, at(.86), 1300);
        phone.move(2, at(.86), 60);
        require(drain(phone.input) == down(WRF_KEY_UP), "steering across the pause button does not pause");
        phone.move(2, 1500, 20);
        require(phone.input.steering() == WRF_STEERING_FULL, "the finger keeps the strip outside it");
        phone.down(3, at(-.86), mid_y(strip));
        require(phone.input.steering() == WRF_STEERING_FULL, "a second finger cannot take it");
        phone.touch.release_all();
        require(drain(phone.input) == up(WRF_KEY_UP) && phone.input.steering() == 0,
                "a cancelled gesture lets go of everything");
        phone.move(1, 2400, 700);
        require(drain(phone.input).empty(), "until the finger lands again");
        phone.down(1, mid_x(phone.touch.area(ACTION_PAUSE)), mid_y(phone.touch.area(ACTION_PAUSE)));
        require(drain(phone.input) == down(WRF_KEY_ESCAPE) && phone.input.steering() == 0, "pause does not steer");
    }
    const auto jump = down(WRF_KEY_ENTER) + up(WRF_KEY_ENTER), fire = down(WRF_KEY_RSHIFT) + up(WRF_KEY_RSHIFT);
    {
        // A touch anywhere on the right half accelerates at once, except on the brake.
        Phone phone(pixel, true);
        const auto brake = phone.touch.area(CONTROL_BRAKE);
        require(phone.pad().first == -1, "no pad without a thumb");
        for (int y = 0; y < pixel.height; y += 8) {
            for (int x = pixel.width / 2; x < pixel.width; x += 8) {
                const bool on_brake = x >= brake.x && x < brake.x + brake.width && y >= brake.y && y < brake.y + brake.height;
                phone.down(1, static_cast<float>(x), static_cast<float>(y));
                require(drain(phone.input) == down(on_brake ? WRF_KEY_DOWN : WRF_KEY_UP), "gas or brake");
                require(on_brake || phone.pad() == std::make_pair(x, y), "the pad is under the thumb");
                phone.touch.up(1);
                require(drain(phone.input) == up(on_brake ? WRF_KEY_DOWN : WRF_KEY_UP) && phone.pad().first == -1, "lifted");
            }
        }
        phone.down(1, 1400, 600);
        require(drain(phone.input).empty(), "nothing on the left half of the picture");
    }
    {
        // dp is 3, so a push covers 72 pixels within 80 ms.
        Phone phone(pixel, true);
        phone.down(1, 2200, 700);
        drain(phone.input);
        phone.drag(1, 2200, 700, 2300, 200, 1500);
        phone.drag(1, 2300, 200, 1700, 900, 1500);
        phone.move(1, 1702, 898, 4000);
        require(drain(phone.input).empty() && phone.pad() == std::make_pair(1702, 898), "the pad follows a slow thumb");

        phone.drag(1, 1702, 898, 1710, 700, 90);
        require(drain(phone.input) == jump && phone.lit(CONTROL_JUMP), "a fast push up jumps once and keeps accelerating");
        require(phone.pad().second > 860, "and the pad stays");
        phone.drag(1, 1710, 700, 1640, 600, 60);
        phone.move(1, 1640, 604, 2000);
        require(drain(phone.input).empty() && phone.lit(CONTROL_JUMP), "still the same push");
        phone.drag(1, 1640, 604, 1690, 890, 60);
        require(drain(phone.input).empty() && !phone.lit(CONTROL_JUMP) && phone.pad() == std::make_pair(1690, 890),
                "coming back fast ends it, does nothing else, and the pad follows again");
        for (int i = 0; i < 3; ++i) {
            phone.drag(1, 1690, 890, 1690, 750, 50);
            phone.drag(1, 1690, 750, 1690, 890, 50);
        }
        require(drain(phone.input) == jump + jump + jump, "jump again and again without lifting");

        phone.drag(1, 1690, 890, 1500, 860, 80);
        require(drain(phone.input) == fire && phone.lit(ACTION_WEAPON), "a fast push to the left fires, also past the middle");
        phone.drag(1, 1500, 860, 1690, 890, 80);
        require(!phone.lit(ACTION_WEAPON), "and back");
        phone.drag(1, 1690, 890, 1690, 1200, 60);
        phone.drag(1, 1690, 1200, 2100, 1210, 60);
        require(drain(phone.input).empty() && phone.pad() == std::make_pair(2100, 1210), "down and right only move the pad");
        const auto brake = phone.touch.area(CONTROL_BRAKE);
        phone.drag(1, 2100, 1210, mid_x(brake), mid_y(brake), 200);
        require(drain(phone.input).empty(), "a thumb that slides onto the brake does not brake");
        phone.touch.up(1);
        require(drain(phone.input) == up(WRF_KEY_UP), "lifting lets the car roll");

        // The speed counts, not the number of events: one late event after a dropped frame, or a push after a rest.
        phone.down(1, 2200, 700);
        drain(phone.input);
        phone.move(1, 2200, 600, 40);
        require(drain(phone.input) == jump, "a push in a single event");
        phone.move(1, 2200, 700);
        phone.move(1, 2200, 701, 3000);
        phone.drag(1, 2200, 701, 2200, 601, 64);
        require(drain(phone.input) == jump, "a push after a rest");
        phone.touch.release_all();
        drain(phone.input);

        // A thumb trembling or rolling on the glass is not a push.
        phone.down(1, 2200, 700);
        drain(phone.input);
        for (int i = 0; i < 100; ++i) phone.move(1, 2200.f + i % 3 * 12, 700.f + i % 5 * 12, 8);
        require(drain(phone.input).empty(), "trembling");
        phone.touch.release_all();
        drain(phone.input);
    }
    {
        // Sweeping from one button to the other, at any speed and without the way back to the middle.
        Phone phone(pixel, true);
        const auto start = [&](float dx, float dy) {
            phone.touch.release_all();
            phone.down(1, 2200, 700);
            drain(phone.input);
            phone.drag(1, 2200, 700, 2200 + dx, 700 + dy, 60);
        };
        const auto arc = [&](double from, double to, float radius, int duration) { // degrees above the left
            for (int t = 8; t <= duration; t += 8) {
                const double angle = (from + (to - from) * t / duration) * 3.14159265358979 / 180;
                phone.move(1, 2200 - radius * std::cos(angle), 700 - radius * std::sin(angle), 8);
            }
        };
        for (const int duration : {80, 1600}) {
            start(-200, 0);
            require(drain(phone.input) == fire && phone.lit(ACTION_WEAPON), "fire first");
            arc(0, 90, 200, duration);
            require(drain(phone.input) == jump && phone.lit(CONTROL_JUMP) && !phone.lit(ACTION_WEAPON), "then sweep up to jump");
            require(phone.pad() == std::make_pair(2200, 700), "the pad stays during a sweep");
            phone.move(1, 2200, 500, 3000);
            require(drain(phone.input).empty(), "resting on a button does nothing more");
            arc(90, 0, 200, duration);
            require(drain(phone.input) == fire && phone.lit(ACTION_WEAPON), "sweep back to fire again");
            arc(0, 90, 200, duration);
            require(drain(phone.input) == jump, "and to jump again");
            phone.drag(1, 2200, 500, 2200, 700, duration);
            require(drain(phone.input).empty() && !phone.lit(CONTROL_JUMP), "the middle ends it");
        }
        // Straight across, past the middle at less than half of the way out.
        start(-300, 0);
        phone.drag(1, 1900, 700, 2200, 580, 300);
        require(drain(phone.input) == fire + jump, "a sweep that cuts the corner");
        start(0, -300);
        phone.drag(1, 2200, 400, 2080, 700, 300);
        require(drain(phone.input) == jump + fire, "and the other way");
        // A thumb on the diagonal between the two.
        start(-200, 0);
        for (int i = 0; i < 50; ++i) arc(i % 2 ? 50 : 40, i % 2 ? 40 : 50, 200, 40);
        require(drain(phone.input) == fire, "trembling between the buttons stays on the first");
        arc(40, 60, 200, 40);
        for (int i = 0; i < 50; ++i) arc(i % 2 ? 50 : 40, i % 2 ? 40 : 50, 200, 40);
        require(drain(phone.input) == jump, "and on the second");
        // Returning a little above or beside the middle is still only returning.
        start(-200, 0);
        phone.drag(1, 2000, 700, 2200, 650, 200);
        phone.drag(1, 2200, 650, 2200, 700, 200);
        require(drain(phone.input) == fire && !phone.lit(ACTION_WEAPON) && !phone.lit(CONTROL_JUMP), "a loose return");
        require(phone.touch.holding(ACTION_UP), "accelerating all the time");
    }
    {
        // The brake under another finger wins, and gives way to the thumb that still accelerates.
        Phone phone(pixel, true);
        phone.down(1, 2200, 700);
        phone.press(2, CONTROL_BRAKE);
        phone.move(2, 2300, 900);
        require(drain(phone.input) == down(WRF_KEY_UP) + up(WRF_KEY_UP) + down(WRF_KEY_DOWN), "brake");
        phone.touch.up(2);
        require(drain(phone.input) == up(WRF_KEY_DOWN) + down(WRF_KEY_UP), "accelerate again");

        // The pause menu and the result take over. The thumb that was driving chooses nothing.
        phone.touch.set_driving(false);
        phone.move(1, 2200, 400);
        phone.slide(1, ACTION_CONFIRM);
        require(drain(phone.input) == up(WRF_KEY_UP) && phone.pad().first == -1, "the driving thumb lets go");
        phone.touch.up(1);
        phone.press(1, ACTION_DOWN);
        phone.slide(1, ACTION_CONFIRM);
        phone.touch.up(1);
        phone.press(1, ACTION_CONFIRM);
        require(drain(phone.input) == down(WRF_KEY_DOWN) + up(WRF_KEY_DOWN) + down(WRF_KEY_ENTER), "menus do not drag");
        phone.touch.set_driving(true);
        require(drain(phone.input) == up(WRF_KEY_ENTER) + down(WRF_KEY_UP), "and a thumb left there drives on");
        const auto confirm = phone.touch.area(ACTION_CONFIRM);
        phone.move(1, mid_x(confirm) + 2, mid_y(confirm), 5000);
        phone.drag(1, mid_x(confirm) + 2, mid_y(confirm), mid_x(confirm), mid_y(confirm) - 200, 60);
        require(drain(phone.input) == jump, "and can jump");
        phone.touch.release_all();
        phone.touch.set_driving(false);
        const auto brake = phone.touch.area(CONTROL_BRAKE);
        phone.down(1, mid_x(brake), mid_y(brake));
        phone.touch.set_driving(true);
        require(!phone.touch.holding(ACTION_DOWN) && !phone.touch.holding(ACTION_UP), "but does not start with the brake");
    }
    {
        Phone phone(pixel);
        phone.press(1, ACTION_RIGHT);
        drain(phone.input);
        phone.touch.set_driving(true);
        require(drain(phone.input) == up(WRF_KEY_RIGHT) && phone.input.steering() > 0, "a waiting thumb steers");
        phone.touch.set_driving(false);
        require(drain(phone.input).empty() && phone.input.steering() == 0, "and presses nothing after the race");
        phone.press(2, ACTION_UP);
        drain(phone.input);
        phone.touch.take_changed();
        require(!phone.touch.set_screen(pixel) && !phone.touch.take_changed(), "same screen");
        require(phone.touch.set_screen(turned) && drain(phone.input) == up(WRF_KEY_UP), "turned over");
    }
}
