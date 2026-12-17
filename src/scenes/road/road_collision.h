#pragma once
#include "road.h"
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <utility>

namespace road {

constexpr int kCarHalfWidth = 41, kCarHeight = 46, kCarLength = 20;

struct CollidingPairList {
    static constexpr size_t kMaxPairs = (cars * (cars - 1)) / 2;
    std::array<std::pair<int, int>, kMaxPairs> pairs{};
    size_t count{0};

    void push(int a, int b) noexcept {
        if (count < kMaxPairs)
            pairs[count++] = {std::min(a, b), std::max(a, b)};
    }
};

CollidingPairList resolve_collisions(RaceSimulation& sim, const std::array<Position, cars>& previous,
                                     const std::array<uint32_t, cars>& speeds_before);
void record_car_impacts(RaceSimulation& sim, const CollidingPairList& pairs,
                        const std::array<uint32_t, cars>& speeds_before);

}  // namespace road
