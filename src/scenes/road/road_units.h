#pragma once

// What the race and every picture of it agree on.
namespace road {

constexpr int width = 320, height = 200; // of the screen
constexpr int section = 64;              // the length of a row of the road
constexpr int view_distance = 2624;      // how far ahead the race draws, in the same units
constexpr int cars = 8;

// What the wheels throw up behind a car.
enum class TyreSpray { none = -1, dust, water };

}  // namespace road
