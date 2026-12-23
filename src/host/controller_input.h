#pragma once

#include "module_abi.h"

#include <array>
#include <cstdint>
#include <deque>
#include <vector>

// Buttons of the on-screen controls and the gamepad, in the order of the SETUP key bindings.
enum controller_action {
    ACTION_UP, ACTION_DOWN, ACTION_LEFT, ACTION_RIGHT, ACTION_CONFIRM, ACTION_WEAPON, ACTION_PAUSE, ACTION_COUNT
};

// Buttons and left stick numbered as in the W3C standard gamepad.
struct GamepadState {
    std::array<bool, 16> buttons{};
    double x = 0, y = 0;
};

// Turns keyboard, touch and gamepad input into the key events and wheel position the scenes read.
class ControllerInput {
public:
    // Queue a key change for the running scene. Repeated states are ignored.
    void key(wrf_key key, bool pressed);
    void release_keys();
    bool next(wrf_key_event& event);

    void set_action(int action, bool pressed);
    // Driving uses the keys from SETUP.CFG. Menus always use the arrows, Enter and Escape.
    void use_bindings(const std::uint8_t* setup_bindings);
    // Call once per displayed frame, with null when no gamepad is connected.
    void set_gamepad(const GamepadState* pad);
    // Position of the on-screen slider from -1 to 1.
    void set_slider(double position);
    // Wheel position of the slider or the stick, in units of WRF_STEERING_FULL.
    std::int32_t steering() const;

private:
    std::deque<wrf_key_event> events;
    std::array<bool, WRF_KEY_COUNT> held{};
    std::array<std::vector<wrf_key>, ACTION_COUNT> action_keys;
    std::array<bool, ACTION_COUNT> pad_actions{};
    std::array<std::uint8_t, 6> bindings{};
    bool driving = false;
    double slider = 0, stick = 0; // -1 to 1
};
