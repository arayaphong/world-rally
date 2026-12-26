#pragma once
#include "host.h"
#include "setup.h"
#include <cstdint>
#include <string>
#include <vector>

namespace wrf::front {

// Places in SetupLabels::texts.
namespace label {
inline constexpr int accelerate = 25, accept = 26, weapon = 27, brake = 28, cancel = 48, controls_row = 50, controls = 51,
                     joystick = 52, keyboard = 53, graphics_row = 59, graphics = 60, jump = 69, setup = 73, switches = 74,
                     quit = 83, save = 85, sound = 93, left = 96, right = 97, help = 107;
}

// The texts of the menu and the names of the keys, in the languages of the settings.
struct SetupLabels {
    std::vector<std::string> texts;
    std::vector<std::string> keys; // by Set 1 code

    static SetupLabels load(const Host& host, const Setup& setup);
    // Whether the player may choose the key.
    bool can_bind(std::uint8_t code) const { return code && !keys.at(code).starts_with('\x9c'); }
};

}  // namespace wrf::front
