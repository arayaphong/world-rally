#pragma once

#include "controller_input.h"

extern ControllerInput web_controls;

// Read the first connected gamepad. Call once per animation frame.
void web_poll_gamepad(GamepadMode mode);
// Shake the gamepad if the player last used that, or else the phone.
void web_touch_used();
void web_play_rumble(); // call once per animation frame, after the game has run
void web_install_keyboard();
