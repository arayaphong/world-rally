#include "strip_style.h"
#include "../road_math.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <vector>

namespace road {
namespace {
// Where a piece of a row of things starts and ends, with the heights of its corners there.
struct Piece {
    float near, far;
    std::array<float, 2> near_heights, far_heights;
};

Piece piece_of(const StripThing& thing)
{
    if (!thing.wall) return {0, object_length, {}, {}}; // compared only with its like
    const auto& [upper, other_upper, other_lower, lower] = thing.wall->v;
    const std::array<float, 2> heights{float(upper.y), float(lower.y)}, others{float(other_upper.y), float(other_lower.y)};
    return upper.z < other_upper.z ? Piece{float(upper.z), float(other_upper.z), heights, others}
                                   : Piece{float(other_upper.z), float(upper.z), others, heights};
}

bool goes_on(const StripThing& near, const StripThing& far)
{
    if (!near.wall != !far.wall || (!near.wall && near.id != far.id)) return false;
    const Piece a = piece_of(near), b = piece_of(far);
    constexpr float gap = 1, step = 12;
    const auto off = [&](std::size_t end) { return std::abs(a.far_heights[end] - b.near_heights[end]); };
    return a.near < a.far && b.near < b.far && std::abs(near.place.lateral - far.place.lateral) <= step &&
           std::abs(near.place.distance + a.far - far.place.distance - b.near) <= gap && off(0) <= gap && off(1) <= gap;
}

// Things must be in the order of their distance.
std::vector<Joints> joints_of(const std::vector<const StripThing*>& things)
{
    constexpr float furthest = 2 * section;
    std::vector<Joints> joints(things.size());
    for (std::size_t i = 0; i < things.size(); ++i)
        for (std::size_t j = i + 1; j < things.size() && things[j]->place.distance - things[i]->place.distance <= furthest; ++j)
            if (goes_on(*things[i], *things[j])) joints[i].far = joints[j].near = true;
    return joints;
}

}  // namespace

StripMesh StripStyle::course(const CourseStrip& strip, const Shapes& shapes) const
{
    std::vector<const StripThing*> things;
    for (const StripThing& thing : strip.things) things.push_back(&thing);
    const auto distance = [](const StripThing* thing) { return thing->place.distance; };
    // Among things at the same distance the first one of a row stays in front, as in ROAD: the card shows the last one of
    // those with the same depth.
    if (paints()) std::ranges::reverse(things);
    std::ranges::stable_sort(things, {}, distance);
    const auto joints = joints_of(things);

    StripMesh mesh;
    mesh.background = background();
    std::size_t next = 0;
    for (int row = -CourseStrip::rows_before; row < strip.row_count + CourseStrip::rows_after; ++row) {
        mesh.begin_row();
        add_ground(mesh, strip, row, shapes);
        for (; next < things.size() && distance(things[next]) < static_cast<float>((row + 1) * section); ++next)
            add_thing(mesh, strip, *things[next], joints[next], shapes);
    }
    mesh.begin_row();
    return mesh;
}
}  // namespace road
