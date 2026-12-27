#include "road.h"

#include <algorithm>
#include <cmath>

namespace road {
namespace {

constexpr int circle = 1440;
constexpr int height_above_ground = 99;

// The place of a picture behind the road, which is as wide as the screen and repeats itself.
std::int64_t scroll(std::int64_t position, std::int64_t motion)
{
    constexpr int bits = 17;
    position -= motion;
    const auto column = static_cast<int>(position >> bits);
    const std::int64_t period = std::int64_t{width} << bits;
    return column > 0 ? position - period : column <= -width ? position + period : position;
}

// The direction of the road, between those of two rows.
int heading_of(const Segment& row, const Segment& next, int way)
{
    const int here = -(row.heading >> 3);
    int change = -(next.heading >> 3) - here;
    if (change >= circle / 2) change -= circle;
    else if (change <= -circle / 2) change += circle;
    return here * fixed_one + change * way * (fixed_one / section);
}

}  // namespace

void Camera::advance(const TrackData& track, const Car& car)
{
    // ROAD reads the integral distance and interpolates between MAP rows in 16.16.
    const auto distance = static_cast<int>(std::fmod(car.progress, double(track.length())));
    const int index = distance / section, way = distance % section;
    const Segment &row = track.segment_at(index), &next = track.segment_at(index + 1);
    const int rise = row.elevation - track.segment_at(index - 1).elevation;
    const int next_rise = next.elevation - row.elevation;
    const int ground_slope = (rise * (section - way) + next_rise * way) * (fixed_one / (section * section));
    slope += (ground_slope - slope) >> 3;
    fly_in -= fly_in >> 5;
    const bool above_road = car.airborne() || car.height.deck;
    y = (above_road ? car.height.base >> 16 : row.elevation + (next_rise * way >> 6)) + height_above_ground +
        (fly_in >> 16);

    // The original moves the view once for each picture, and draws one in each of the first two ticks and then
    // in every other tick. The wheel turns the view with a delay.
    ++ticks;
    const int steering = steering_history.front();
    std::ranges::rotate(steering_history, steering_history.begin() + 1);
    steering_history.back() = to_fixed(car.steer);
    const bool first_pictures = ticks <= 2;
    if (!first_pictures && ticks % 2) return;

    x += (-floor_to_int(car.lateral) - x) >> 1;
    turn_to(static_cast<int>((target_yaw + std::int64_t{steering} * (12 * track.setup.camera)) % (circle * fixed_one)),
            first_pictures);
    target_yaw = heading_of(row, next, way);
}

// Turn the shorter way, at once or by a quarter of it.
void Camera::turn_to(int target, bool at_once)
{
    constexpr int turn = circle * fixed_one;
    if (yaw - target >= turn / 2) yaw -= turn;
    else if (yaw - target <= -turn / 2) yaw += turn;
    const int change = at_once ? target - yaw : (target - yaw) >> 2;
    yaw += change;
    // ROAD +0x30db1 sends yaw at full speed to the overlay and 3/2 to
    // the backing image. The sky drawer normalizes each origin once per frame.
    front_scroll = scroll(front_scroll, std::int64_t{change} * 2);
    back_scroll = scroll(back_scroll, std::int64_t{change} * 3);
}

}  // namespace road
