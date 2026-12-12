#pragma once
#include "road.h"

namespace scotland {

struct GroundRow {
    const Segment* track{};
    int left{}, width{}, depth{}, texture_y{}, shade{};
};

struct RoadGeometry {
    static constexpr int view_distance = 2624;

    RoadGeometry(const Course& course, int position, int camera_x, int camera_y,
                 int slope, int yaw);
    int center(int depth) const;
    int clip_y(int depth) const;
    std::array<GroundRow, height - 1> rows{};

private:
    std::array<int16_t, view_distance + 2 * section> curve{};
    std::array<int, view_distance / section> edges{};
    int first_far{}, edge_count{};
};

void paint_ground_row(const GroundRow& row, const Image& tiles, bool textured,
                      uint8_t* pixels, float* depths);
}
