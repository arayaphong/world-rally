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

// The last step of a picture: ROAD turns it with the steering and moves it up. A place goes from one center to the
// other, and turns there.
struct PictureTurn {
    float from_x{}, from_y{}, to_x{}, to_y{};
    float cosine{}, sine{}; // times the enlargement

    float column(float x, float y) const { return to_x + (x - from_x) * cosine + (y - from_y) * sine; }
    float row(float x, float y) const { return to_y + (y - from_y) * cosine - (x - from_x) * sine; }
};

PictureTurn turn_of(const ViewCamera& camera);

// Looks at a CourseStrip from the place of the player, before the picture turns. The numbers are those of ROAD, which keeps the road straight
// and moves everything at the same depth to the side by the same amount.
class StripCamera {
public:
    static constexpr int nearest = section, farthest = view_distance - 1; // depths of the road that it draws

    explicit StripCamera(const WorldView& view) : view_(view), distance_(static_cast<float>(view.first_row * section + view.passed)) {}

    LensNumbers lens() const;
    float depth_of(float distance) const { return distance - distance_ + section; }
    float distance_of(float depth) const { return depth + distance_ - section; }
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
