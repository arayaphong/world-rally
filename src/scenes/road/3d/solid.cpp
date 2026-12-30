#include "detailed_car.h"
#include "effects.h"
#include "light.h"
#include "strip_parts.h"
#include "strip_style.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>

namespace road {
namespace {
constexpr MeshColor plain_wall{190, 170, 150}, plain_thing{150, 150, 130}, plain_moving{214, 140, 70};
constexpr MeshColor shadow{84, 78, 76};
// The models are flatter than the things that they show.
constexpr float thing_stretch = 3;

// How far the picture along the road moves on until a thing at this distance, as make_3d_models.py has it: it comes again
// after 128 units, and is 100 of the 1024 pixels of all pictures wide.
float along_at(float distance)
{
    constexpr float length = 128, width = 100.f / 1024;
    return (distance / length - std::floor(distance / length)) * width;
}

template <class Placed>
void add_model(Mesh& mesh, const Model& model, const Light& light, const Placed& placed, float along = 0)
{
    float nearest = 0;
    for (const Model::Triangles& part : model.triangles)
        for (const StripPoint& corner : part.corners) nearest = std::min(nearest, corner.distance);
    for (const Model::Triangles& part : model.triangles) {
        const auto& corners = part.corners;
        const auto& spots = part.spots;
        if (part.kind == ModelFace::hull) continue;
        const float moved = part.kind == ModelFace::along ? along : 0;
        for (std::size_t i = 0; i < spots.size(); i += 3) {
            std::array spot{spots[i], spots[i + 1], spots[i + 2]};
            for (auto& corner : spot) corner[0] += moved;
            light.add_pictured(mesh, {placed(corners[i]), placed(corners[i + 1]), placed(corners[i + 2])}, spot,
                               {corners[i].distance, corners[i + 1].distance, corners[i + 2].distance}, nearest);
        }
        if (!spots.empty()) continue;
        for (std::size_t i = 0; i < corners.size(); i += 3) {
            const auto face = [&](const auto& at) { return std::array{at(corners[i]), at(corners[i + 1]), at(corners[i + 2])}; };
            if (part.kind != ModelFace::shadow) light.add_triangle(mesh, face(placed), part.color);
            else if constexpr (requires { placed.on_ground(corners[i]); }) mesh.add_triangle(face([&](const StripPoint& point) { return placed.on_ground(point); }), part.color);
            else mesh.add_triangle(face(placed), part.color);
        }
    }
}

void add_box(Mesh& mesh, const std::array<StripPoint, 8>& corners, const Light& light, MeshColor color)
{
    const auto next = [](std::size_t i) { return (i + 1) % 4; };
    light.add_quad(mesh, {corners[0], corners[1], corners[2], corners[3]}, color);
    for (std::size_t i = 0; i < 4; ++i) light.add_quad(mesh, {corners[i], corners[next(i)], corners[next(i) + 4], corners[i + 4]}, color);
}

class Solid final : public StripStyle {
public:
    bool paints() const override { return true; }
    void add_thing(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, Joints joints, const Shapes& shapes) const override;
    void add_car(Mesh& mesh, const ViewCar& car, const StripPoint& place, const Shapes& shapes, int ticks) const override;
    void add_object(Mesh& mesh, const ViewThing& object, const StripPoint& place, const Shapes& shapes) const override;
    void add_impact(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size) const override { add_solid_sparks(mesh, impact, place, size); }

private:
    MeshColor background() const override { return {200, 214, 222}; } // hidden by the sky of the game
    void add_ground(Mesh& mesh, const CourseStrip& strip, int row, const Shapes& shapes) const override;
};

// The tile of the road, and those of both sides, which go on beside themselves.
void Solid::add_ground(Mesh& mesh, const CourseStrip& strip, int row, const Shapes& shapes) const
{
    constexpr float half = CourseStrip::road_half_width;
    const float near = float(row * section), far = near + section, low = strip.elevation_at_row(row), high = strip.elevation_at_row(row + 1);
    const auto& surface = strip.surface[static_cast<std::size_t>(row + CourseStrip::rows_before)];
    const auto add = [&](float left, float right, unsigned tile) {
        if (tile >= shapes.ground.tiles) return;
        const std::array<StripPoint, 4> corners{{{left, low, near}, {right, low, near}, {right, high, far}, {left, high, far}}};
        const auto across = [](float lateral) { return (lateral + half) / (2 * half); };
        const float number = static_cast<float>(tile);
        mesh.add_ground(corners, {{{across(left), 0, number}, {across(right), 0, number}, {across(right), 1, number}, {across(left), 1, number}}});
    };
    add(-ground_width, -half, surface[0]);
    add(-half, half, surface[1]);
    add(half, ground_width, surface[2]);
}

void Solid::add_thing(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, Joints, const Shapes& shapes) const
{
    const Light light({0, thing.place.height + 60, thing.place.distance - 300}, thing.wall ? 1 : thing_stretch);
    if (const Model* model = shapes.models.find(thing)) add_model(mesh, *model, light, StandingModel(strip, thing), along_at(thing.place.distance));
    else if (thing.wall) light.add_quad(mesh, wall_corners(strip, thing), plain_wall);
    else if (const ThingSize* size = shapes.sizes.find(thing.id))
        add_box(mesh, box_at(raised(thing.place, -object_drop), *size, 0, object_length), light, plain_thing);
}

void Solid::add_object(Mesh& mesh, const ViewThing& object, const StripPoint& place, const Shapes& shapes) const
{
    const StripPoint middle = raised(place, -object_drop);
    const Light light({0, middle.height + 60, middle.distance - 300}, thing_stretch);
    if (const Model* model = shapes.models.find_object(object.id)) add_model(mesh, *model, light, MovingModel{middle});
    else if (const ThingSize* size = shapes.sizes.find(object.id)) add_box(mesh, box_at(middle, *size, 0, object_length), light, plain_moving);
}

void Solid::add_car(Mesh& mesh, const ViewCar& car, const StripPoint& place, const Shapes& shapes, int ticks) const
{
    const MeshColor color = car_color(car);
    const StripPoint middle = raised(place, car_rise);
    if (const auto& model = car.depth <= near_car_depth ? shapes.models.near_car : shapes.models.far_car) {
        const CarShape shape(car, middle, ThingSizes::enlarged(car.depth));
        const auto on_car = [&](const StripPoint& point) { return shape.on_car(point); };
        add_detailed_car(mesh, *model, car, shape, middle, color, ticks);
        if (!car.water) // below the car
            mesh.add_quad({on_car({-44, -21, -4}), on_car({44, -21, -4}), on_car({40, -21, 112}), on_car({-40, -21, 112})}, shadow);
    } else {
        const Light light({0, middle.height + 80, middle.distance - 200}, CarShape::flatness);
        add_box(mesh, box_at(middle, shapes.sizes.car_at(car.depth), 0, car_length_drawn), light, color);
    }
    add_solid_spray(mesh, car, place, ticks);
}
}  // namespace

const StripStyle& solid()
{
    static const Solid style;
    return style;
}

}  // namespace road
