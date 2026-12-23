#include "require.h"
#include "controller_input.h"
#include "setup_keys.h"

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

int main()
{
    ControllerInput input;
    input.set_action(ACTION_CONFIRM, true);
    input.set_action(ACTION_CONFIRM, true);
    input.set_action(ACTION_CONFIRM, false);
    require(drain(input) == down(WRF_KEY_ENTER) + up(WRF_KEY_ENTER), "menu tap shorter than a frame");
    input.set_action(-1, true);
    input.set_action(ACTION_COUNT, true);
    require(drain(input).empty(), "unknown actions");

    // SETUP: accelerate = C, the other five as delivered.
    const std::uint8_t bindings[] = {
        setup_key_byte(WRF_KEY_C), setup_key_byte(WRF_KEY_DOWN), setup_key_byte(WRF_KEY_LEFT),
        setup_key_byte(WRF_KEY_RIGHT), setup_key_byte(WRF_KEY_ENTER), setup_key_byte(WRF_KEY_RSHIFT)
    };
    input.use_bindings(bindings);
    input.set_action(ACTION_UP, true);
    require(drain(input) == down(WRF_KEY_C) + down(WRF_KEY_UP), "remapped key plus the pause menu arrow");
    input.use_bindings(nullptr);
    input.set_action(ACTION_UP, false);
    require(drain(input) == up(WRF_KEY_C) + up(WRF_KEY_UP), "release what was pressed before the scene changed");

    input.use_bindings(bindings);
    GamepadState pad;
    pad.x = .1;
    input.set_gamepad(&pad);
    require(input.steering() == 0, "stick dead zone");
    pad.x = -.95;
    pad.buttons[7] = true; // right trigger
    input.set_gamepad(&pad);
    require(input.steering() == -WRF_STEERING_FULL, "full left before the rim");
    require(drain(input) == down(WRF_KEY_C) + down(WRF_KEY_UP), "the stick steers without the arrow keys");
    input.set_slider(.5);
    require(input.steering() == WRF_STEERING_FULL / 2, "the slider wins over the stick");
    input.set_slider(0);
    input.set_gamepad(nullptr);
    require(input.steering() == 0 && drain(input) == up(WRF_KEY_C) + up(WRF_KEY_UP), "unplugged gamepad");

    input.use_bindings(nullptr);
    pad = {};
    pad.y = 1;
    input.set_gamepad(&pad);
    require(drain(input) == down(WRF_KEY_DOWN), "the stick moves in menus");
    input.set_slider(1);
    input.release_keys();
    require(input.steering() == 0 && drain(input) == up(WRF_KEY_DOWN), "release everything on focus loss");
}
