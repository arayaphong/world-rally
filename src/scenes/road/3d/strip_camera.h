#pragma once
#include "../world_view.h"
#include "course_strip.h"

namespace road {

// A place on the screen before the division by its depth, as a vertex shader gives it to the graphics card.
struct ClipPoint {
    float x{}, y{}, depth{};
    float column() const { return x / depth; }
    float row() const { return y / depth; }
};

// The camera as a plain lens: a point goes to center + (point + bend - eye) * scale / depth, where up is up.
struct LensNumbers {
    StripPoint eye;
    float center_x{}, center_y{}, scale{};
};

// Looks at a CourseStrip from the place of the player. The numbers are those of ROAD, which keeps the road straight
// and moves everything at the same depth to the side by the same amount.
class StripCamera {
public:
    static constexpr int nearest = section, farthest = view_distance - 1; // depths of the road that it draws

    explicit StripCamera(const WorldView& view) : view_(view), distance_(static_cast<float>(view.first_row * section + view.passed)) {}

    LensNumbers lens() const;
    float depth_of(float distance) const { return distance - distance_ + section; }
    ClipPoint project(const StripPoint& point) const { return project(point, depth_of(point.distance)); }
    // For things that move, whose way ahead the view already knows.
    ClipPoint project(const StripPoint& point, float depth) const;

private:
    const WorldView& view_;
    float distance_;
};

// The part of a line that lies between two depths. Returns false if there is none.
bool cut_to_depths(ClipPoint& a, ClipPoint& b, float nearest, float farthest);

}  // namespace road
