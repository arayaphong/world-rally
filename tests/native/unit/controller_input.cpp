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
    // The pad sends its own buttons in a race, whatever the keyboard bindings are.
    GamepadControls pad;
    input.set_gamepad(&pad, GamepadMode::Race);
    pad.x = .1;
    input.set_gamepad(&pad, GamepadMode::Race);
    require(input.steering() == 0, "stick dead zone");
    pad.x = -.95;
    pad.buttons[WRF_PAD_RT] = true;
    input.set_gamepad(&pad, GamepadMode::Race);
    require(input.steering() == -WRF_STEERING_FULL, "full left before the rim");
    require(drain(input) == down(WRF_PAD_RT), "the stick steers without the arrow keys");
    input.set_slider(.5);
    require(input.steering() == WRF_STEERING_FULL / 2, "the slider wins over the stick");
    input.set_slider(0);
    input.set_gamepad(nullptr, GamepadMode::Race);
    require(input.steering() == 0 && drain(input) == up(WRF_PAD_RT), "unplugged gamepad");

    // Menus: A confirms, Start and Back go back, B does nothing.
    input.use_bindings(nullptr);
    pad = {};
    pad.buttons[WRF_PAD_A] = true;
    input.set_gamepad(&pad, GamepadMode::Race);
    input.set_gamepad(&pad, GamepadMode::Menu);
    require(drain(input).empty(), "A held from the race does not confirm");
    pad.buttons[WRF_PAD_A] = false;
    input.set_gamepad(&pad, GamepadMode::Menu);
    const auto tap = [&](wrf_key button) {
        pad.buttons[button] = true;
        input.set_gamepad(&pad, GamepadMode::Menu);
        pad.buttons[button] = false;
        input.set_gamepad(&pad, GamepadMode::Menu);
        return drain(input);
    };
    require(tap(WRF_PAD_A) == down(WRF_KEY_ENTER) + up(WRF_KEY_ENTER), "A confirms");
    require(tap(WRF_PAD_START) == down(WRF_KEY_ESCAPE) + up(WRF_KEY_ESCAPE) &&
            tap(WRF_PAD_BACK) == down(WRF_KEY_ESCAPE) + up(WRF_KEY_ESCAPE), "Start and Back go back");
    require(tap(WRF_PAD_B).empty(), "B does nothing in menus");
    pad.y = 1;
    input.set_gamepad(&pad, GamepadMode::Menu);
    require(drain(input) == down(WRF_KEY_DOWN), "the stick moves in menus");
    input.key(WRF_KEY_DOWN, true);
    input.set_slider(1);
    input.release_keys();
    require(input.steering() == 0 && drain(input).empty(), "the stick still holds the released key");
    input.set_gamepad(nullptr, GamepadMode::Menu);
    require(drain(input) == up(WRF_KEY_DOWN), "release after the last holder");
}
