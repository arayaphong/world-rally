#include "light.h"
#include <algorithm>
#include <cmath>
#include <cstdint>

namespace road {
namespace {
constexpr float everywhere = .7f, directed = .42f; // level ground keeps its color
constexpr StripPoint sun{-.45f, .74f, -.5f};       // the way to it, of length 1

float dot(const StripPoint& a, const StripPoint& b) { return a.lateral * b.lateral + a.height * b.height + a.distance * b.distance; }
}  // namespace

MeshColor Light::shade(const std::array<StripPoint, 3>& corners, MeshColor color) const
{
    const auto from_first = [&](const StripPoint& point) {
        return StripPoint{point.lateral - corners[0].lateral, point.height - corners[0].height, (point.distance - corners[0].distance) * stretch_};
    };
    const StripPoint a = from_first(corners[1]), b = from_first(corners[2]), viewer = from_first(viewer_);
    const StripPoint normal{a.height * b.distance - a.distance * b.height, a.distance * b.lateral - a.lateral * b.distance,
                            a.lateral * b.height - a.height * b.lateral};
    const float size = std::sqrt(dot(normal, normal));
    if (size == 0) return color;
    const float facing = dot(normal, sun) / size * (dot(normal, viewer) < 0 ? -1.f : 1.f);
    const float light = std::lerp(1.f, everywhere + directed * std::max(0.f, facing), strength_);
    for (auto& channel : color) channel = static_cast<std::uint8_t>(std::min(255.f, static_cast<float>(channel) * light));
    return color;
}

void Light::add_triangle(Mesh& mesh, const std::array<StripPoint, 3>& corners, MeshColor color) const
{
    mesh.add_triangle(corners, shade(corners, color));
}

void Light::add_quad(Mesh& mesh, const std::array<StripPoint, 4>& corners, MeshColor color) const
{
    mesh.add_quad(corners, shade({corners[0], corners[1], corners[2]}, color));
}

void Light::add_pictured(Mesh& mesh, const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, const std::array<float, 3>& ahead, float nearest) const
{
    constexpr float weaker = .2f; // the nearest to the colors of the DOS pictures that still shows the shape
    mesh.add_pictured(corners, spots, Light(viewer_, stretch_, strength_ * weaker).shade(corners, {128, 128, 128})[0], ahead, nearest);
}

}  // namespace road
