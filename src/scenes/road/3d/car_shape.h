#pragma once
#include "../world_view.h"
#include "course_strip.h"

namespace road {

// Puts the parts of a car where they belong on the strip. The parts keep the real length of a car. The pictures are much
// flatter: seen from the camera, their front end is about as large as something 13 units further on.
class CarShape {
public:
    static constexpr float flatness = 8;
    static constexpr float rear_axle = 0, front_axle = 105, axle_height_rear = -8, axle_height_front = -10, wheel_side = 47;

    // The place is the middle of the picture that ROAD shows, and larger how much ROAD enlarges it.
    CarShape(const ViewCar& car, const StripPoint& place, float larger);

    // A point of the car, from the middle of its rear axle to the right, up and ahead. Up counts from the middle of the picture.
    StripPoint on_car(const StripPoint& point) const;
    // A point of a wheel, from the middle of the wheel.
    StripPoint on_wheel(const StripPoint& point, bool front, float side) const;

private:
    StripPoint place_;
    float larger_, slope_;
    float cosine_, sine_;             // of the way that the car turns away from the road
    float wheel_cosine_, wheel_sine_; // of the front wheels, from the car
    float roll_cosine_, roll_sine_;   // of all wheels
};

}  // namespace road
