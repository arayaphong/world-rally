#pragma once
#include "image.h"
#include "../world_view.h"
#include <array>

namespace road {

// One row of the screen that shows the road.
struct GroundRow {
    const ViewRow* road{}; // null above the horizon
    int left{}, width{};      // the middle tile, which is the road itself
    int depth{};
    int tile_row{}, shade{};
};

// Where the road lies on the screen. The view must live longer.
class RoadGeometry {
public:
    explicit RoadGeometry(const WorldView& view);

    // Hills hide everything at a depth that lies on this row or below.
    int clip_y(int depth) const;
    const std::array<GroundRow, height - 1>& rows() const { return rows_; }

private:
    // The rows between two depths, with the height of the camera over the road at both.
    void lay_row(const ViewRow& road, int near, int length, int near_height, int far_height);

    const WorldView& view_;
    std::array<GroundRow, height - 1> rows_{};
    std::array<int, view_distance / section> horizons_{}; // up to the end of each row of the road
    int horizon_count_{};
    int first_end_{}; // the depth where the row under the player's car ends
};

// Draw the ground with its tiles, or only in the color of each tile.
void draw_ground(wrf::MutablePixelView target, const RoadGeometry& geometry, wrf::PixelView tiles, bool textured);

}  // namespace road
