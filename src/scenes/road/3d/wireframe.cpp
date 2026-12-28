#include "strip_mesh.h"
#include "../road_math.h"

namespace road {
namespace {
constexpr MeshColor night{9, 12, 24}, edge{255, 224, 96}, across{88, 104, 150}, field{40, 78, 74};
constexpr float ground_width = 16000; // to each side, further than the picture shows anywhere
constexpr float field_width = 2400;   // of the lines beside the road
}  // namespace

// The ground hides what lies behind hills, and has the color of the sky. Lines show the edges of the road, and its
// slope at every row.
StripMesh wireframe_of(const CourseStrip& strip)
{
    constexpr float road = CourseStrip::road_half_width;
    StripMesh mesh;
    mesh.background = night;
    for (int row = -CourseStrip::rows_before; row < strip.row_count + CourseStrip::rows_after; ++row) {
        mesh.begin_row();
        const auto near = [&](float lateral) { return StripPoint{lateral, strip.elevation_at_row(row), float(row * section)}; };
        const auto far = [&](float lateral) { return StripPoint{lateral, strip.elevation_at_row(row + 1), float((row + 1) * section)}; };
        mesh.add_quad({near(-ground_width), near(ground_width), far(ground_width), far(-ground_width)}, night);
        const int number = wrap(row, strip.row_count); // the same lines in every lap
        if (number % 2 == 0)
            for (const float side : {-1.f, 1.f}) mesh.add_line(near(side * road), near(side * field_width), field, .4f);
        for (const float side : {-1.f, 1.f}) mesh.add_line(near(side * field_width / 2), far(side * field_width / 2), field, .4f);
        mesh.add_line(near(-road), near(road), across, number % 2 ? .3f : .5f);
        for (const float side : {-1.f, 1.f}) mesh.add_line(near(side * road), far(side * road), edge, 1);
    }
    mesh.begin_row();
    return mesh;
}

}  // namespace road
