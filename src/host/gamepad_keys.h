#pragma once

#include "native_frontend.h"

#include <algorithm>
#include <array>
#include <cmath>

// Buttons and left stick of an Xbox layout pad, which every platform turns into the same keys.
struct GamepadControls {
    using Keys = std::array<bool, WRF_PAD_END>;

    Keys buttons{};      // indexed by WRF_PAD_*, D-pad included
    double x = 0, y = 0; // -1 to 1

    std::int32_t steering() const
    {
        // Ignore a stick that does not rest at zero, and reach full lock before its rim.
        const double travel = std::clamp((std::abs(x) - .12) / (.95 - .12), 0., 1.);
        return static_cast<std::int32_t>(std::lround(std::copysign(travel * double(WRF_STEERING_FULL), x)));
    }

    // False for a pad that lies on the table, whose stick may be a little off.
    bool in_use() const
    {
        return steering() || std::abs(y) > .5 ||
               std::any_of(buttons.begin(), buttons.end(), [](bool held) { return held; });
    }

    // Menus read keyboard keys. SETUP and ROAD read the buttons themselves.
    Keys keys(GamepadMode mode) const
    {
        Keys held = buttons;
        if (mode != GamepadMode::Race) {
            held[WRF_PAD_UP] |= y < -.5;
            held[WRF_PAD_DOWN] |= y > .5;
            held[WRF_PAD_LEFT] |= x < -.5;
            held[WRF_PAD_RIGHT] |= x > .5;
        }
        if (mode != GamepadMode::Menu) return held;
        Keys menu{};
        menu[WRF_KEY_UP] = held[WRF_PAD_UP];
        menu[WRF_KEY_DOWN] = held[WRF_PAD_DOWN];
        menu[WRF_KEY_LEFT] = held[WRF_PAD_LEFT];
        menu[WRF_KEY_RIGHT] = held[WRF_PAD_RIGHT];
        menu[WRF_KEY_ENTER] = held[WRF_PAD_A];
        menu[WRF_KEY_ESCAPE] = held[WRF_PAD_START] || held[WRF_PAD_BACK];
        return menu;
    }
};

// Turns the held buttons into key events.
class GamepadKeys {
public:
    bool holds(wrf_key key) const { return held[key]; }

    // entering: the mode or the focus just changed. Buttons held since before must not
    // press again in a menu, and ROAD alone knows which of them are throttle and brake.
    template<class Send>
    void update(GamepadControls::Keys now, GamepadMode mode, bool entering, Send send)
    {
        if (entering) blocked = mode == GamepadMode::Race ? GamepadControls::Keys{} : now;
        for (wrf_key key = 1; key < WRF_PAD_END; ++key) {
            if (!now[key]) blocked[key] = false;
            if (blocked[key]) now[key] = false;
            if (now[key] == held[key]) continue;
            if (key >= WRF_PAD_UP && mode == GamepadMode::Menu) continue;
            wrf_key_event event{key, now[key]};
            if (entering && now[key]) event.pressed = WRF_PAD_HELD;
            send(event);
        }
        held = now;
    }

private:
    GamepadControls::Keys held{}, blocked{};
};
