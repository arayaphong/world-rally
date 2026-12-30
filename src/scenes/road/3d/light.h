#pragma once
#include "strip_mesh.h"
#include <array>

namespace road {

// Daylight from the upper left, behind the camera. Each flat face gets one shade, by the way it faces.
class Light {
public:
    // A face can have its corners in either order: the side towards the viewer counts. Shapes that are flatter than
    // what they show are stretched along the road for this.
    // A weaker light leaves the colors nearer to what they are.
    explicit Light(const StripPoint& viewer, float stretch = 1, float strength = 1) : viewer_(viewer), stretch_(stretch), strength_(strength) {}

    void add_triangle(Mesh& mesh, const std::array<StripPoint, 3>& corners, MeshColor color) const;
    // The corners in turn around it.
    void add_quad(Mesh& mesh, const std::array<StripPoint, 4>& corners, MeshColor color) const;
    // With a part of the picture of the things on it, which has shades of its own already.
    void add_pictured(Mesh& mesh, const std::array<StripPoint, 3>& corners, const std::array<TextureSpot, 3>& spots, const std::array<float, 3>& ahead, float nearest) const;
    MeshColor shade(const std::array<StripPoint, 3>& corners, MeshColor color) const;

private:
    StripPoint viewer_;
    float stretch_, strength_;
};

}  // namespace road
