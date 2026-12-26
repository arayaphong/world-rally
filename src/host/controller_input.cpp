#include "controller_input.h"
#include "setup_keys.h"

#include <algorithm>
#include <cmath>

void ControllerInput::key(wrf_key key, bool pressed)
{
    if (key == WRF_KEY_NONE || key >= WRF_KEY_COUNT || held[key] == pressed) return;
    held[key] = pressed;
    if (!pad_keys.holds(key)) events.push_back({key, pressed});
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
    return slider != 0 ? static_cast<std::int32_t>(std::lround(slider * double(WRF_STEERING_FULL))) : stick;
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

void ControllerInput::set_gamepad(const GamepadControls* pad, GamepadMode mode)
{
    const bool entering = mode != pad_mode;
    pad_mode = mode;
    if (entering && mode == GamepadMode::Menu)
        events.erase(std::remove_if(events.begin(), events.end(),
            [](wrf_key_event e) { return wrf_is_pad_key(e.key); }), events.end());
    const GamepadControls controls = pad ? *pad : GamepadControls{};
    pad_keys.update(controls.keys(mode), mode, entering, [&](wrf_key_event event) {
        if (event.key >= WRF_KEY_COUNT || !held[event.key]) events.push_back(event);
    });
    stick = mode == GamepadMode::Race ? controls.steering() : 0;
}
