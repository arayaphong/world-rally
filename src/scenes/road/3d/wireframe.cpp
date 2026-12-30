#include "strip_style.h"
#include "../road_math.h"
#include "effects.h"
#include "strip_parts.h"
#include <cstddef>

namespace road {
namespace {
constexpr MeshColor night{9, 12, 24};
constexpr Pen edge{{255, 224, 96}, 1}, across{{88, 104, 150}, .5f}, across_between{{88, 104, 150}, .3f}, field{{40, 78, 74}, .4f};
// Each kind of thing has its own color, with brighter lines around the end that faces the player.
constexpr Pen object_near{{76, 176, 108}, .5f}, object_rest{{38, 92, 62}, .3f};
constexpr Pen wall{{150, 118, 200}, .5f};
constexpr Pen moving_near{{255, 150, 50}, .7f}, moving_rest{{170, 92, 30}, .5f};
constexpr float field_width = 2400;   // of the lines beside the road

// The lines of a model, by their ModelLine. The shapes grow dark towards the end of the view, where many of them share
// a few pixels, and the rest only shows up closer to the player.
struct Stroke { float width, reach; };
constexpr Stroke strokes[] = {{.5f, 3400}, {.5f, 3400}, {.5f, 3400}, {.4f, 1100}, {.3f, 480}};
// Those of the things that move stand out.
constexpr Stroke moving_strokes[] = {{.7f, 0}, {.7f, 0}, {.7f, 0}, {.5f, 700}, {.4f, 300}};

class Wireframe final : public StripStyle {
public:
    void add_car(Mesh& mesh, const ViewCar& car, const StripPoint& place, const Shapes& shapes, int ticks) const override;
    void add_object(Mesh& mesh, const ViewThing& object, const StripPoint& place, const Shapes& shapes) const override;
    void add_impact(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size) const override { add_sparks(mesh, impact, place, size); }
    void add_thing(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, Joints joints, const Shapes& shapes) const override;

private:
    MeshColor background() const override { return night; }
    void add_ground(Mesh& mesh, const CourseStrip& strip, int row, const Shapes& shapes) const override;
    static void add_wall(Mesh& mesh, const CourseStrip& strip, const StripThing& thing);
    static void add_model(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, const Model& model, Joints joints);
};

// The ground hides what lies behind hills, and has the color of the sky. Lines show the edges of the road, and its
// slope at every row.
void Wireframe::add_ground(Mesh& mesh, const CourseStrip& strip, int row, const Shapes&) const
{
    constexpr float road = CourseStrip::road_half_width;
    const auto near = [&](float lateral) { return StripPoint{lateral, strip.elevation_at_row(row), float(row * section)}; };
    const auto far = [&](float lateral) { return StripPoint{lateral, strip.elevation_at_row(row + 1), float((row + 1) * section)}; };
    mesh.add_quad({near(-ground_width), near(ground_width), far(ground_width), far(-ground_width)}, night);
    const int number = wrap(row, strip.row_count); // the same lines in every lap
    if (number % 2 == 0)
        for (const float side : {-1.f, 1.f}) mesh.add_line(near(side * road), near(side * field_width), field);
    for (const float side : {-1.f, 1.f}) mesh.add_line(near(side * field_width / 2), far(side * field_width / 2), field);
    mesh.add_line(near(-road), near(road), number % 2 ? across_between : across);
    for (const float side : {-1.f, 1.f}) mesh.add_line(near(side * road), far(side * road), edge);
}

void Wireframe::add_wall(Mesh& mesh, const CourseStrip& strip, const StripThing& thing)
{
    const auto corners = wall_corners(strip, thing);
    mesh.add_quad(corners, night);
    for (std::size_t i = 0; i < corners.size(); ++i) mesh.add_line(corners[i], corners[(i + 1) % 4], wall);
}

template <class Placed>
void add_surfaces(Mesh& mesh, const Model& model, const Placed& placed)
{
    for (const Model::Triangles& part : model.triangles) {
        if (part.kind != ModelFace::body && part.kind != ModelFace::hull) continue;
        const auto& corners = part.corners;
        for (std::size_t i = 0; i < corners.size(); i += 3)
            mesh.add_triangle({placed(corners[i]), placed(corners[i + 1]), placed(corners[i + 2])}, night);
    }
}

// A model that moves, in its own colors or in this one.
template <class Placed>
void add_moving_model(Mesh& mesh, const Model& model, const MeshColor* color, const Placed& placed)
{
    add_surfaces(mesh, model, placed);
    for (const auto& [kind, own, ends] : model.lines) {
        const auto [width, reach] = moving_strokes[static_cast<std::size_t>(kind)];
        const Pen pen{dimmed(color ? *color : own, kind < ModelLine::detail ? 1 : .7f), width, reach};
        for (std::size_t i = 0; i < ends.size(); i += 2) mesh.add_line(placed(ends[i]), placed(ends[i + 1]), pen);
    }
}

void Wireframe::add_object(Mesh& mesh, const ViewThing& object, const StripPoint& place, const Shapes& shapes) const
{
    const StripPoint middle = raised(place, -object_drop);
    if (const Model* model = shapes.models.find_object(object.id); model && !model->lines.empty())
        add_moving_model(mesh, *model, nullptr, MovingModel{middle});
    else if (const ThingSize* size = shapes.sizes.find(object.id))
        mesh.add_box(box_at(middle, *size, 0, object_length), night, moving_near, moving_rest);
}

void Wireframe::add_car(Mesh& mesh, const ViewCar& car, const StripPoint& place, const Shapes& shapes, int ticks) const
{
    const MeshColor color = car_color(car);
    const StripPoint middle = raised(place, car_rise);
    if (const auto& model = shapes.models.car) {
        const CarShape shape(car, middle, ThingSizes::enlarged(car.depth));
        const auto on_car = [&](const StripPoint& point) { return shape.on_car(point); };
        add_moving_model(mesh, model->body, &color, on_car);
        add_moving_model(mesh, model->parts, nullptr, on_car);
        for_each_wheel(*model, shape, [&](const Model& wheel, const auto& placed) { add_moving_model(mesh, wheel, nullptr, placed); });
    } else {
        mesh.add_box(box_at(middle, shapes.sizes.car_at(car.depth), 0, car_length_drawn), night, {color, .8f}, {dimmed(color, .65f), .6f});
    }
    add_spray(mesh, car, place, ticks);
}

// Models follow the slope of the road too.
void Wireframe::add_model(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, const Model& model, Joints joints)
{
    const StandingModel placed(strip, thing);
    add_surfaces(mesh, model, placed);
    for (const auto& [kind, color, ends] : model.lines) {
        if ((kind == ModelLine::near_end && joints.near) || (kind == ModelLine::far_end && joints.far)) continue;
        const auto [width, reach] = strokes[static_cast<std::size_t>(kind)];
        const Pen pen{dimmed(color, kind < ModelLine::detail ? .8f : .65f), width, reach};
        for (std::size_t i = 0; i < ends.size(); i += 2) mesh.add_line(placed(ends[i]), placed(ends[i + 1]), pen);
    }
}

void Wireframe::add_thing(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, Joints joints, const Shapes& shapes) const
{
    if (const Model* model = shapes.models.find(thing); model && !model->lines.empty()) add_model(mesh, strip, thing, *model, joints);
    else if (thing.wall) add_wall(mesh, strip, thing);
    else if (const ThingSize* size = shapes.sizes.find(thing.id))
        mesh.add_box(box_at(raised(thing.place, -object_drop), *size, 0, object_length), night, object_near, object_rest);
}

}  // namespace

const StripStyle& wireframe()
{
    static const Wireframe style;
    return style;
}

}  // namespace road
