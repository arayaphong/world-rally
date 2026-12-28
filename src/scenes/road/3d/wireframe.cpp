#include "strip_style.h"
#include "car_shape.h"
#include "effects.h"
#include "../road_math.h"
#include <algorithm>
#include <cmath>
#include <cstddef>

namespace road {
namespace {
constexpr MeshColor night{9, 12, 24};
constexpr Pen edge{{255, 224, 96}, 1}, across{{88, 104, 150}, .5f}, across_between{{88, 104, 150}, .3f}, field{{40, 78, 74}, .4f};
// Each kind of thing has its own color, with brighter lines around the end that faces the player.
constexpr Pen object_near{{76, 176, 108}, .5f}, object_rest{{38, 92, 62}, .3f};
constexpr Pen wall{{150, 118, 200}, .5f};
constexpr Pen moving_near{{255, 150, 50}, .7f}, moving_rest{{170, 92, 30}, .5f};
// Each driver has a color, but none that of the player or of the edges of the road.
constexpr MeshColor player_color{120, 226, 255}, protected_color{255, 255, 255};
constexpr MeshColor driver_colors[cars]{{255, 84, 84},   {255, 150, 60}, {176, 232, 90},  {255, 124, 204},
                                        {172, 132, 255}, {96, 144, 255}, {232, 232, 236}, {84, 220, 160}};
constexpr float ground_width = 16000; // to each side, further than the picture shows anywhere
constexpr float field_width = 2400;   // of the lines beside the road

// The lines of a model, by their ModelLine. The shapes grow dark towards the end of the view, where many of them share
// a few pixels, and the rest only shows up closer to the player.
struct Stroke { float width, reach; };
constexpr Stroke strokes[] = {{.5f, 3400}, {.5f, 3400}, {.5f, 3400}, {.4f, 1100}, {.3f, 480}};
// Those of the things that move stand out.
constexpr Stroke moving_strokes[] = {{.7f, 0}, {.7f, 0}, {.7f, 0}, {.5f, 700}, {.4f, 300}};

MeshColor dimmed(MeshColor color, float light)
{
    for (auto& channel : color) channel = static_cast<std::uint8_t>(static_cast<float>(channel) * light);
    return color;
}

// The place is the middle of the picture that ROAD shows.
std::array<StripPoint, 8> box_at(const StripPoint& place, const ThingSize& size, float near, float far)
{
    std::array<StripPoint, 8> corners;
    for (std::size_t end = 0; const float distance : {place.distance + near, place.distance + far}) {
        corners[end++] = {place.lateral + size.left, place.height - size.top, distance};
        corners[end++] = {place.lateral + size.right, place.height - size.top, distance};
        corners[end++] = {place.lateral + size.right, place.height - size.bottom, distance};
        corners[end++] = {place.lateral + size.left, place.height - size.bottom, distance};
    }
    return corners;
}

StripPoint raised(StripPoint place, float up)
{
    place.height += up;
    return place;
}

float ground_at(const CourseStrip& strip, float distance)
{
    const int row = std::clamp(floor_to_int(distance / section), -CourseStrip::rows_before, strip.row_count + CourseStrip::rows_after - 1);
    return std::lerp(strip.elevation_at_row(row), strip.elevation_at_row(row + 1), distance / section - static_cast<float>(row));
}

class Wireframe final : public StripStyle {
public:
    StripMesh course(const CourseStrip& strip, const Shapes& shapes) const override;
    void add_car(Mesh& mesh, const ViewCar& car, const StripPoint& place, const Shapes& shapes, int ticks) const override;
    void add_object(Mesh& mesh, const ViewThing& object, const StripPoint& place, const Shapes& shapes) const override;
    void add_impact(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size) const override { add_sparks(mesh, impact, place, size); }
    void add_thing(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, Joints joints, const Shapes& shapes) const override;

private:
    static void add_ground(StripMesh& mesh, const CourseStrip& strip, int row);
    static void add_wall(Mesh& mesh, const CourseStrip& strip, const StripThing& thing);
    static void add_model(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, const Model& model, Joints joints);
};

// The ground hides what lies behind hills, and has the color of the sky. Lines show the edges of the road, and its
// slope at every row.
void Wireframe::add_ground(StripMesh& mesh, const CourseStrip& strip, int row)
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

// Each corner stands over its own part of the road.
void Wireframe::add_wall(Mesh& mesh, const CourseStrip& strip, const StripThing& thing)
{
    const float drop = ground_at(strip, thing.place.distance) - thing.place.height;
    std::array<StripPoint, 4> corners;
    for (std::size_t i = 0; i < corners.size(); ++i) {
        const Vertex& corner = thing.wall->v[i];
        const float distance = thing.place.distance + static_cast<float>(corner.z);
        corners[i] = {thing.place.lateral + static_cast<float>(corner.x),
                      ground_at(strip, distance) - drop - static_cast<float>(corner.y), distance};
    }
    mesh.add_quad(corners, night);
    for (std::size_t i = 0; i < corners.size(); ++i) mesh.add_line(corners[i], corners[(i + 1) % 4], wall);
}

template <class Placed>
void add_surfaces(Mesh& mesh, const Model& model, const Placed& placed)
{
    for (const auto& [color, corners] : model.triangles)
        for (std::size_t i = 0; i < corners.size(); i += 3)
            mesh.add_triangle({placed(corners[i]), placed(corners[i + 1]), placed(corners[i + 2])}, night);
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
    if (const Model* model = shapes.models.find_object(object.id))
        add_moving_model(mesh, *model, nullptr, [&](const StripPoint& point) {
            return StripPoint{middle.lateral + point.lateral, middle.height + point.height, middle.distance + point.distance};
        });
    else if (const ThingSize* size = shapes.sizes.find(object.id))
        mesh.add_box(box_at(middle, *size, 0, object_length), night, moving_near, moving_rest);
}

void Wireframe::add_car(Mesh& mesh, const ViewCar& car, const StripPoint& place, const Shapes& shapes, int ticks) const
{
    MeshColor color = car.flashes ? protected_color : car.player ? player_color : driver_colors[car.driver];
    if (car.second_color && !car.flashes) color = dimmed(color, .75f);
    const StripPoint middle = raised(place, car_rise);
    if (const auto& model = shapes.models.car) {
        const CarShape shape(car, middle, ThingSizes::enlarged(car.depth));
        const auto on_car = [&](const StripPoint& point) { return shape.on_car(point); };
        add_moving_model(mesh, model->body, &color, on_car);
        add_moving_model(mesh, model->parts, nullptr, on_car);
        for (const bool front : {false, true})
            for (const float side : {-1.f, 1.f})
                add_moving_model(mesh, front ? model->front_wheel : model->rear_wheel, nullptr,
                                 [&](const StripPoint& point) { return shape.on_wheel(point, front, side); });
    } else {
        mesh.add_box(box_at(middle, shapes.sizes.car_at(car.depth), 0, car_length_drawn), night, {color, .8f}, {dimmed(color, .65f), .6f});
    }
    add_spray(mesh, car, place, ticks);
}

// Models follow the slope of the road too.
void Wireframe::add_model(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, const Model& model, Joints joints)
{
    const float up = thing.place.height - ground_at(strip, thing.place.distance) - (thing.wall ? 0 : object_drop);
    const auto placed = [&](const StripPoint& point) {
        const float distance = thing.place.distance + point.distance;
        return StripPoint{thing.place.lateral + point.lateral, ground_at(strip, distance) + up + point.height, distance};
    };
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
    if (const Model* model = shapes.models.find(thing)) add_model(mesh, strip, thing, *model, joints);
    else if (thing.wall) add_wall(mesh, strip, thing);
    else if (const ThingSize* size = shapes.sizes.find(thing.id))
        mesh.add_box(box_at(raised(thing.place, -object_drop), *size, 0, object_length), night, object_near, object_rest);
}

// Where a piece of a row of things starts and ends, with the heights of its corners there.
struct Piece {
    float near, far;
    std::array<float, 2> near_heights, far_heights;
};

Piece piece_of(const StripThing& thing)
{
    if (!thing.wall) return {0, object_length, {}, {}}; // compared only with its like
    const auto& [upper, other_upper, other_lower, lower] = thing.wall->v;
    const std::array<float, 2> heights{float(upper.y), float(lower.y)}, others{float(other_upper.y), float(other_lower.y)};
    return upper.z < other_upper.z ? Piece{float(upper.z), float(other_upper.z), heights, others}
                                   : Piece{float(other_upper.z), float(upper.z), others, heights};
}

bool goes_on(const StripThing& near, const StripThing& far)
{
    if (!near.wall != !far.wall || (!near.wall && near.id != far.id)) return false;
    const Piece a = piece_of(near), b = piece_of(far);
    constexpr float gap = 1, step = 12;
    const auto off = [&](std::size_t end) { return std::abs(a.far_heights[end] - b.near_heights[end]); };
    return a.near < a.far && b.near < b.far && std::abs(near.place.lateral - far.place.lateral) <= step &&
           std::abs(near.place.distance + a.far - far.place.distance - b.near) <= gap && off(0) <= gap && off(1) <= gap;
}

// Things must be in the order of their distance.
std::vector<Joints> joints_of(const std::vector<const StripThing*>& things)
{
    constexpr float furthest = 2 * section;
    std::vector<Joints> joints(things.size());
    for (std::size_t i = 0; i < things.size(); ++i)
        for (std::size_t j = i + 1; j < things.size() && things[j]->place.distance - things[i]->place.distance <= furthest; ++j)
            if (goes_on(*things[i], *things[j])) joints[i].far = joints[j].near = true;
    return joints;
}

StripMesh Wireframe::course(const CourseStrip& strip, const Shapes& shapes) const
{
    std::vector<const StripThing*> things;
    for (const StripThing& thing : strip.things) things.push_back(&thing);
    const auto distance = [](const StripThing* thing) { return thing->place.distance; };
    std::ranges::stable_sort(things, {}, distance);
    const auto joints = joints_of(things);

    StripMesh mesh;
    mesh.background = night;
    std::size_t next = 0;
    for (int row = -CourseStrip::rows_before; row < strip.row_count + CourseStrip::rows_after; ++row) {
        mesh.begin_row();
        add_ground(mesh, strip, row);
        for (; next < things.size() && distance(things[next]) < static_cast<float>((row + 1) * section); ++next)
            add_thing(mesh, strip, *things[next], joints[next], shapes);
    }
    mesh.begin_row();
    return mesh;
}
}  // namespace

const StripStyle& wireframe()
{
    static const Wireframe style;
    return style;
}

}  // namespace road
