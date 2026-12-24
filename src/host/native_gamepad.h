#pragma once

#include "native_frontend.h"
#include <linux/joystick.h>
#include <algorithm>
#include <array>
#include <cmath>

struct GamepadState {
    std::array<int, ABS_CNT> axes{};
    std::array<bool, KEY_CNT> buttons{};

    int steering() const
    {
        const double x = axes[ABS_X] / 32767.0;
        const double travel = std::clamp((std::abs(x) - .12) / (.95 - .12), 0., 1.);
        return std::lround(std::copysign(travel * WRF_STEERING_FULL, x));
    }

    using Keys = std::array<bool, WRF_PAD_END>;
    Keys keys(GamepadMode mode) const
    {
        Keys held{};
        const bool navigate = mode != GamepadMode::Race;
        const bool up = buttons[BTN_DPAD_UP] || axes[ABS_HAT0Y] < 0 || (navigate && axes[ABS_Y] < -16384);
        const bool down = buttons[BTN_DPAD_DOWN] || axes[ABS_HAT0Y] > 0 || (navigate && axes[ABS_Y] > 16384);
        const bool left = buttons[BTN_DPAD_LEFT] || axes[ABS_HAT0X] < 0 || (navigate && axes[ABS_X] < -16384);
        const bool right = buttons[BTN_DPAD_RIGHT] || axes[ABS_HAT0X] > 0 || (navigate && axes[ABS_X] > 16384);
        if (mode == GamepadMode::Menu) {
            held[WRF_KEY_UP] = up;
            held[WRF_KEY_DOWN] = down;
            held[WRF_KEY_LEFT] = left;
            held[WRF_KEY_RIGHT] = right;
            held[WRF_KEY_ENTER] = buttons[BTN_A];
            held[WRF_KEY_ESCAPE] = buttons[BTN_START] || buttons[BTN_SELECT];
        } else {
            held[WRF_PAD_UP] = up;
            held[WRF_PAD_DOWN] = down;
            held[WRF_PAD_LEFT] = left;
            held[WRF_PAD_RIGHT] = right;
            held[WRF_PAD_RT] = axes[ABS_RZ] > 0 || buttons[BTN_TR2];
            held[WRF_PAD_LT] = axes[ABS_Z] > 0 || buttons[BTN_TL2];
            held[WRF_PAD_A] = buttons[BTN_A];
            held[WRF_PAD_B] = buttons[BTN_B];
            held[WRF_PAD_X] = buttons[BTN_X];
            held[WRF_PAD_Y] = buttons[BTN_Y];
            held[WRF_PAD_LB] = buttons[BTN_TL];
            held[WRF_PAD_RB] = buttons[BTN_TR];
            held[WRF_PAD_START] = buttons[BTN_START];
            held[WRF_PAD_BACK] = buttons[BTN_SELECT];
        }
        return held;
    }
};
