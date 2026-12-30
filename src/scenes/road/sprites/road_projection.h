#pragma once
#include "../road_math.h"
#include "../world_view.h"
#include "road_ground.h"
#include "sprite_assets.h"
#include <cstdint>

namespace road {

// Things nearer than these are beside or behind the camera.
inline constexpr int nearest_object = 54, nearest_car = 48;

// Turns places on the course into places on the screen.
class Projection {
public:
    explicit Projection(const WorldView& view) : view_(view), camera_(view.camera), road_(view) {}

    const RoadGeometry& road() const { return road_; }
    int clip_y(int depth) const { return road_.clip_y(depth); }

    // A point beside the road, with its height below the road.
    Point beside_road(int lateral, int drop, int depth) const
    {
        const int road = floor_to_int(-view_.elevation_at(depth));
        const std::int64_t y = (drop + camera_.y + road) * 64 + (std::int64_t{depth - section} * camera_.slope >> 10);
        return {160 + (lateral + camera_.x + view_.bend_at(depth)) * 64 / depth, 100 + static_cast<int>(y / depth)};
    }

    // The column of something on the road, and the row of a car whose height is measured down from the camera.
    int car_x(int lateral, int depth) const { return lateral + camera_.x + view_.bend_at(depth + 16); }
    static int column(int x, int depth) { return 160 + x * 64 / depth; }
    int car_row(int drop, int depth) const
    {
        const int tilt = static_cast<int>(std::int64_t{depth - section} * (camera_.slope + 0xe00) >> 10);
        return 99 + (drop * 64 + tilt) / depth;
    }
    int car_drop(std::int32_t height) const { return camera_.y - (height >> 16) - 27; }

private:
    const WorldView& view_;
    const ViewCamera& camera_;
    RoadGeometry road_;
};

}  // namespace road
