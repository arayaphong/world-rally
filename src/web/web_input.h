#pragma once

#include "module_abi.h"

// Queue a key change for the running scene. Repeated states are ignored.
void web_send_key(wrf_key key, bool pressed);
void web_release_keys();
// Read the first connected gamepad. Call once per animation frame.
void web_poll_gamepad();
void web_install_keyboard();

// On-screen and gamepad buttons, in the order of the SETUP key bindings.
enum web_action {
    WEB_UP, WEB_DOWN, WEB_LEFT, WEB_RIGHT, WEB_CONFIRM, WEB_WEAPON, WEB_PAUSE, WEB_ACTION_COUNT
};
// Wheel position of the on-screen slider or the gamepad stick, in units of WRF_STEERING_FULL.
void web_set_slider(double position);
std::int32_t web_steering();
void web_set_action(int action, bool pressed);
// Driving uses the keys from SETUP.CFG. Menus always use the arrows, Enter and Escape.
void web_use_bindings(const std::uint8_t* setup_bindings);
