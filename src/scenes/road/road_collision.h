#pragma once
#include "road.h"
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <utility>

namespace road {

constexpr int car_half_width = 41, car_height = 46, car_length = 20;

// Heights go down, so the roof of a car is above its bottom by a smaller number.
constexpr bool car_reaches(double car_bottom, int top, int bottom)
{
    return car_bottom >= top && car_bottom - car_height <= bottom;
}

struct CollidingPairList {
    static constexpr std::size_t kMaxPairs = (cars * (cars - 1)) / 2;
    std::array<std::pair<int, int>, kMaxPairs> pairs{};
    std::size_t count{0};

    void push(int a, int b) noexcept
    {
        if (count < kMaxPairs) pairs[count++] = {std::min(a, b), std::max(a, b)};
    }
    std::span<const std::pair<int, int>> view() const { return std::span{pairs}.first(count); }
};

using Positions = std::array<Position, cars>;
using Speeds = std::array<std::uint32_t, cars>;

// Cars against the objects that move, the objects of the course, and each other, in this order.
// The positions and the speeds are those at the start of the tick.
CollidingPairList resolve_collisions(RaceSimulation& sim, const Positions& previous, const Speeds& speeds_before);
void resolve_moving_contacts(RaceSimulation& sim);
void record_car_impacts(RaceSimulation& sim, const CollidingPairList& pairs, const Speeds& speeds_before);

}  // namespace road
