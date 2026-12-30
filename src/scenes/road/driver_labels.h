#pragma once
#include "road_units.h"
#include <array>
#include <string_view>

namespace road {

// The small font holds the names of the drivers as five characters each, and an arrow down as two.
inline constexpr std::array<std::string_view, cars> driver_labels{
    "ABCDE", "UVWXY", "Z_&@#", "~\1\2\3\4", "^{}*=", "PQRST", "FGHIJ", "KLMNO"};
inline constexpr std::string_view driver_arrow = "<>";

}  // namespace road
