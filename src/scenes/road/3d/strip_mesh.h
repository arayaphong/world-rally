#pragma once
#include "course_strip.h"
#include "module_abi.h"
#include <array>
#include <cstdint>
#include <vector>

namespace road {

using MeshColor = std::array<std::uint8_t, 3>;

// What a style makes of a course for the graphics card. The pieces lie in the order of the rows of the strip, so that
// each picture needs only those in sight.
struct StripMesh {
    MeshColor background{};
    std::vector<wrf_world_vertex> triangles;
    std::vector<wrf_world_line> lines;
    // Where each row begins, and at the end where the last one ends.
    std::vector<std::uint32_t> first_vertex, first_line;

    void begin_row();
    void add_line(const StripPoint& from, const StripPoint& to, MeshColor color, float width);
    // Corners in turn around it.
    void add_quad(const std::array<StripPoint, 4>& corners, MeshColor color);
};

// The styles.
StripMesh wireframe_of(const CourseStrip& strip);

}  // namespace road
