#include "strip_camera.h"
#include <cmath>
#include <numbers>

namespace road {

// ROAD looks down by adding (depth - 64) * slope to each height below the camera. That is the same as a horizon further
// down and a camera a little lower.
LensNumbers StripCamera::lens() const
{
    const ViewCamera& camera = view_.camera;
    const float down = static_cast<float>(camera.slope) / 1024;
    return {.eye = {static_cast<float>(-camera.x), static_cast<float>(camera.y) - down, distance_ - section},
            .center_x = width / 2.f, .center_y = height / 2.f + down, .scale = 64};
}

// The numbers of draw_turned with the middles of the pixels that it reads. It enlarges a picture that can turn by
// 256/250, and rounds down twice on the way.
PictureTurn turn_of(const ViewCamera& camera)
{
    if (!camera.rotation) return {.from_x = 0, .from_y = 4, .to_x = 0, .to_y = 0, .cosine = 1, .sine = 0};
    const float angle = static_cast<float>(camera.tilt) * std::numbers::pi_v<float> / 256, larger = 256 / 250.f;
    return {.from_x = 159.5f, .from_y = 105.5f, .to_x = 159.5f, .to_y = 101.5f,
            .cosine = std::cos(angle) * larger, .sine = std::sin(angle) * larger};
}

ClipPoint StripCamera::project(const StripPoint& point, float depth) const
{
    const LensNumbers lens = this->lens();
    const float right = point.lateral + static_cast<float>(view_.bend_at(static_cast<int>(std::floor(depth)))) - lens.eye.lateral;
    return {lens.center_x * depth + right * lens.scale, lens.center_y * depth + (lens.eye.height - point.height) * lens.scale, depth};
}

bool cut_to_depths(ClipPoint& a, ClipPoint& b, float nearest, float farthest)
{
    if (a.depth > b.depth) return cut_to_depths(b, a, nearest, farthest);
    if (a.depth >= farthest || b.depth <= nearest) return false;
    const auto at = [first = a, last = b](float depth) {
        const float part = (depth - first.depth) / (last.depth - first.depth);
        return ClipPoint{std::lerp(first.x, last.x, part), std::lerp(first.y, last.y, part), depth};
    };
    if (a.depth < nearest) a = at(nearest);
    if (b.depth > farthest) b = at(farthest);
    return true;
}

}  // namespace road
