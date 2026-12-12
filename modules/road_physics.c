/* The native scene keeps game-owned values between calls and adapts them to
   the fixed-point speed and Set 1 keyboard calculations used by LE2C. */
#include "../decomp/src/dos/road_speed.c"
#include "../decomp/src/dos/road_keyboard.c"

void road_speed_request_brake_effect(struct RoadSpeedCar *car)
{
    car->effect_accumulator = 0;
}

uint32_t road_input(const uint8_t bindings[6], const uint8_t key_down[256])
{
    struct RoadKeyboardResult result;
    const int16_t steering = 0;
    const uint16_t locked = 0;
    road_keyboard_read(3, bindings, key_down, &steering, &locked, &result);
    return result.flags;
}

uint32_t road_next_speed(uint32_t current, uint32_t rate, uint32_t limit, uint32_t flags)
{
    struct RoadSpeedCar car = {.speed = current, .rate = rate, .limit = limit};
    struct RoadSpeedTimers timers = {0};
    if (car.speed > car.limit)
        car.speed -= rate < car.speed - car.limit ? rate : car.speed - car.limit;
    else
        road_speed_update(&car, flags, &timers, 1, 0);
    return car.speed;
}
