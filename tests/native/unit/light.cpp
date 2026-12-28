// The shade of a flat face, by the way it faces.
#include "3d/light.h"
#include "require.h"
#include <array>
#include <cmath>

using road::Light, road::StripPoint;

int main()
{
    constexpr road::MeshColor paint{100, 200, 50};
    const Light light({0, 100, -300});
    const auto shade = [&](StripPoint a, StripPoint b, StripPoint c) { return light.shade({a, b, c}, paint)[1]; };
    const int ground = shade({0, 0, 0}, {10, 0, 0}, {0, 0, 10}), front = shade({0, 0, 0}, {10, 0, 0}, {0, 10, 0});
    require(std::abs(ground - 200) < 4, "level ground keeps its color");
    require(front < ground, "the front has less light");
    require(shade({0, 0, 0}, {0, 0, 10}, {10, 0, 0}) == ground, "in either order of the corners");
    const int to_left = shade({50, 0, 0}, {50, 10, 0}, {50, 0, 10}), to_right = shade({-50, 0, 0}, {-50, 10, 0}, {-50, 0, 10});
    require(to_left > to_right, "the light comes from the left");
    require(light.shade({StripPoint{1, 1, 1}, {1, 1, 1}, {2, 2, 2}}, paint) == paint, "a face without a size");
    require(light.shade({StripPoint{0, 0, 0}, {10, 0, 0}, {0, 0, 10}}, {255, 255, 255})[0] == 255, "never brighter than white");
    require(std::abs(Light({0, 100, -300}, 1, 0).shade({StripPoint{-50, 0, 0}, {-50, 10, 0}, {-50, 0, 10}}, paint)[1] - 200) <= 1, "no light at all changes nothing");
    // A shape that is drawn ten times too flat.
    const std::array<StripPoint, 3> flat{{{0, 0, 0}, {10, 0, 0}, {0, 10, 1}}}, whole{{{0, 0, 0}, {10, 0, 0}, {0, 10, 10}}};
    require(Light({0, 100, -300}, 10).shade(flat, paint) == light.shade(whole, paint), "stretched to its true length");
}
