#pragma once

#include "controller_input.h"

#include <array>

// What the scenes and the window share: the latest picture and the controls.
struct AndroidFrontend {
    std::array<std::uint8_t, WRF_FRAME_WIDTH * WRF_FRAME_HEIGHT> indices{};
    std::array<std::uint8_t, 768> palette{};
    bool changed = false; // since it was last shown
    ControllerInput controls;
    // The pulse that the race asks for (1..100), 0 to stop, or -1 once the phone has it.
    int rumble = -1;
};

extern AndroidFrontend android_frontend;
