#pragma once
#include "setup.h"
#include <algorithm>
#include <array>
#include <cstdint>
#include <span>

namespace wrf::front {

struct Choice {
    std::uint8_t value;
    int label;
};

// A setting with a page of its own that lists the values. The values and labels come from SETUP's menu tables.
struct Option {
    std::uint8_t Setup::*setting;
    int title, label; // places in SetupLabels::texts
    std::span<const Choice> choices;

    // The place of the current value. It is the number of choices if the file holds another value.
    int selected(const Setup& setup) const
    {
        return int(std::ranges::find(choices, setup.*setting, &Choice::value) - choices.begin());
    }
};

inline constexpr std::array languages{Choice{0, 55}, Choice{1, 56}};
inline constexpr std::array keyboards{Choice{0, 127}, Choice{1, 126}};
inline constexpr std::array rotations{Choice{0, 81}, Choice{1, 64}, Choice{2, 63}, Choice{3, 65}};
inline constexpr std::array cameras{Choice{1, 95}, Choice{2, 80}, Choice{3, 63}};
inline constexpr std::array depths{Choice{1, 95}, Choice{2, 106}, Choice{3, 80}, Choice{4, 63}};

inline constexpr std::array<Option, 2> root_options{{{&Setup::language, 72, 71, languages}, {&Setup::keyboard, 125, 124, keyboards}}};
inline constexpr std::array<Option, 3> graphics_options{
    {{&Setup::rotation, 61, 84, rotations}, {&Setup::camera, 58, 47, cameras}, {&Setup::depth, 104, 105, depths}}};
// Settings that are on or off.
inline constexpr std::array graphics_switches{&Setup::object_mapping, &Setup::road_mapping, &Setup::dust};

}  // namespace wrf::front
