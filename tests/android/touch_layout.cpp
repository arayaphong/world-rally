#include "touch_layout.h"
#include "require.h"

#include <cmath>
#include <string>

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
    void press(int finger, int control) { touch.down(finger, mid_x(touch.area(control)), mid_y(touch.area(control))); }
    void slide(int finger, int control) { touch.move(finger, mid_x(touch.area(control)), mid_y(touch.area(control))); }
};

static void check_places(const ScreenShape& shape, bool beside_picture)
{
    const Phone phone(shape);
    const auto picture = picture_area(shape.width, shape.height);
    const int smallest = static_cast<int>(48 * shape.dp);
    for (int control = 0; control < CONTROL_KNOB; ++control) {
        const auto& a = phone.touch.area(control);
        require(a.width >= smallest && a.height >= smallest, "at least 48 dp");
        require(a.x >= shape.left && a.y >= shape.top && a.x + a.width <= shape.width - shape.right &&
                a.y + a.height <= shape.height - shape.bottom, "clear of the camera and on the screen");
        const bool beside = a.x + a.width <= picture.x || a.x >= picture.x + picture.width;
        require(beside || !beside_picture, "beside the picture");
        for (int other = 0; other < CONTROL_KNOB; ++other) {
            const auto& b = phone.touch.area(other);
            const bool same_place = control == other || control == CONTROL_WHEEL || other == CONTROL_WHEEL;
            require(same_place || a.x + a.width <= b.x || b.x + b.width <= a.x || a.y + a.height <= b.y ||
                    b.y + b.height <= a.y, "buttons apart");
        }
    }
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
        phone.touch.down(1, 1496, 672);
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
        Phone phone(turned, true);
        const auto strip = phone.touch.area(CONTROL_WHEEL);
        const auto at = [&](double share) { return static_cast<float>(strip.x + strip.width * (1 + share) / 2); };
        phone.press(1, ACTION_UP);
        phone.touch.down(2, at(.07), mid_y(strip));
        require(phone.input.steering() == 0, "rest zone");
        phone.touch.move(2, at(-.86), mid_y(strip));
        require(phone.input.steering() == -WRF_STEERING_FULL, "full lock before the end");
        require(drain(phone.input) == down(WRF_KEY_UP), "steer while accelerating");
        phone.touch.move(2, 1500, 20);
        require(phone.input.steering() == WRF_STEERING_FULL, "the finger keeps the strip outside it");
        phone.touch.down(3, at(-.86), mid_y(strip));
        require(phone.input.steering() == WRF_STEERING_FULL, "a second finger cannot take it");
        phone.slide(1, ACTION_DOWN);
        require(drain(phone.input) == up(WRF_KEY_UP) + down(WRF_KEY_DOWN), "slide from accelerate to brake");
        phone.press(4, ACTION_WEAPON);
        drain(phone.input);
        phone.touch.release_all();
        require(drain(phone.input) == up(WRF_KEY_DOWN) + up(WRF_KEY_RSHIFT) && phone.input.steering() == 0,
                "a cancelled gesture lets go of everything");
        phone.slide(1, ACTION_UP);
        require(drain(phone.input).empty(), "until the finger lands again");
    }
    {
        // No gap between the buttons: every point between accelerate and brake is one of them.
        Phone phone(pixel);
        const auto gas = phone.touch.area(ACTION_UP), brake = phone.touch.area(ACTION_DOWN);
        for (int y = gas.y; y < brake.y + brake.height; ++y) {
            phone.touch.down(1, mid_x(gas), static_cast<float>(y));
            require(!drain(phone.input).empty(), "no gap");
            phone.touch.up(1);
            drain(phone.input);
        }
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
