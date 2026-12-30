#pragma once
#include "../world_renderer.h"
#include <array>
#include <vector>

namespace road {

// A point of the course laid out as one straight road with hills: to the right of the middle, up, and along the road
// from the start line. The camera bends the road, see StripCamera.
struct StripPoint {
    float lateral{}, height{}, distance{};
};

struct StripThing {
    unsigned id{};
    const Wall* wall{}; // null for an object
    StripPoint place;
};

// A whole course that never changes, to be kept by the graphics card. The camera drives from 0 to the length and then
// starts again. The first rows come again after the last one, and the last row before the first one, so that it sees
// no end of the road from any place.
struct CourseStrip {
    static constexpr int rows_before = 1, rows_after = view_distance / section + 2;
    static constexpr float road_half_width = 400;

    explicit CourseStrip(const CourseLook& course);

    int row_count{};              // of the course itself
    std::vector<float> elevation; // at the start of each row, from the one before the first on
    std::vector<std::array<unsigned, 3>> surface;
    std::vector<StripThing> things;

    // The place of the camera's row counts from 0. Rows before and after it come from the copies.
    float elevation_at_row(int row) const { return elevation[static_cast<std::size_t>(row + rows_before)]; }
};

}  // namespace road
