#include "require.h"
#include "road_input.h"
#include "road_controller.h"
#include "native_gamepad.h"
#include "setup_keys.h"

int main()
{
    wrf::Setup setup;
    setup.bindings[0] = setup_key_byte(WRF_KEY_C);
    std::array<std::uint8_t, WRF_KEY_COUNT> held{};
    for (auto byte : setup.bindings) held[setup_key(byte)] = 1;
    road::RoadKeyboard keyboard(setup, held);
    require(keyboard.bindings() == road::RoadKeyboard::Bindings{WRF_KEY_C, WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_RIGHT,
                                                                WRF_KEY_ENTER, WRF_KEY_RSHIFT}, "keys of the settings");
    require(keyboard.buttons() == (3u | road::kAccelerate | road::kBrake | road::kLeft | road::kRight),
            "restore remapped driving keys without inheriting jump or fire");
    require(!keyboard.apply({WRF_KEY_C, 1}), "repeated press is not an edge");
    require(!keyboard.apply({WRF_KEY_C, 0}) && keyboard.apply({WRF_KEY_C, 1}),
            "press after release must be a new edge");
    keyboard = road::RoadKeyboard(setup);
    require(keyboard.apply({WRF_KEY_UP, 1}) && keyboard.buttons() == 3u, "a key without a binding does nothing");
    for (int key : {int(WRF_KEY_NONE), int(WRF_KEY_COUNT), int(WRF_PAD_END), 255})
        require(!keyboard.apply({wrf_key(key), 1}) && keyboard.buttons() == 3u, "ignore unknown keys");
    require(keyboard.apply({WRF_KEY_ENTER, 1}) && keyboard.buttons() == (3u | road::kJump), "event-only host fallback");

    GamepadState pad;
    pad.axes[ABS_X] = 3000;
    require(!pad.steering(), "ignore stick drift");
    pad.axes[ABS_X] = -32767;
    require(pad.steering() == -WRF_STEERING_FULL && pad.keys(GamepadMode::Menu)[WRF_KEY_LEFT] &&
            pad.keys(GamepadMode::Setup)[WRF_PAD_LEFT] && !pad.keys(GamepadMode::Race)[WRF_PAD_LEFT],
            "stick navigates menus but is analog only when racing");
    pad.axes[ABS_X] = 16384;
    require(pad.steering() > 0 && pad.steering() < WRF_STEERING_FULL, "partial steering");
    pad.buttons[BTN_A] = pad.buttons[BTN_X] = true;
    pad.axes[ABS_RZ] = 32767;
    pad.axes[ABS_Z] = -32767;
    pad.axes[ABS_HAT0X] = 32767;
    require(pad.keys(GamepadMode::Menu)[WRF_KEY_ENTER], "A confirms in menus");
    keyboard = road::RoadKeyboard(setup);
    const auto send = [&] {
        const auto keys = pad.keys(GamepadMode::Race);
        for (wrf_key key = WRF_PAD_UP; key < WRF_PAD_END; ++key)
            keyboard.apply({key, keys[key]});
    };
    send();
    require(keyboard.buttons() == (3u | road::kJump | road::kFire | road::kAccelerate | road::kRight),
            "pad drives independently of keyboard bindings");
    keyboard.apply({WRF_KEY_C, true});
    pad = {};
    send();
    require(keyboard.buttons() == (3u | road::kAccelerate), "disconnect preserves keyboard throttle");
    keyboard.apply({WRF_KEY_C, false});
    pad.axes[ABS_Z] = 32767;
    send();
    require(keyboard.buttons() == (3u | road::kBrake), "LT brakes without throttle");

    setup.stored_pad_buttons = {WRF_PAD_B, WRF_PAD_LB, WRF_PAD_RT, WRF_PAD_Y};
    keyboard = road::RoadKeyboard(setup);
    require(!keyboard.apply({WRF_PAD_B, WRF_PAD_HELD}) && !keyboard.apply({WRF_PAD_RT, WRF_PAD_HELD}) &&
            keyboard.buttons() == (3u | road::kAccelerate), "carry remapped throttle but not jump");
    pad = {};
    pad.buttons[BTN_SELECT] = true;
    send();
    require(pad.keys(GamepadMode::Menu)[WRF_KEY_ESCAPE] && pad.keys(GamepadMode::Setup)[WRF_PAD_BACK] &&
            keyboard.buttons() == 3u, "Back is distinct from the remappable B");
    pad = {};
    pad.buttons[BTN_START] = true;
    require(pad.keys(GamepadMode::Menu)[WRF_KEY_ESCAPE] && !pad.keys(GamepadMode::Menu)[WRF_KEY_ENTER] &&
            pad.keys(GamepadMode::Race)[WRF_PAD_START], "Start goes back in menus and toggles pause in ROAD");
    pad = {};
    pad.buttons[BTN_B] = pad.buttons[BTN_Y] = true;
    send();
    require(!pad.keys(GamepadMode::Menu)[WRF_KEY_ESCAPE] && !pad.keys(GamepadMode::Menu)[WRF_KEY_ENTER] &&
            pad.keys(GamepadMode::Setup)[WRF_PAD_B] &&
            keyboard.buttons() == (3u | road::kAccelerate | road::kFire),
            "B drives in ROAD without any menu action");
    pad = {};
    pad.buttons[BTN_TL] = true;
    pad.axes[ABS_RZ] = 32767;
    pad.axes[ABS_HAT0X] = -32767;
    send();
    require(keyboard.buttons() == (3u | road::kBrake | road::kJump | road::kLeft),
            "remapped bumper and trigger preserve D-pad steering");

    setup.stored_pad_buttons = {SETUP_PAD_UNBOUND, WRF_PAD_RT, SETUP_PAD_UNBOUND, WRF_PAD_Y};
    keyboard = road::RoadKeyboard(setup);
    keyboard.apply({WRF_PAD_RT, WRF_PAD_HELD});
    keyboard.apply({WRF_PAD_A, true});
    keyboard.apply({WRF_PAD_LT, true});
    require(keyboard.buttons() == (3u | road::kBrake), "empty rows do not restore defaults or swap buttons");
    keyboard.apply({WRF_PAD_UP, true});
    keyboard.apply({WRF_KEY_ENTER, true});
    require(keyboard.buttons() == (3u | road::kBrake | road::kAccelerate | road::kJump),
            "empty pad rows leave D-pad and keyboard controls intact");
}
