#include "effects.h"
#include "light.h"
#include <array>
#include <cmath>
#include <cstddef>
#include <numbers>

namespace road {
namespace {
constexpr float pi = std::numbers::pi_v<float>;
constexpr Pen dust{{214, 200, 172}, .5f}, water{{110, 176, 255}, .6f}, foam{{236, 244, 255}, .5f};

// Dust comes in two pictures that take turns, one with higher and larger clouds and one just over the road.
struct Cloud { float side, up, size; };
constexpr std::array<std::array<Cloud, 3>, 2> clouds{{{{{60, 0, 15}, {78, 8, 9}, {48, 12, 7}}}, {{{66, 0, 10}, {84, 14, 6}, {54, 2, 12}}}}};
bool second_picture(int ticks) { return ticks / 5 & 1; }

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
    const bool second = second_picture(ticks);
    if (car.spray == TyreSpray::dust) {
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

namespace {
// Four pictures: a small star, the same when it is dark, and both once more but larger.
struct Star {
    static constexpr int points = 8;
    float outer, inner;
    bool dark;

    Star(const ViewImpact& impact, float size)
        : outer(size * (impact.age / 4 < 2 ? .35f : .5f)), inner(outer * .5f), dark(impact.age / 4 % 2)
    {
    }
    StripPoint corner(const StripPoint& place, int number, float size = 1) const
    {
        const float angle = pi * static_cast<float>(number) / points, radius = (number % 2 ? inner : outer) * size;
        return moved(place, radius * std::sin(angle), radius * std::cos(angle), 0);
    }
};
}  // namespace

void add_sparks(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size)
{
    const Star star(impact, size);
    const Pen pen = star.dark ? Pen{{255, 120, 40}, .5f} : Pen{{255, 255, 210}, .8f};
    for (int corner = 0; corner < 2 * Star::points; ++corner) mesh.add_line(star.corner(place, corner), star.corner(place, corner + 1), pen);
}

namespace {
// Three round puffs beside each other that stand on their place.
void add_puff(Mesh& mesh, const Light& light, const StripPoint& place, float size, MeshColor color)
{
    constexpr int steps = 10;
    struct Ball { float right, up, radius, ahead; };
    for (const auto& [right, up, radius, ahead] : {Ball{-.6f, .3f, .45f, 0}, {.6f, .25f, .42f, -.5f}, {0, .5f, .6f, -1}}) {
        const StripPoint middle = moved(place, size * right, size * up, ahead);
        const auto rim = [&](int step) {
            const float angle = 2 * pi * static_cast<float>(step) / steps;
            return moved(middle, size * radius * std::cos(angle), size * radius * std::sin(angle), 0);
        };
        const StripPoint front = moved(middle, 0, 0, -.4f);
        for (int step = 0; step < steps; ++step) light.add_triangle(mesh, {front, rim(step), rim(step + 1)}, color);
    }
}
}  // namespace

void add_solid_spray(Mesh& mesh, const ViewCar& car, const StripPoint& place, int ticks)
{
    const bool second = second_picture(ticks);
    const Light light(moved(place, 0, 60, -300), 12, .45f);
    if (car.spray == TyreSpray::dust) {
        for (const auto& [side, up, size] : clouds[second])
            for (const float to : {-1.f, 1.f}) add_puff(mesh, light, moved(place, to * side, up, -3), size, {232, 222, 204});
    } else if (car.spray == TyreSpray::water) {
        // A low wave across the car, and splashes that stand up at its ends.
        constexpr int steps = 10;
        const auto across = [&](int step) { return 2 * static_cast<float>(step) / steps - 1; };
        const auto top = [&](int step) {
            const float at = across(step);
            return moved(place, at * 78, ((step + second) % 2 ? 12.f : 8.f) + 12 * at * at * at * at, -4);
        };
        for (int step = 0; step < steps; ++step) {
            const StripPoint low = moved(place, across(step) * 74, -3, -5), next = moved(place, across(step + 1) * 74, -3, -5);
            light.add_quad(mesh, {low, next, top(step + 1), top(step)}, step % 2 ? MeshColor{120, 176, 236} : MeshColor{170, 206, 246});
        }
        for (const float to : {-1.f, 1.f})
            for (int drop = 0; drop < 4; ++drop) {
                const float out = 52 + 10 * static_cast<float>(drop), up = (drop + second) % 2 ? 26.f : 18.f;
                const StripPoint at = moved(place, to * out, up, -5);
                mesh.add_triangle({moved(at, -2.5f, -3, 0), moved(at, 2.5f, -3, 0), moved(at, to * 1.5f, 4, 0)}, {236, 244, 255});
            }
    }
}

void add_solid_sparks(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size)
{
    const Star star(impact, size);
    const auto add = [&](float part, float ahead, MeshColor color) {
        const StripPoint middle = moved(place, 0, 0, ahead);
        for (int corner = 0; corner < 2 * Star::points; ++corner)
            mesh.add_triangle({middle, star.corner(middle, corner, part), star.corner(middle, corner + 1, part)}, color);
    };
    add(1, 0, star.dark ? MeshColor{220, 80, 30} : MeshColor{255, 214, 90});
    add(.55f, -.5f, star.dark ? MeshColor{255, 160, 60} : MeshColor{255, 255, 236});
}

}  // namespace road
