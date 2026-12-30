#include "strip_parts.h"
#include "../road_math.h"
#include <algorithm>
#include <cmath>
#include <cstddef>

namespace road {
namespace {
// Each driver has a color, but none that of the player or of the edges of the road.
constexpr MeshColor player_color{120, 226, 255}, protected_color{255, 255, 255};
constexpr MeshColor driver_colors[cars]{{255, 84, 84},   {255, 150, 60}, {176, 232, 90},  {255, 124, 204},
                                        {172, 132, 255}, {96, 144, 255}, {232, 232, 236}, {84, 220, 160}};
}  // namespace

MeshColor dimmed(MeshColor color, float light)
{
    for (auto& channel : color) channel = static_cast<std::uint8_t>(static_cast<float>(channel) * light);
    return color;
}

MeshColor car_color(const ViewCar& car)
{
    if (car.flashes) return protected_color;
    const MeshColor color = car.player ? player_color : driver_colors[car.driver];
    return car.second_color ? dimmed(color, .75f) : color;
}

std::array<StripPoint, 8> box_at(const StripPoint& place, const ThingSize& size, float near, float far)
{
    std::array<StripPoint, 8> corners;
    for (std::size_t end = 0; const float distance : {place.distance + near, place.distance + far}) {
        corners[end++] = {place.lateral + size.left, place.height - size.top, distance};
        corners[end++] = {place.lateral + size.right, place.height - size.top, distance};
        corners[end++] = {place.lateral + size.right, place.height - size.bottom, distance};
        corners[end++] = {place.lateral + size.left, place.height - size.bottom, distance};
    }
    return corners;
}

StripPoint raised(StripPoint place, float up)
{
    place.height += up;
    return place;
}

float ground_at(const CourseStrip& strip, float distance)
{
    const int row = std::clamp(floor_to_int(distance / section), -CourseStrip::rows_before, strip.row_count + CourseStrip::rows_after - 1);
    return std::lerp(strip.elevation_at_row(row), strip.elevation_at_row(row + 1), distance / section - static_cast<float>(row));
}

std::array<StripPoint, 4> wall_corners(const CourseStrip& strip, const StripThing& thing)
{
    const float drop = ground_at(strip, thing.place.distance) - thing.place.height;
    std::array<StripPoint, 4> corners;
    for (std::size_t i = 0; i < corners.size(); ++i) {
        const Vertex& corner = thing.wall->v[i];
        const float distance = thing.place.distance + static_cast<float>(corner.z);
        corners[i] = {thing.place.lateral + static_cast<float>(corner.x),
                      ground_at(strip, distance) - drop - static_cast<float>(corner.y), distance};
    }
    return corners;
}

StandingModel::StandingModel(const CourseStrip& on, const StripThing& thing)
    : strip(on), place(thing.place), up(place.height - ground_at(on, place.distance) - (thing.wall ? 0 : object_drop))
{
}

StripPoint StandingModel::operator()(const StripPoint& point) const
{
    const float distance = place.distance + point.distance;
    return {place.lateral + point.lateral, ground_at(strip, distance) + up + point.height, distance};
}

StripPoint StandingModel::on_ground(const StripPoint& point) const
{
    constexpr float near = 16, above = 1;
    StripPoint shown = (*this)(point);
    if (const float ground = ground_at(strip, shown.distance); std::abs(shown.height - ground) <= near) shown.height = ground + above;
    return shown;
}

}  // namespace road
