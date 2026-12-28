#include "detailed_car.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <numbers>

namespace road {
namespace {
// The hair and the clothes in the pictures of each driver.
struct DriverLook { MeshColor helmet, shirt; };
constexpr DriverLook looks[cars]{
    {{255, 191, 51}, {150, 90, 40}},   {{62, 56, 60}, {255, 63, 0}},   {{235, 232, 235}, {60, 80, 230}},  {{40, 170, 60}, {225, 225, 255}},
    {{214, 143, 31}, {170, 165, 165}}, {{62, 56, 60}, {60, 190, 60}},  {{160, 155, 160}, {140, 50, 200}}, {{240, 238, 240}, {90, 50, 20}},
};

// Where the mouths of the turbos are, as TURBO in make_3d_car.py has them, and how far their fans turn in a tick.
constexpr float turbo_side = 9, turbo_height = 2.4f, turbo_mouth = -29.6f;
constexpr int fan_step = 9; // degrees
constexpr float front_axle_height = CarShape::axle_height_rear; // all wheels have one size

constexpr StripPoint sun{-.281f, .862f, -.421f}; // the way to it, of length 1. Level ground is nearly the lightest.
constexpr float everywhere = .33f, directed = .64f, lamp_light = .85f;

float dot(const StripPoint& a, const StripPoint& b) { return a.lateral * b.lateral + a.height * b.height + a.distance * b.distance; }

// The shades with steps between them, so that each corner takes only one look.
class Ramp {
public:
    explicit Ramp(const Shades& shades)
    {
        for (std::size_t i = 0; i < colors_.size(); ++i) {
            const float at = static_cast<float>(i * (shades.size() - 1)) / static_cast<float>(colors_.size() - 1);
            const auto below = std::min(static_cast<std::size_t>(at), shades.size() - 2);
            for (std::size_t channel = 0; channel < 3; ++channel)
                colors_[i][channel] = static_cast<std::uint8_t>(std::lround(std::lerp(float(shades[below][channel]), float(shades[below + 1][channel]), at - static_cast<float>(below))));
        }
    }
    MeshColor at(float light) const { return colors_[static_cast<std::size_t>(std::clamp(light, .02f, .98f) * static_cast<float>(colors_.size() - 1) + .5f)]; }

private:
    std::array<MeshColor, 65> colors_;
};

class Painter {
public:
    Painter(Mesh& mesh, const ViewCar& car, const StripPoint& middle, MeshColor color)
        : mesh_(mesh), viewer_{-middle.lateral, 80, -200 * CarShape::flatness}, car_(shades_of(color)),
          helmet_(shades_of(looks[car.driver].helmet)), shirt_(shades_of(looks[car.driver].shirt))
    {
    }

    // Placed gives the place of a point on the strip, and way how a direction of the part turns.
    template <class Placed, class Way>
    void add(const Model& model, const Placed& placed, const Way& way)
    {
        // The light turns the other way instead of all normals.
        const StripPoint right = way({1, 0, 0}), up = way({0, 1, 0}), ahead = way({0, 0, 1});
        const auto in_part = [&](const StripPoint& direction) { return StripPoint{dot(right, direction), dot(up, direction), dot(ahead, direction)}; };
        const StripPoint light = in_part(sun), viewer = in_part(viewer_);
        for (const Model::Triangles& part : model.triangles) {
            if (part.kind < ModelFace::shaded) continue;
            const Ramp own(part.shades);
            const Ramp& ramp = part.kind == ModelFace::car ? car_ : part.kind == ModelFace::helmet ? helmet_ : part.kind == ModelFace::shirt ? shirt_ : own;
            const auto color = [&](std::size_t i) {
                const float facing = dot(part.normals[i], light) * (part.both_sides && dot(part.normals[i], viewer) < 0 ? -1.f : 1.f);
                return ramp.at((part.kind == ModelFace::lamp ? lamp_light : everywhere + directed * facing) - part.shadows[i]);
            };
            for (std::size_t i = 0; i < part.corners.size(); i += 3)
                mesh_.add_blended({placed(part.corners[i]), placed(part.corners[i + 1]), placed(part.corners[i + 2])}, std::array{color(i), color(i + 1), color(i + 2)});
        }
    }

private:
    Mesh& mesh_;
    StripPoint viewer_; // from the car, in its real length
    Ramp car_, helmet_, shirt_;
};
}  // namespace

Shades shades_of(MeshColor color)
{
    Shades shades;
    std::size_t next = 0;
    const auto add = [&](auto change) {
        for (std::size_t channel = 0; channel < 3; ++channel) shades[next][channel] = static_cast<std::uint8_t>(std::lround(change(float(color[channel]))));
        ++next;
    };
    for (const float dark : {.12f, .26f, .4f, .56f, .74f, .9f}) add([=](float value) { return value * dark; });
    for (const float white : {0.f, .5f, .85f}) add([=](float value) { return std::lerp(value, 255.f, white); });
    return shades;
}

void add_detailed_car(Mesh& mesh, const DetailedCar& model, const ViewCar& car, const CarShape& shape, const StripPoint& middle, MeshColor color, int ticks)
{
    Painter painter(mesh, car, middle, color);
    painter.add(model.body, [&](const StripPoint& point) { return shape.on_car(point); }, [&](const StripPoint& way) { return shape.car_way(way); });

    const float turn = static_cast<float>(ticks * fan_step % 360) * std::numbers::pi_v<float> / 180;
    const float cosine = std::cos(turn), sine = std::sin(turn);
    const auto turned = [&](const StripPoint& point) {
        return StripPoint{point.lateral * cosine + point.height * sine, point.height * cosine - point.lateral * sine, point.distance};
    };
    for (const float side : {-1.f, 1.f}) {
        const auto on_fan = [&](const StripPoint& point) {
            const StripPoint spot = turned(point);
            return shape.on_car({side * turbo_side + spot.lateral, turbo_height + spot.height, turbo_mouth + spot.distance});
        };
        painter.add(model.fan, on_fan, [&](const StripPoint& way) { return shape.car_way(turned(way)); });
        for (const bool front : {false, true})
            painter.add(side < 0 ? model.left_wheel : model.right_wheel,
                        [&](const StripPoint& point) { return shape.on_wheel(point, front, side, front_axle_height); },
                        [&](const StripPoint& way) { return shape.wheel_way(way, front); });
    }
}

}  // namespace road
