#include "controller_input.h"
#include "setup_keys.h"

#include <algorithm>
#include <cmath>

void ControllerInput::key(wrf_key key, bool pressed)
{
    if (key == WRF_KEY_NONE || key >= WRF_KEY_COUNT || held[key] == pressed) return;
    held[key] = pressed;
    events.push_back({key, pressed});
}

void ControllerInput::release_keys()
{
    slider = 0;
    for (auto& keys : action_keys) keys.clear();
    for (unsigned i = 0; i < WRF_KEY_COUNT; ++i) key(static_cast<wrf_key>(i), false);
}

bool ControllerInput::next(wrf_key_event& event)
{
    if (events.empty()) return false;
    event = events.front();
    events.pop_front();
    return true;
}

void ControllerInput::set_slider(double position)
{
    slider = std::clamp(position, -1., 1.);
}

std::int32_t ControllerInput::steering() const
{
    return static_cast<std::int32_t>(std::lround((slider != 0 ? slider : stick) * WRF_STEERING_FULL));
}

void ControllerInput::use_bindings(const std::uint8_t* setup_bindings)
{
    driving = setup_bindings != nullptr;
    if (driving) std::copy_n(setup_bindings, bindings.size(), bindings.begin());
}

void ControllerInput::set_action(int action, bool pressed)
{
    if (action < 0 || action >= ACTION_COUNT) return;
    auto& keys = action_keys[action];
    if (!pressed) {
        // Release what this button pressed, even if the scene changed meanwhile.
        for (const auto k : keys) key(k, false);
        keys.clear();
        return;
    }
    if (!keys.empty()) return;
    static constexpr wrf_key menu_keys[] = {
        WRF_KEY_UP, WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_RIGHT, WRF_KEY_ENTER, WRF_KEY_RSHIFT, WRF_KEY_ESCAPE
    };
    const auto menu = menu_keys[action];
    bool menu_is_bound = false;
    if (driving && action < static_cast<int>(bindings.size())) {
        for (const auto byte : bindings) menu_is_bound |= setup_key(byte) == menu;
        if (const auto bound = setup_key(bindings[action]); bound != WRF_KEY_NONE) keys.push_back(bound);
    }
    // The pause menu inside a race still reads the arrows and Enter.
    if (!menu_is_bound) keys.push_back(menu);
    for (const auto k : keys) key(k, true);
}

void ControllerInput::set_gamepad(const GamepadState* pad)
{
    std::array<bool, ACTION_COUNT> now{};
    stick = 0;
    if (pad) {
        const auto& down = pad->buttons;
        // The right trigger and A accelerate; the left trigger and X brake.
        const bool menu = !driving;
        now[ACTION_UP] = down[12] || (menu ? pad->y < -.5 : down[0] || down[7]);
        now[ACTION_DOWN] = down[13] || (menu ? pad->y > .5 : down[2] || down[6]);
        now[ACTION_LEFT] = down[14] || (menu && pad->x < -.5);
        now[ACTION_RIGHT] = down[15] || (menu && pad->x > .5);
        // Ignore a stick that does not rest at zero, and reach full lock before its rim.
        const double travel = (std::abs(pad->x) - .12) / (.95 - .12);
        if (!menu && travel > 0) stick = std::copysign(std::min(travel, 1.), pad->x);
        now[ACTION_CONFIRM] = menu ? down[0] : down[1] || down[5];
        now[ACTION_WEAPON] = !menu && (down[3] || down[4]);
        now[ACTION_PAUSE] = down[9] || (menu && down[1]);
    }
    for (int action = 0; action < ACTION_COUNT; ++action)
        if (now[action] != pad_actions[action]) set_action(action, now[action]);
    pad_actions = now;
}
