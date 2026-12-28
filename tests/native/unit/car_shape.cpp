// Where the parts of a car lie on the road: how it turns, follows the slope and stands in water.
#include "3d/car_shape.h"
#include "require.h"
#include <cmath>

using road::CarShape, road::StripPoint, road::ViewCar;

namespace {
constexpr StripPoint place{100, 50, 1000};

bool near(const StripPoint& a, const StripPoint& b)
{
    return std::abs(a.lateral - b.lateral) < .01f && std::abs(a.height - b.height) < .01f && std::abs(a.distance - b.distance) < .01f;
}
}  // namespace

int main()
{
    const CarShape straight({}, place, 1);
    require(near(straight.on_car({0, 0, 0}), place), "the rear axle is at the place of the car");
    require(near(straight.on_car({10, 5, 80}), {110, 55, 1010}), "flat ahead");
    require(near(CarShape({}, place, 1.5f).on_car({10, 5, 80}), {115, 57.5f, 1015}), "larger");
    require(near(straight.on_wheel({3, 2, 0}, false, -1), {100 - CarShape::wheel_side + 3, 50 + CarShape::axle_height_rear + 2, 1000}), "a rear wheel");
    require(near(straight.on_wheel({0, 0, 0}, true, 1), {100 + CarShape::wheel_side, 50 + CarShape::axle_height_front, 1000 + CarShape::front_axle / CarShape::flatness}), "a front wheel");

    const CarShape right({.steering = 1}, place, 1), left({.steering = -1}, place, 1), little({.steering = .02}, place, 1);
    const StripPoint nose{0, 0, 128};
    require(right.on_car(nose).lateral > 125 && left.on_car(nose).lateral < 75, "the front goes where the driver steers");
    require(std::abs(right.on_car(nose).lateral + left.on_car(nose).lateral - 200) < .01f, "the same to both sides");
    require(right.on_car({0, 0, 0}).lateral < 100, "and the rear the other way");
    require(little.on_car(nose).lateral > 105 && little.on_car(nose).lateral < right.on_car(nose).lateral, "a little steering turns a little");
    require(near(CarShape({.steering = .21}, place, 1).on_car(nose), right.on_car(nose)), "ROAD turns it no further");

    const CarShape uphill({.rise = 32}, place, 1);
    require(near(uphill.on_car({0, 0, 128}), {100, 58, 1016}), "the front is higher on a slope");
    require(near(CarShape({.water = 14}, place, 1).on_car({0, 0, 0}), {100, 36, 1000}), "it sinks into water");
    const StripPoint tread{0, 10, 0};
    require(!near(CarShape({.wheel_phase = 1}, place, 1).on_wheel(tread, false, 1), straight.on_wheel(tread, false, 1)), "the wheels turn");
}
