#pragma once
#include "course_strip.h"
#include "module_abi.h"
#include <array>
#include <cstdint>
#include <span>
#include <vector>

namespace road {

using MeshColor = std::array<std::uint8_t, 3>;
using TextureSpot = std::array<float, 3>; // see wrf_world_vertex

struct Pen {
    MeshColor color{};
    float width{}; // in pixels of the 320x200 picture
    float reach{}; // way ahead where the line has faded out, or 0
};

// Surfaces and lines on the strip.
struct Mesh {
    std::vector<wrf_world_vertex> triangles;
    std::vector<wrf_world_line> lines;

    void add_line(const StripPoint& from, const StripPoint& to, Pen pen);
    void add_triangle(const std::array<StripPoint, 3>& corners, MeshColor color);
    void add_blended(const std::array<StripPoint, 3>& corners, const std::array<MeshColor, 3>& colors); // with a color for each corner
    // Corners in turn around it.
    void add_quad(const std::array<StripPoint, 4>& corners, MeshColor color);
    // With a tile of the ground on it, or a part of the picture of the things. The light 128 leaves that as it is, and
    // each corner has how far ahead of the middle of its thing it lies. The nearest corner of the thing has the last number.
    void add_ground(const std::array<StripPoint, 4>& corners, const std::array<TextureSpot, 4>& spots);
    void add_pictured(const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, std::uint8_t light, const std::array<float, 3>& ahead, float nearest);
    // A solid body with its corners in turn around the near end and then around the far one, in the same order.
    // The first four lines go around the near end.
    void add_box(const std::array<StripPoint, 8>& corners, MeshColor color, Pen near, Pen rest);
    void clear();
};

// What a style makes of a course for the graphics card. The pieces lie in the order of the rows of the strip, so that
// each picture needs only those in sight.
struct StripMesh : Mesh {
    MeshColor background{};
    // Where each row begins, and at the end where the last one ends.
    std::vector<std::uint32_t> first_vertex, first_line;

    void begin_row();
};

}  // namespace road
