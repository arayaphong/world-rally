#include "strip_camera.h"
#include <cmath>

namespace road {

ClipPoint StripCamera::project(const StripPoint& point, float depth) const
{
    const ViewCamera& camera = view_.camera;
    const float right = point.lateral + static_cast<float>(camera.x + view_.bend_at(static_cast<int>(std::floor(depth))));
    const float below = static_cast<float>(camera.y) - point.height;
    return {160 * depth + right * 64, 100 * depth + below * 64 + (depth - section) * static_cast<float>(camera.slope) / 1024, depth};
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
