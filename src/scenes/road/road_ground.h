#pragma once
#include "image.h"
#include "road.h"
#include "road_assets.h"
#include <array>
#include <cstdint>

namespace road {

// One row of the screen that shows the road.
struct GroundRow {
    const Segment* segment{}; // null above the horizon
    int left{}, width{};      // the middle tile, which is the road itself
    int depth{};
    int tile_row{}, shade{};
};

// Where the road lies on the screen, for one position of the camera.
class RoadGeometry {
public:
    RoadGeometry(const TrackData& track, int position, const Camera& camera);

    // How far the road has bent to the side at a depth.
    int center(int depth) const;
    // Hills hide everything at a depth that lies on this row or below.
    int clip_y(int depth) const;
    const std::array<GroundRow, height - 1>& rows() const { return rows_; }

private:
    void bend(const TrackData& track, int position, int yaw);
    void lay_rows(const TrackData& track, int position, const Camera& camera);
    // The rows between two depths, with the height of the camera over the road at both.
    void lay_segment(const Segment& segment, int near, int length, int near_height, int far_height, int camera_x);

    std::array<std::int16_t, view_distance + 2 * section> curve_{};
    std::array<GroundRow, height - 1> rows_{};
    std::array<int, view_distance / section> horizons_{}; // up to the end of each segment
    int horizon_count_{};
    int first_end_{}; // the depth where the segment under the camera ends
};

// Draw the ground with its tiles, or only in the color of each tile.
void draw_ground(wrf::MutablePixelView target, const RoadGeometry& geometry, wrf::PixelView tiles, bool textured);

}  // namespace road
