#include <stddef.h>
#include <stdint.h>

struct RoadSpeedCar {
    uint8_t before_speed[0x2c];
    uint32_t speed;
    uint32_t rate;
    uint8_t before_limit[0x3c - 0x34];
    uint32_t limit;
    uint8_t before_effect[0xf0 - 0x40];
    uint32_t effect_accumulator;
};

/* The countdown fields sit at LE 0x511DA, which is only word-aligned. */
typedef uint32_t RoadUnalignedDword __attribute__((aligned(1)));

struct RoadSpeedTimers {
    RoadUnalignedDword preview;
    RoadUnalignedDword boost;
    RoadUnalignedDword slow;
};

_Static_assert(offsetof(struct RoadSpeedCar, speed) == 0x2c, "LE speed offset");
_Static_assert(offsetof(struct RoadSpeedCar, rate) == 0x30, "LE acceleration offset");
_Static_assert(offsetof(struct RoadSpeedCar, limit) == 0x3c, "LE speed limit offset");
_Static_assert(offsetof(struct RoadSpeedCar, effect_accumulator) == 0xf0, "LE effect offset");
_Static_assert(sizeof(struct RoadSpeedTimers) == 12, "LE timer layout");

extern void road_speed_request_brake_effect(struct RoadSpeedCar *car);

void road_speed_update(struct RoadSpeedCar *car, uint32_t flags,
                       volatile struct RoadSpeedTimers *timers,
                       uint32_t delta, int32_t countdown)
{
    int player_path = (flags & 3u) == 3u;
    if (countdown > 0 && !player_path)
        return;

    volatile RoadUnalignedDword *destination = countdown > 0 ? &timers->preview : &car->speed;
    uint32_t step = car->rate * delta;
    uint32_t speed = *destination;

    /* Keep the low 32 bits of the game arithmetic. Only the clamps and
       timer comparisons interpret the bits as signed on the DOS target. */
    if (flags & UINT32_C(0x20000000)) {
        if (player_path) {
            if ((int32_t)timers->boost > 0)
                step <<= 2;
            if ((int32_t)timers->slow > 0)
                step >>= 2;
        }
        speed += step;
        if ((int32_t)speed > (int32_t)car->limit)
            speed = car->limit;
    } else {
        speed -= step;
        if (flags & UINT32_C(0x10000000)) {
            speed -= step * 3u;
            car->effect_accumulator = 0;
            if ((int32_t)car->speed > 0)
                road_speed_request_brake_effect(car);
        }
        if ((int32_t)speed < 0)
            speed = 0;
    }
    *destination = speed;
}
