#include "car_shape.h"
#include <algorithm>
#include <cmath>
#include <iterator>
#include <numbers>

namespace road {
namespace {
constexpr float degree = std::numbers::pi_v<float> / 180;
constexpr float direction = 6.5f * degree; // between two of the nine directions in the pictures
constexpr float pivot = 28;                // ahead of the rear axle, where a car stays in its place when it turns

// ROAD turns the picture in up to three steps, which come after 0.01, 0.04 and 0.21 of the steering. This goes evenly
// from one to the next.
float steps_of(double steering)
{
    constexpr struct { float steering, steps; } nodes[] = {{0, 0}, {.02f, 1}, {.1f, 2}, {.21f, 3}, {1, 3}};
    const auto amount = static_cast<float>(std::min(std::abs(steering), 1.));
    const auto after = std::ranges::find_if(std::next(std::begin(nodes)), std::end(nodes), [&](const auto& node) { return amount <= node.steering; });
    const auto& [from, first] = *std::prev(after);
    const float steps = std::lerp(first, after->steps, (amount - from) / (after->steering - from));
    return steering < 0 ? -steps : steps;
}
}  // namespace

CarShape::CarShape(const ViewCar& car, const StripPoint& place, float larger)
    : place_(place), larger_(larger), slope_(static_cast<float>(car.rise) / section)
{
    const float steps = steps_of(car.steering);
    cosine_ = std::cos(steps * direction);
    sine_ = std::sin(steps * direction);
    const float wheels = steps * 5 * degree;
    wheel_cosine_ = std::cos(wheels);
    wheel_sine_ = std::sin(wheels);
    const float roll = car.wheel_phase ? 15 * degree : 0; // half of the way between two treads
    roll_cosine_ = std::cos(roll);
    roll_sine_ = std::sin(roll);
    place_.height -= static_cast<float>(car.water);
}

StripPoint CarShape::on_car(const StripPoint& point) const
{
    const float ahead = point.distance - pivot;
    const float right = point.lateral * cosine_ + ahead * sine_;
    const float along = (pivot + ahead * cosine_ - point.lateral * sine_) / flatness;
    return {place_.lateral + right * larger_, place_.height + (point.height + along * slope_) * larger_, place_.distance + along * larger_};
}

StripPoint CarShape::on_wheel(const StripPoint& point, bool front, float side) const
{
    const float up = point.height * roll_cosine_ - point.distance * roll_sine_;
    const float ahead = point.height * roll_sine_ + point.distance * roll_cosine_;
    const float turn_cosine = front ? wheel_cosine_ : 1, turn_sine = front ? wheel_sine_ : 0;
    return on_car({side * wheel_side + point.lateral * turn_cosine + ahead * turn_sine, (front ? axle_height_front : axle_height_rear) + up,
                   (front ? front_axle : rear_axle) + ahead * turn_cosine - point.lateral * turn_sine});
}

}  // namespace road
