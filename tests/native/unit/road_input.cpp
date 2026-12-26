#include "require.h"
#include "road_input.h"
#include "road_controller.h"
#include "native_gamepad.h"

int main()
{
    wrf_host_v2 host{};
    host.abi_version = WRF_SCENE_ABI_V3;
    host.struct_size = sizeof(host);
    wrf_host_with_keys extended{};
    extended.base.struct_size = sizeof(extended);
    const road::RoadKeyboard::Bindings bindings{
        WRF_KEY_C, WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_RIGHT, WRF_KEY_ENTER, WRF_KEY_RSHIFT
    };
    uint8_t cfg[SETUP_SIZE]{};
    for (auto key : bindings) extended.held[key] = 1;
    road::RoadKeyboard keyboard;
    keyboard.restore(extended.base, bindings, cfg);
    require(keyboard.buttons(bindings) ==
                (3u | road::kAccelerate | road::kBrake | road::kLeft | road::kRight),
            "restore remapped driving keys without inheriting jump or fire");
    require(!keyboard.apply({WRF_KEY_C, 1}), "repeated press is not an edge");
    require(!keyboard.apply({WRF_KEY_C, 0}) && keyboard.apply({WRF_KEY_C, 1}),
            "press after release must be a new edge");
    keyboard.restore(host, bindings, cfg);
    require(keyboard.buttons(bindings) == 3u && keyboard.apply({WRF_KEY_ENTER, 1}) &&
            (keyboard.buttons(bindings) & road::kJump), "event-only host fallback");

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
    keyboard.restore(host, bindings, cfg);
    const auto send = [&] {
        const auto keys = pad.keys(GamepadMode::Race);
        for (wrf_key key = WRF_PAD_UP; key < WRF_PAD_END; ++key)
            keyboard.apply({key, keys[key]});
    };
    send();
    require(keyboard.buttons(bindings) == (3u | road::kJump | road::kFire | road::kAccelerate | road::kRight),
            "pad drives independently of keyboard bindings");
    keyboard.apply({WRF_KEY_C, true});
    pad = {};
    send();
    require(keyboard.buttons(bindings) == (3u | road::kAccelerate), "disconnect preserves keyboard throttle");
    keyboard.apply({WRF_KEY_C, false});
    pad.axes[ABS_Z] = 32767;
    send();
    require(keyboard.buttons(bindings) == (3u | road::kBrake), "LT brakes without throttle");

    cfg[SETUP_PAD_BINDINGS] = WRF_PAD_B;
    cfg[SETUP_PAD_BINDINGS + 1] = WRF_PAD_LB;
    cfg[SETUP_PAD_BINDINGS + 2] = WRF_PAD_RT;
    cfg[SETUP_PAD_BINDINGS + 3] = WRF_PAD_Y;
    keyboard.restore(host, bindings, cfg);
    require(!keyboard.apply({WRF_PAD_B, WRF_PAD_HELD}) && !keyboard.apply({WRF_PAD_RT, WRF_PAD_HELD}) &&
            keyboard.buttons(bindings) == (3u | road::kAccelerate), "carry remapped throttle but not jump");
    pad = {};
    pad.buttons[BTN_SELECT] = true;
    send();
    require(pad.keys(GamepadMode::Menu)[WRF_KEY_ESCAPE] && pad.keys(GamepadMode::Setup)[WRF_PAD_BACK] &&
            keyboard.buttons(bindings) == 3u, "Back is distinct from the remappable B");
    pad = {};
    pad.buttons[BTN_START] = true;
    require(pad.keys(GamepadMode::Menu)[WRF_KEY_ESCAPE] && !pad.keys(GamepadMode::Menu)[WRF_KEY_ENTER] &&
            pad.keys(GamepadMode::Race)[WRF_PAD_START], "Start goes back in menus and toggles pause in ROAD");
    pad = {};
    pad.buttons[BTN_B] = pad.buttons[BTN_Y] = true;
    send();
    require(!pad.keys(GamepadMode::Menu)[WRF_KEY_ESCAPE] && !pad.keys(GamepadMode::Menu)[WRF_KEY_ENTER] &&
            pad.keys(GamepadMode::Setup)[WRF_PAD_B] &&
            keyboard.buttons(bindings) == (3u | road::kAccelerate | road::kFire),
            "B drives in ROAD without any menu action");
    pad = {};
    pad.buttons[BTN_TL] = true;
    pad.axes[ABS_RZ] = 32767;
    pad.axes[ABS_HAT0X] = -32767;
    send();
    require(keyboard.buttons(bindings) == (3u | road::kBrake | road::kJump | road::kLeft),
            "remapped bumper and trigger preserve D-pad steering");

    cfg[SETUP_PAD_BINDINGS + int(SETUP_PAD_ACCELERATE)] = SETUP_PAD_UNBOUND;
    cfg[SETUP_PAD_BINDINGS + int(SETUP_PAD_BRAKE)] = WRF_PAD_RT;
    cfg[SETUP_PAD_BINDINGS + int(SETUP_PAD_JUMP)] = SETUP_PAD_UNBOUND;
    keyboard.restore(host, bindings, cfg);
    keyboard.apply({WRF_PAD_RT, WRF_PAD_HELD});
    keyboard.apply({WRF_PAD_A, true});
    keyboard.apply({WRF_PAD_LT, true});
    require(keyboard.buttons(bindings) == (3u | road::kBrake), "empty rows do not restore defaults or swap buttons");
    keyboard.apply({WRF_PAD_UP, true});
    keyboard.apply({WRF_KEY_ENTER, true});
    require(keyboard.buttons(bindings) == (3u | road::kBrake | road::kAccelerate | road::kJump),
            "empty pad rows leave D-pad and keyboard controls intact");
}
