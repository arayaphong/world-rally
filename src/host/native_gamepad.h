#pragma once

#include "gamepad_keys.h"
#include <linux/joystick.h>

struct GamepadState {
    std::array<int, ABS_CNT> axes{};
    std::array<bool, KEY_CNT> buttons{};

    GamepadControls controls() const
    {
        GamepadControls pad;
        auto& b = pad.buttons;
        b[WRF_PAD_UP] = buttons[BTN_DPAD_UP] || axes[ABS_HAT0Y] < 0;
        b[WRF_PAD_DOWN] = buttons[BTN_DPAD_DOWN] || axes[ABS_HAT0Y] > 0;
        b[WRF_PAD_LEFT] = buttons[BTN_DPAD_LEFT] || axes[ABS_HAT0X] < 0;
        b[WRF_PAD_RIGHT] = buttons[BTN_DPAD_RIGHT] || axes[ABS_HAT0X] > 0;
        b[WRF_PAD_RT] = axes[ABS_RZ] > 0 || buttons[BTN_TR2];
        b[WRF_PAD_LT] = axes[ABS_Z] > 0 || buttons[BTN_TL2];
        b[WRF_PAD_A] = buttons[BTN_A];
        b[WRF_PAD_B] = buttons[BTN_B];
        b[WRF_PAD_X] = buttons[BTN_X];
        b[WRF_PAD_Y] = buttons[BTN_Y];
        b[WRF_PAD_LB] = buttons[BTN_TL];
        b[WRF_PAD_RB] = buttons[BTN_TR];
        b[WRF_PAD_START] = buttons[BTN_START];
        b[WRF_PAD_BACK] = buttons[BTN_SELECT];
        pad.x = axes[ABS_X] / 32767.0;
        pad.y = axes[ABS_Y] / 32767.0;
        return pad;
    }

    using Keys = GamepadControls::Keys;
    Keys keys(GamepadMode mode) const { return controls().keys(mode); }
    int steering() const { return controls().steering(); }
};
