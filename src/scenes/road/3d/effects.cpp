#include "effects.h"
#include <array>
#include <cmath>
#include <cstddef>
#include <numbers>

namespace road {
namespace {
constexpr float pi = std::numbers::pi_v<float>;
constexpr Pen dust{{214, 200, 172}, .5f}, water{{110, 176, 255}, .6f}, foam{{236, 244, 255}, .5f};

StripPoint moved(const StripPoint& place, float right, float up, float ahead)
{
    return {place.lateral + right, place.height + up, place.distance + ahead};
}

// The upper side of a small cloud, as three bows from left to right.
void add_cloud(Mesh& mesh, const StripPoint& place, float size)
{
    struct Bow { float middle, radius; };
    constexpr int steps = 5;
    for (const auto& [middle, radius] : {Bow{-.6f, .4f}, {0, .6f}, {.65f, .35f}}) {
        const auto at = [&](int step) {
            const float angle = pi * static_cast<float>(step) / steps;
            return moved(place, size * (middle - radius * std::cos(angle)), size * radius * std::sin(angle), 0);
        };
        for (int step = 0; step < steps; ++step) mesh.add_line(at(step), at(step + 1), dust);
    }
}
}  // namespace

void add_spray(Mesh& mesh, const ViewCar& car, const StripPoint& place, int ticks)
{
    // The pictures have two kinds of clouds that take turns, one higher and larger and one just over the road.
    const bool second = ticks / 5 & 1;
    if (car.spray == TyreSpray::dust) {
        struct Cloud { float side, up, size; };
        constexpr std::array<std::array<Cloud, 3>, 2> clouds{{{{{60, 0, 15}, {78, 8, 9}, {48, 12, 7}}}, {{{66, 0, 10}, {84, 14, 6}, {54, 2, 12}}}}};
        for (const auto& [side, up, size] : clouds[second])
            for (const float to : {-1.f, 1.f}) add_cloud(mesh, moved(place, to * side, up, -3), size);
    } else if (car.spray == TyreSpray::water) {
        // Two waves behind the car, and drops above them.
        constexpr int steps = 8;
        for (const float wave : {0.f, 1.f}) {
            const auto at = [&](int step) {
                const float across = 2 * static_cast<float>(step) / steps - 1;
                const float up = (step + second) % 2 ? 3.f : 0.f;
                return moved(place, across * (70 + 8 * wave), up + 4 * across * across, -3 - 1.5f * wave);
            };
            for (int step = 0; step < steps; ++step) mesh.add_line(at(step), at(step + 1), water);
        }
        for (const float to : {-1.f, 1.f})
            for (int drop = 0; drop < 4; ++drop) {
                const float out = 40 + 10 * static_cast<float>(drop), up = (drop + second) % 2 ? 16.f : 9.f;
                mesh.add_line(moved(place, to * out, up * .4f, -3), moved(place, to * (out + 3), up, -3), foam);
            }
    }
}

void add_sparks(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size)
{
    // Four pictures: a small star, the same when it is dark, and both once more but larger.
    const int picture = impact.age / 4;
    const Pen pen = picture % 2 ? Pen{{255, 120, 40}, .5f} : Pen{{255, 255, 210}, .8f};
    const float outer = size * (picture < 2 ? .35f : .5f), inner = outer * .5f;
    constexpr int points = 8;
    const auto at = [&](int corner) {
        const float angle = pi * static_cast<float>(corner) / points, radius = corner % 2 ? inner : outer;
        return moved(place, radius * std::sin(angle), radius * std::cos(angle), 0);
    };
    for (int corner = 0; corner < 2 * points; ++corner) mesh.add_line(at(corner), at(corner + 1), pen);
}

}  // namespace road
