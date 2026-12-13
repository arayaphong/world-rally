#include <stddef.h>
#include <stdint.h>

struct RoadDistanceCar {
    uint8_t before_curve[0x10];
    uint32_t curve;
    uint8_t before_distance[0x24 - 0x14];
    uint32_t distance, distance_fraction, speed;
    uint8_t before_limit[0x3c - 0x30];
    uint32_t speed_limit, drag;
    uint8_t before_steering[0x4c - 0x44];
    uint32_t steering;
    uint8_t before_turn_force[0x74 - 0x50];
    uint32_t turn_force;
    uint8_t before_lateral_adjustment[0x8c - 0x78];
    uint32_t lateral_adjustment;
    uint8_t before_travel[0xc8 - 0x90];
    uint32_t travel;
};

struct RoadRankingEntry {
    uintptr_t car;
    uint32_t distance;
};

struct RoadDistanceRegisters {
    uint32_t ebx, edx, ecx, eax;
};

typedef uint32_t LeDword __attribute__((aligned(1)));

_Static_assert(offsetof(struct RoadDistanceCar, distance_fraction) == 0x28, "LE distance fraction");
_Static_assert(offsetof(struct RoadDistanceCar, speed_limit) == 0x3c, "LE speed limit");
_Static_assert(offsetof(struct RoadDistanceCar, steering) == 0x4c, "LE steering");
_Static_assert(offsetof(struct RoadDistanceCar, turn_force) == 0x74, "LE turn force");
_Static_assert(offsetof(struct RoadDistanceCar, lateral_adjustment) == 0x8c, "LE lateral adjustment");
_Static_assert(offsetof(struct RoadDistanceCar, travel) == 0xc8, "LE travel counter");
_Static_assert(sizeof(struct RoadRankingEntry) == 8, "LE ranking entry");

extern uint64_t road_distance_idiv(int64_t numerator, int32_t divisor);

void road_distance_update(struct RoadDistanceCar *car, uint32_t flags, const uint8_t *base,
                          struct RoadDistanceRegisters *registers)
{
    uint32_t delta = *(const LeDword *)(base + 0x14200);
    uint32_t net_speed = car->speed - car->drag;
    uint32_t steer = car->turn_force + car->lateral_adjustment + car->steering;
    uint32_t drift = car->curve - steer * delta;
    if ((int32_t)drift < 0)
        drift = 0u - drift;
    uint32_t penalty = (drift * (net_speed >> 16)) >> 5;
    int64_t product = (int64_t)(int32_t)net_speed * (int32_t)delta;
    uint32_t advance = (uint32_t)product - penalty;
    if ((int32_t)advance < 0)
        advance = 0;

    registers->ecx = delta;
    registers->edx = (uint64_t)product >> 32;
    const struct RoadRankingEntry *tail = (const void *)(base + 0x5c394);
    if ((flags & 1u) && tail[1].car == (uintptr_t)car) {
        int32_t gap = tail[0].distance - tail[1].distance;
        if (gap < 0)
            gap = 0;
        if (gap > 0x680)
            gap = 0x680;
        int64_t numerator = (int64_t)(gap << 5) * (int32_t)car->speed;
        uint64_t result = road_distance_idiv(numerator, (int32_t)car->speed_limit);
        registers->ecx = (uint32_t)result;
        registers->edx = result >> 32;
        advance += (uint32_t)result;
    }

    uint32_t integer = (uint32_t)((int32_t)advance >> 16);
    uint32_t fraction = car->distance_fraction;
    car->distance_fraction += advance << 16;
    car->distance += integer + (car->distance_fraction < fraction);
    /* The travel counter adds the integral part before carry. */
    car->travel += integer;
    registers->ebx = integer;
    registers->eax = car->travel;
}
