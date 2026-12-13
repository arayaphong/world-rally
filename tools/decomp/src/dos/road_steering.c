#include <stddef.h>
#include <stdint.h>

struct RoadSteeringCar {
    uint8_t before_descriptor[0x14];
    uintptr_t previous_descriptor;
    uint8_t before_speed[0x2c - 0x18];
    uint32_t speed, rate, base_speed;
    uint8_t before_speed_limit[4];
    uint32_t speed_limit, turn_drag;
    uint8_t before_steering[8];
    uint32_t steering, turn_increment, base_turn_limit, base_turn_increment, turn_limit;
    uint8_t before_turn_force[0x74 - 0x60];
    uint32_t turn_force;
    uint8_t before_lateral_adjustment[0x8c - 0x78];
    uint32_t lateral_adjustment, lateral_target, lateral_timer;
    uint16_t turn_ticks;
    int16_t base_turn_delay;
    uint8_t before_flags[0xcc - 0x9c];
    uint32_t flags, previous_flags;
    uint8_t before_effect[0xf0 - 0xd4];
    uint32_t effect_accumulator;
    uint8_t before_special_timer[0x108 - 0xf4];
    int32_t special_timer;
};

struct RoadSteeringSurface {
    uint8_t before_delay_factor[4];
    uint32_t turn_delay_factor;
    uint8_t before_drag_divisor[4];
    uint32_t turn_drag_divisor;
} __attribute__((packed));

_Static_assert(offsetof(struct RoadSteeringCar, previous_descriptor) == 0x14, "LE previous descriptor");
_Static_assert(offsetof(struct RoadSteeringCar, speed) == 0x2c, "LE speed");
_Static_assert(offsetof(struct RoadSteeringCar, turn_drag) == 0x40, "LE steering drag");
_Static_assert(offsetof(struct RoadSteeringCar, steering) == 0x4c, "LE steering rate");
_Static_assert(offsetof(struct RoadSteeringCar, turn_limit) == 0x5c, "LE steering limit");
_Static_assert(offsetof(struct RoadSteeringCar, turn_force) == 0x74, "LE steering force");
_Static_assert(offsetof(struct RoadSteeringCar, lateral_adjustment) == 0x8c, "LE lateral adjustment");
_Static_assert(offsetof(struct RoadSteeringCar, turn_ticks) == 0x98, "LE turn ticks");
_Static_assert(offsetof(struct RoadSteeringCar, flags) == 0xcc, "LE current flags");
_Static_assert(offsetof(struct RoadSteeringCar, effect_accumulator) == 0xf0, "LE effect accumulator");
_Static_assert(offsetof(struct RoadSteeringCar, special_timer) == 0x108, "LE special timer");
_Static_assert(offsetof(struct RoadSteeringSurface, turn_drag_divisor) == 0x0c, "LE descriptor drag divisor");

extern uint32_t road_steering_idiv(uint32_t low, int32_t high, int32_t divisor);

static const uint32_t left_mask = UINT32_C(0x80000000);
static const uint32_t right_mask = UINT32_C(0x40000000);
static const uint32_t accelerate_mask = UINT32_C(0x20000000);

static uint32_t fixed_product(uint32_t first, uint32_t second)
{
    return (uint32_t)((uint64_t)((int64_t)(int32_t)first * (int32_t)second) >> 16);
}

void road_steering_coefficients(struct RoadSteeringCar *car, uint32_t flags)
{
    uint32_t ratio = road_steering_idiv(car->speed << 16, (int32_t)car->speed >> 16, (int32_t)car->base_speed);
    if (flags & 1u) {
        uint32_t limit = car->base_turn_limit;
        if (!(flags & accelerate_mask))
            limit += (uint32_t)((int32_t)limit >> 2);
        car->turn_limit = limit;
    }
    uint32_t increment = fixed_product(ratio, car->base_turn_increment);
    car->turn_increment = (int32_t)increment <= (int32_t)car->base_turn_increment
                              ? increment : car->base_turn_increment;
}

void road_steering_clamp_drag(struct RoadSteeringCar *car)
{
    if ((int32_t)car->speed < (int32_t)car->turn_drag)
        car->turn_drag = car->speed;
}

static uint32_t approach_zero(uint32_t value, uint32_t step)
{
    if ((int32_t)value <= 0) {
        value += step;
        return (int32_t)value > 0 ? 0 : value;
    }
    value -= step;
    return (int32_t)value < 0 ? 0 : value;
}

void road_steering_decay(struct RoadSteeringCar *car, const struct RoadSteeringSurface *surface, uint32_t delta)
{
    if (car->previous_descriptor != (uintptr_t)surface) {
        car->lateral_adjustment = 0;
        car->lateral_target = 0;
        car->lateral_timer = 0;
    }
    car->previous_descriptor = (uintptr_t)surface;
    if (car->lateral_timer) {
        car->lateral_timer = approach_zero(car->lateral_timer, delta << 16);
        car->lateral_adjustment = car->lateral_target - car->steering;
    } else if (car->lateral_adjustment) {
        car->lateral_adjustment = approach_zero(car->lateral_adjustment, 0x2000);
    }
}

static void clear_turn_drag(struct RoadSteeringCar *car)
{
    car->speed -= car->turn_drag;
    car->turn_drag = 0;
    car->turn_ticks = 0;
    car->turn_force = 0;
}

static void continue_turn(struct RoadSteeringCar *car, const struct RoadSteeringSurface *surface,
                          uint32_t delta, uint32_t steering)
{
    car->turn_ticks += (uint16_t)delta;
    uint32_t product = (uint32_t)(int32_t)car->base_turn_delay * surface->turn_delay_factor;
    int16_t delay = (int16_t)(product >> 16);
    if ((int16_t)car->turn_ticks < delay)
        return;

    car->turn_force = 0u - steering;
    /* The rate numerator in LE is zero extended, unlike the coefficient path. */
    uint32_t scaled_rate = road_steering_idiv(car->rate << 16, car->rate >> 16, (int32_t)surface->turn_drag_divisor);
    uint32_t drag = car->turn_drag + scaled_rate;
    uint32_t maximum_drag = car->speed >> 2;
    if ((int32_t)drag < (int32_t)maximum_drag)
        car->effect_accumulator = 0;
    else
        drag = maximum_drag;
    car->turn_drag = drag;
}

uint32_t road_steering_update(struct RoadSteeringCar *car, uint32_t flags,
                             const struct RoadSteeringSurface *surface, uint32_t delta,
                             unsigned check_stationary)
{
    if (check_stationary && car->speed == 0) {
        car->steering = 0;
        return flags;
    }

    const uint32_t direction_mask = left_mask | right_mask;
    uint32_t direction = flags & direction_mask;
    if (direction == direction_mask) {
        flags &= ~direction_mask;
        car->flags &= ~direction_mask;
        direction = 0;
    }
    if (!direction) {
        clear_turn_drag(car);
        /* LE computes a neutral angle in EAX and exits without storing it. */
        return flags;
    }

    uint32_t step = car->turn_increment * delta;
    uint32_t steering = car->steering;
    uint32_t limit = car->turn_limit;
    int past_limit;
    if (direction == left_mask) {
        steering -= step;
        limit = 0u - limit;
        past_limit = (int32_t)steering < (int32_t)limit;
    } else {
        steering += step;
        past_limit = (int32_t)steering > (int32_t)limit;
    }
    if (past_limit)
        steering = limit;

    int same_direction = (car->previous_flags & direction) != 0;
    if (past_limit && same_direction && (int32_t)car->speed >= (int32_t)(car->speed_limit - 0x28000u))
        continue_turn(car, surface, delta, steering);
    else
        clear_turn_drag(car);

    if (!same_direction) {
        car->lateral_target = car->steering + car->lateral_adjustment;
        car->lateral_adjustment = 0;
        uint32_t factor = surface->turn_drag_divisor;
        if (car->special_timer > 0)
            factor <<= 3;
        car->lateral_timer = fixed_product(0x1e0000, factor);
    }
    car->steering = steering;
    return flags;
}
