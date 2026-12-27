#include "road_steering.h"
#include "road_controller.h"
#include "road_sim_physics.h"

#include <algorithm>

namespace road {
namespace {

constexpr std::uint32_t both_sides = kLeft | kRight;
constexpr std::int32_t slowest_step = 0x51e;        // of the wheel in a tick
constexpr std::uint32_t speed_below_limit = 0x28000; // from where the full lock makes the car slide
constexpr std::int32_t change_time = 30 * fixed_one; // ticks, for a surface with the drag 1

int surface_key(const Surface& surface)
{
    return (surface.id & 0xff) | (surface.turn_drag_divisor >> 12) << 8 | (surface.turn_delay_factor >> 12) << 20;
}

// For a moment after the wheel turned to another side, the car goes on in its old way. Then that ends slowly,
// and at once on another surface.
void step_change_of_side(CarSteering& steering, const Surface& surface)
{
    if (const int key = surface_key(surface); steering.surface_key != key) {
        steering.slide = steering.slide_goal = steering.slide_time = 0;
        steering.surface_key = key;
    }
    if (steering.slide_time != 0) {
        steering.slide_time = toward_zero(steering.slide_time, fixed_one);
        steering.slide = steering.slide_goal - steering.wheel;
    } else {
        steering.slide = toward_zero(steering.slide, 0x2000);
    }
}

// The full lock at high speed makes the car slide after some time.
void step_lock(Car& car, const Surface& surface, const Pace& pace)
{
    CarSteering& steering = car.steering;
    ++steering.lock_ticks;
    if (steering.lock_ticks < fixed_mul(car_tuning(car.id).base_turn_delay, surface.turn_delay_factor)) return;
    steering.force = -steering.wheel;
    const std::uint64_t drag = (std::uint64_t{pace.rate} << 16) / static_cast<std::uint32_t>(surface.turn_drag_divisor);
    steering.drag = std::min(steering.drag + static_cast<std::uint32_t>(drag), car.speed >> 2);
}

}  // namespace

void end_slide(Car& car)
{
    car.speed -= std::min(car.speed, car.steering.drag);
    car.steering.drag = 0;
    car.steering.lock_ticks = 0;
    car.steering.force = 0;
}

void steer(Car& car, std::uint32_t buttons, std::int32_t amount, const Surface& surface, const Pace& pace)
{
    CarSteering& steering = car.steering;
    const CarTuning& tuning = car_tuning(car.id);
    const std::uint32_t last_side = steering.last_buttons & both_sides;
    steering.drag = std::min(steering.drag, car.speed);
    step_change_of_side(steering, surface);
    if (car.speed == 0) {
        end_slide(car);
        steering.wheel = 0;
        car.steer = 0;
        steering.last_buttons = buttons;
        return;
    }

    if ((buttons & both_sides) == both_sides) buttons &= ~both_sides;
    steering.last_buttons = buttons;
    const auto full_step = static_cast<std::int32_t>(tuning.turn_rate);
    const auto speed_ratio = static_cast<std::int32_t>((std::uint64_t{car.speed} << 16) / tuning.top);
    const std::int32_t step = std::max(slowest_step, std::min(full_step, fixed_mul(speed_ratio, full_step)));

    if (const int side = steer_direction(buttons); side == 0) {
        end_slide(car);
        steering.wheel = toward_zero(steering.wheel, step);
    } else {
        const auto lock = static_cast<std::int32_t>(tuning.turn + (buttons & kAccelerate ? 0 : tuning.turn >> 2));
        // How far the wheel is on this side. It leaves the other side at once.
        const std::int32_t from = std::max(0, side * steering.wheel);
        const bool full = amount >= WRF_STEERING_FULL;
        // A stick chooses where the wheel stops. It turns there no faster than a key would, and never slides.
        const std::int32_t goal = full ? from + step : fixed_mul(lock, amount);
        const std::int32_t to = std::clamp(goal, from - step, from + step);
        steering.wheel = side * (full ? std::min(to, lock) : to);

        const bool same_side = last_side & buttons;
        const bool fast = car.speed + speed_below_limit >= pace.limit;
        if (full && to > lock && same_side && fast) step_lock(car, surface, pace);
        else end_slide(car);
        if (!same_side) {
            steering.slide_goal = steering.wheel + steering.slide;
            steering.slide = 0;
            steering.slide_time = fixed_mul(change_time, surface.turn_drag_divisor);
        }
    }
    car.steer = from_fixed(steering.wheel);
}

}  // namespace road
