#include "effects.h"
#include "light.h"
#include "strip_parts.h"
#include "strip_style.h"
#include <array>
#include <cstddef>

namespace road {
namespace {
constexpr MeshColor plain_wall{190, 170, 150}, plain_thing{150, 150, 130}, plain_moving{214, 140, 70};
constexpr MeshColor shadow{84, 78, 76};
constexpr MeshColor hair[cars]{{236, 190, 90}, {62, 52, 56}, {236, 236, 240}, {70, 190, 90}, {214, 160, 70}, {60, 170, 80}, {170, 160, 190}, {240, 240, 244}};
// The models are flatter than the things that they show.
constexpr float thing_stretch = 3;

MeshColor tinted(MeshColor color, MeshColor tint)
{
    for (std::size_t i = 0; i < color.size(); ++i) color[i] = static_cast<std::uint8_t>(color[i] * tint[i] / 255);
    return color;
}

// The colors of a model lie under this tint, or are its own.
template <class Placed>
void add_model(Mesh& mesh, const Model& model, const Light& light, const Placed& placed, const MeshColor* tint = nullptr)
{
    for (const auto& [kind, own, corners] : model.triangles) {
        if (kind == ModelFace::hull) continue;
        const MeshColor color = tint ? tinted(own, *tint) : own;
        for (std::size_t i = 0; i < corners.size(); i += 3)
            light.add_triangle(mesh, {placed(corners[i]), placed(corners[i + 1]), placed(corners[i + 2])}, color);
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

// The tiles of the road and of both sides, which go on beside themselves. Further out their average is enough.
void Solid::add_ground(Mesh& mesh, const CourseStrip& strip, int row, const Shapes& shapes) const
{
    constexpr float half = CourseStrip::road_half_width, width = 2 * half;
    constexpr int detailed = 2; // tiles on each side
    const float start = float(row * section), low = strip.elevation_at_row(row), high = strip.elevation_at_row(row + 1);
    const Light light({0, low + 100, start - 100}, 1, .3f); // hills show by themselves, and ROAD has no shade for them
    const auto at = [&](float lateral, float part) { return StripPoint{lateral, low + (high - low) * part, start + part * section}; };
    const auto add = [&](float left, float right, float near, float far, MeshColor color) {
        light.add_quad(mesh, {at(left, near), at(right, near), at(right, far), at(left, far)}, color);
    };
    const auto& surface = strip.surface[static_cast<std::size_t>(row + CourseStrip::rows_before)];
    for (int place = -detailed; place <= detailed; ++place) {
        const unsigned number = surface[place < 0 ? 0 : place ? 2 : 1];
        if (number >= shapes.ground.tiles.size()) continue;
        const GroundTile& tile = shapes.ground.tiles[number];
        for (std::size_t part = 0; part < tile.runs.size(); ++part)
            for (const auto& [from, to, color] : tile.runs[part]) {
                const float left = width * float(place) - half;
                add(left + from, left + to, float(part) / GroundTile::parts, float(part + 1) / GroundTile::parts, color);
            }
    }
    constexpr float outer = half + detailed * width;
    if (surface[0] < shapes.ground.tiles.size()) add(-ground_width, -outer, 0, 1, shapes.ground.tiles[surface[0]].average);
    if (surface[2] < shapes.ground.tiles.size()) add(outer, ground_width, 0, 1, shapes.ground.tiles[surface[2]].average);
}

void Solid::add_thing(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, Joints, const Shapes& shapes) const
{
    const Light light({0, thing.place.height + 60, thing.place.distance - 300}, thing.wall ? 1 : thing_stretch);
    if (const Model* model = shapes.models.find(thing)) add_model(mesh, *model, light, StandingModel(strip, thing));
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
    const Light light({0, middle.height + 80, middle.distance - 200}, CarShape::flatness);
    if (const auto& model = shapes.models.car) {
        const CarShape shape(car, middle, ThingSizes::enlarged(car.depth));
        const auto on_car = [&](const StripPoint& point) { return shape.on_car(point); };
        add_model(mesh, model->body, light, on_car, &color);
        add_model(mesh, model->parts, light, on_car);
        add_model(mesh, model->driver, light, on_car, &hair[car.driver]);
        for_each_wheel(*model, shape, [&](const Model& wheel, const auto& placed) { add_model(mesh, wheel, light, placed); });
        if (!car.water) // below the car
            mesh.add_quad({on_car({-44, -21, -4}), on_car({44, -21, -4}), on_car({40, -21, 112}), on_car({-40, -21, 112})}, shadow);
    } else {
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
