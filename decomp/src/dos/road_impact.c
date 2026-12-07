#include <stddef.h>
#include <stdint.h>

struct RoadImpactCar {
    uint8_t before_speed[0x2c];
    uint32_t speed;
    uint8_t before_drag[0x40 - 0x30];
    uint32_t drag, lateral, lateral_fraction, steering;
    uint32_t turn_increment;
    int32_t base_turn_limit;
    uint8_t before_turn_force[0x74 - 0x58];
    uint32_t turn_force;
    uint8_t before_lateral_adjustment[0x8c - 0x78];
    uint32_t lateral_adjustment;
    uint8_t before_turn_ticks[0x98 - 0x90];
    uint16_t turn_ticks;
    uint8_t before_impact[0xbc - 0x9a];
    uint32_t target_impulse, applied_impulse;
    uint8_t before_flags[0xcc - 0xc4];
    uint32_t flags;
    uint8_t before_pending[0x100 - 0xd0];
    uint32_t pending_contact, pending_speed, special_timer;
    uint8_t before_contact_ticks[0x11c - 0x10c];
    int16_t protected_ticks;
};

typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    PLAYER = 0x2,
    CAR_CONTACT = 0x4000,
    SURFACE_CONTACT = 0x20000,
    CONTACT_LEFT = 0x200000,
    CONTACT_RIGHT = 0x400000,
    MAX_PENDING_SPEED = 0xa0000,
};

_Static_assert(offsetof(struct RoadImpactCar, lateral_fraction) == 0x48, "LE lateral fraction");
_Static_assert(offsetof(struct RoadImpactCar, base_turn_limit) == 0x54, "LE base turn limit");
_Static_assert(offsetof(struct RoadImpactCar, turn_force) == 0x74, "LE turn force");
_Static_assert(offsetof(struct RoadImpactCar, turn_ticks) == 0x98, "LE turn ticks");
_Static_assert(offsetof(struct RoadImpactCar, target_impulse) == 0xbc, "LE target impulse");
_Static_assert(offsetof(struct RoadImpactCar, flags) == 0xcc, "LE stored flags");
_Static_assert(offsetof(struct RoadImpactCar, pending_contact) == 0x100, "LE queued contact");
_Static_assert(offsetof(struct RoadImpactCar, protected_ticks) == 0x11c, "LE protection timer");

static uint32_t steering_ratio(uint32_t steering, int32_t limit)
{
    uint32_t magnitude = (int32_t)steering < 0 ? 0u - steering : steering;
    uint32_t divisor = limit < 0 ? 0u - (uint32_t)limit : (uint32_t)limit;
    uint32_t ratio = magnitude / divisor;
    uint32_t remainder = magnitude % divisor;

    /* Form the low 16 bits of (magnitude << 16) / divisor without a DOS runtime helper. */
    for (unsigned bit = 0; bit < 16; ++bit) {
        ratio <<= 1;
        remainder <<= 1;
        if (remainder >= divisor) {
            remainder -= divisor;
            ratio |= 1;
        }
    }
    return limit < 0 ? 0u - ratio : ratio;
}

static void start_impact(struct RoadImpactCar *car, uint32_t live_flags, uint8_t *base, uint32_t side)
{
    uint32_t force = 0;
    int rightward = side == CONTACT_RIGHT;
    if (live_flags & SURFACE_CONTACT) {
        if (rightward && (int32_t)car->steering < 0)
            car->steering = 0x10000;
        if (!rightward && (int32_t)car->steering > 0)
            car->steering = 0xffff0000;
    } else {
        force = steering_ratio(car->steering, car->base_turn_limit);
    }

    force += 0x4000;
    if (car->pending_contact != UINT32_MAX)
        force += 0x8333;
    if ((int32_t)force > 0x18000)
        force = 0x18000;
    car->target_impulse = force * (rightward ? 240u : 0u - 240u);
    car->applied_impulse = 0;
    car->flags &= ~side;
    if (car->protected_ticks <= 0 || !(live_flags & CAR_CONTACT)) {
        car->speed -= (uint32_t)((int32_t)car->speed >> 1);
        car->drag -= (uint32_t)((int32_t)car->drag >> 1);
    }
    if (car->flags & PLAYER)
        *(LeDword *)(base + 0x684d8) = (uintptr_t)base + 0x684ea;
}

static void advance_impact(struct RoadImpactCar *car, uint32_t ticks, int rightward)
{
    int32_t target = car->target_impulse;
    if (rightward ? target <= 0 : target >= 0)
        return;

    car->special_timer = 0;
    car->turn_ticks = 0;
    car->turn_force = 0;
    car->lateral_adjustment = 0;
    int32_t threshold = (uint32_t)target + (rightward ? 0u - 0x20000u : 0x20000u);

    /* The LE loop applies the first step before decrementing the tick count. */
    do {
        int32_t step = (int32_t)((uint32_t)target - car->applied_impulse) / 10;
        car->applied_impulse += (uint32_t)step;
        uint32_t previous_fraction = car->lateral_fraction;
        car->lateral_fraction += (uint32_t)step << 16;
        car->lateral += (uint32_t)(step >> 16) + (car->lateral_fraction < previous_fraction);

        int32_t progress = car->applied_impulse;
        if (rightward ? progress >= threshold : progress <= threshold) {
            car->target_impulse = 0;
            break;
        }
    } while (--ticks);
}

uint32_t road_impact_update(struct RoadImpactCar *car, uint32_t live_flags, uint8_t *base)
{
    uint32_t ticks = *(const LeDword *)(base + 0x14200);
    if (live_flags & CONTACT_RIGHT)
        start_impact(car, live_flags, base, CONTACT_RIGHT);
    advance_impact(car, ticks, 1);

    if (live_flags & CONTACT_LEFT)
        start_impact(car, live_flags, base, CONTACT_LEFT);
    advance_impact(car, ticks, 0);

    car->flags &= ~(CONTACT_LEFT | CONTACT_RIGHT | SURFACE_CONTACT | CAR_CONTACT);
    car->pending_contact = UINT32_MAX;
    uint32_t speed = car->pending_speed;
    if ((int32_t)speed >= 0) {
        if (speed > MAX_PENDING_SPEED)
            speed = MAX_PENDING_SPEED;
        car->speed = speed;
        car->drag = 0;
        car->pending_speed = UINT32_MAX;
    }
    return speed;
}
