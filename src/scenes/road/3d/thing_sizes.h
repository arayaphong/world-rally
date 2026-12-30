#pragma once
#include "../world_view.h"
#include "host.h"
#include <algorithm>
#include <string_view>
#include <vector>

namespace road {

// The part of a picture that is not see-through, from its middle to the right and down. The pictures show one unit of
// the road as one pixel, so this is also the size of the thing.
struct ThingSize {
    float left{}, right{}, top{}, bottom{};
};

// ROAD knows the sizes of things only from their pictures.
struct ThingSizes {
    std::vector<ThingSize> objects;
    ThingSize car;

    // ROAD takes the size of a car from eight units before its place, and never makes it larger than the picture.
    ThingSize car_at(int depth) const
    {
        const float larger = enlarged(depth);
        return {car.left * larger, car.right * larger, car.top * larger, car.bottom * larger};
    }
    static float enlarged(int depth)
    {
        return static_cast<float>(std::max(depth, section)) / static_cast<float>(std::max(depth - 8, section));
    }
    // Moving objects can have numbers without a picture. ROAD does not draw them.
    const ThingSize* find(unsigned id) const { return id < objects.size() ? &objects[id] : nullptr; }
};

ThingSizes load_sizes(const wrf::Host& host, std::string_view level, unsigned object_count);

// ROAD draws the middle of a picture this much below the place of an object, and that of a car this much above the
// height of the car.
inline constexpr float object_drop = 5, car_rise = 23;
// Both seem to be flat in the pictures. Objects take this much of the road for hits, and cars twice as much as ROAD
// keeps between two of them.
inline constexpr float object_length = 16, car_length_drawn = 40;

}  // namespace road
