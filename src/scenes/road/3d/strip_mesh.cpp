#include "strip_mesh.h"

namespace road {
namespace {
wrf_world_vertex vertex(const StripPoint& point, MeshColor color)
{
    return {{point.lateral, point.height, point.distance}, {color[0], color[1], color[2], 255}};
}
}  // namespace

void StripMesh::begin_row()
{
    first_vertex.push_back(static_cast<std::uint32_t>(triangles.size()));
    first_line.push_back(static_cast<std::uint32_t>(lines.size()));
}

void StripMesh::add_line(const StripPoint& from, const StripPoint& to, MeshColor color, float width)
{
    lines.push_back({vertex(from, color), vertex(to, color), width});
}

void StripMesh::add_quad(const std::array<StripPoint, 4>& corners, MeshColor color)
{
    for (const std::size_t corner : {0, 1, 2, 0, 2, 3}) triangles.push_back(vertex(corners[corner], color));
}

}  // namespace road
