#include "strip_mesh.h"
#include <algorithm>
#include <cmath>

namespace road {
namespace {
wrf_world_vertex vertex(const StripPoint& point, MeshColor color, std::uint8_t paint = WRF_PAINT_PLAIN, const TextureSpot& spot = {})
{
    return {{point.lateral, point.height, point.distance}, {color[0], color[1], color[2], paint}, {spot[0], spot[1], spot[2]}};
}

wrf_world_point line_end(const StripPoint& point, MeshColor color)
{
    return {{point.lateral, point.height, point.distance}, {color[0], color[1], color[2], 255}};
}
}  // namespace

void Mesh::add_line(const StripPoint& from, const StripPoint& to, Pen pen)
{
    lines.push_back({line_end(from, pen.color), line_end(to, pen.color), pen.width, pen.reach});
}

void Mesh::add_triangle(const std::array<StripPoint, 3>& corners, MeshColor color)
{
    for (const StripPoint& corner : corners) triangles.push_back(vertex(corner, color));
}

void Mesh::add_blended(const std::array<StripPoint, 3>& corners, const std::array<MeshColor, 3>& colors)
{
    for (std::size_t corner = 0; corner < 3; ++corner) triangles.push_back(vertex(corners[corner], colors[corner]));
}

void Mesh::add_quad(const std::array<StripPoint, 4>& corners, MeshColor color)
{
    for (const std::size_t corner : {0, 1, 2, 0, 2, 3}) triangles.push_back(vertex(corners[corner], color));
}

void Mesh::add_ground(const std::array<StripPoint, 4>& corners, const std::array<TextureSpot, 4>& spots)
{
    for (const std::size_t corner : {0, 1, 2, 0, 2, 3}) triangles.push_back(vertex(corners[corner], {255, 255, 255}, WRF_PAINT_GROUND, spots[corner]));
}

void Mesh::add_pictured(const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, std::uint8_t light, const std::array<float, 3>& ahead, float nearest)
{
    const auto from_middle = [](float way) { return static_cast<std::uint8_t>(std::clamp(std::lround(128 + way), 0l, 255l)); };
    for (std::size_t corner = 0; corner < 3; ++corner)
        triangles.push_back(vertex(corners[corner], {light, from_middle(ahead[corner]), from_middle(nearest)}, WRF_PAINT_THING, spots[corner]));
}

void Mesh::add_box(const std::array<StripPoint, 8>& corners, MeshColor color, Pen near, Pen rest)
{
    const auto next = [](std::size_t i) { return (i + 1) % 4; };
    add_quad({corners[0], corners[1], corners[2], corners[3]}, color);
    add_quad({corners[4], corners[5], corners[6], corners[7]}, color);
    for (std::size_t i = 0; i < 4; ++i) add_quad({corners[i], corners[next(i)], corners[next(i) + 4], corners[i + 4]}, color);
    for (std::size_t i = 0; i < 4; ++i) add_line(corners[i], corners[next(i)], near);
    for (std::size_t i = 0; i < 4; ++i) add_line(corners[i], corners[i + 4], rest);
    for (std::size_t i = 0; i < 4; ++i) add_line(corners[i + 4], corners[next(i) + 4], rest);
}

void Mesh::clear()
{
    triangles.clear();
    lines.clear();
}

void StripMesh::begin_row()
{
    first_vertex.push_back(static_cast<std::uint32_t>(triangles.size()));
    first_line.push_back(static_cast<std::uint32_t>(lines.size()));
}

}  // namespace road
