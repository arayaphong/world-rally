#pragma once

#include "controller_input.h"

extern ControllerInput web_controls;

// Read the first connected gamepad. Call once per animation frame.
void web_poll_gamepad(GamepadMode mode);
void web_install_keyboard();
