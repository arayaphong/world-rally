#include "strip_mesh.h"

namespace road {
namespace {
wrf_world_vertex vertex(const StripPoint& point, MeshColor color)
{
    return {{point.lateral, point.height, point.distance}, {color[0], color[1], color[2], 255}};
}
}  // namespace

void Mesh::add_line(const StripPoint& from, const StripPoint& to, Pen pen)
{
    lines.push_back({vertex(from, pen.color), vertex(to, pen.color), pen.width, pen.reach});
}

void Mesh::add_triangle(const std::array<StripPoint, 3>& corners, MeshColor color)
{
    for (const StripPoint& corner : corners) triangles.push_back(vertex(corner, color));
}

void Mesh::add_quad(const std::array<StripPoint, 4>& corners, MeshColor color)
{
    for (const std::size_t corner : {0, 1, 2, 0, 2, 3}) triangles.push_back(vertex(corners[corner], color));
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
