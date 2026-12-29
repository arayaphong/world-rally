#pragma once
#include "../world_view.h"
#include "car_shape.h"
#include "model.h"
#include "strip_mesh.h"
#include "thing_sizes.h"
#include <array>

// What the styles share: where the shapes of things go on the strip, and the colors of the cars.
namespace road {

inline constexpr float ground_width = 16000; // to each side, further than the picture shows anywhere

MeshColor dimmed(MeshColor color, float light);

// The color of a car, which goes by its driver.
MeshColor car_color(const ViewCar& car);

StripPoint raised(StripPoint place, float up);
float ground_at(const CourseStrip& strip, float distance);

// The place is the middle of the picture that ROAD shows.
std::array<StripPoint, 8> box_at(const StripPoint& place, const ThingSize& size, float near, float far);

// The corners of a wall, each over its own part of the road.
std::array<StripPoint, 4> wall_corners(const CourseStrip& strip, const StripThing& thing);

// Puts the points of a model on the strip. The model of a thing that stands on the course follows the slope of the road.
struct StandingModel {
    const CourseStrip& strip;
    StripPoint place;
    float up; // from the ground to the middle

    StandingModel(const CourseStrip& strip, const StripThing& thing);
    StripPoint operator()(const StripPoint& point) const;
    // For a shadow. The pictures have it at the height of the ground, give or take what the ground of ROAD hides. One on
    // a wall stays there.
    StripPoint on_ground(const StripPoint& point) const;
};
struct MovingModel {
    StripPoint middle;

    StripPoint operator()(const StripPoint& point) const
    {
        return {middle.lateral + point.lateral, middle.height + point.height, middle.distance + point.distance};
    }
};

// Calls draw(model, placed) for each wheel of a car.
template <class Draw>
void for_each_wheel(const CarModel& model, const CarShape& shape, const Draw& draw)
{
    for (const bool front : {false, true})
        for (const float side : {-1.f, 1.f})
            draw(front ? model.front_wheel : model.rear_wheel, [&](const StripPoint& point) { return shape.on_wheel(point, front, side); });
}

}  // namespace road
