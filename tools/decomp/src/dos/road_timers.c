#include <stddef.h>
#include <stdint.h>

struct RoadTimerCar {
    uint8_t before_distance[0x24];
    uint32_t distance, distance_fraction;
    uint8_t before_lateral[0x44 - 0x2c];
    uint32_t lateral, lateral_fraction;
    uint8_t before_height[0x60 - 0x4c];
    uint32_t height;
    uint8_t before_flags[0xcc - 0x64];
    uint32_t flags, previous_flags;
    uint8_t before_finish[0xe4 - 0xd4];
    uint32_t finish_rank;
    uint8_t before_cooldown[0x10c - 0xe8];
    uint32_t cooldown;
    uint8_t before_selector[4];
    uint32_t selector;
    uint16_t boost, reverse, protection;
};

struct RoadTimerObject {
    uint16_t id, lateral;
} __attribute__((packed));

struct RoadTimerMovingSlot {
    struct RoadTimerObject *object;
    uint32_t velocity;
};

struct RoadTimerRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    DELTA = 0x14200, PREVIEW_SPEED = 0x511da, FAST = 0x511de, SLOW = 0x511e2,
    COUNTDOWN = 0x593de, TARGET = 0x5294c, TARGET_TIME = 0x5294e,
    MOVING_COUNT = 0x529ca, MOVING_LIST = 0x529cc, CAR_TABLE = 0x4f698, CAR_STRIDE = 0x148,
    ACCELERATE = 0x20000000, COMMAND = 0x10000, REVERSE = 0x08000000,
};

_Static_assert(offsetof(struct RoadTimerCar, flags) == 0xcc, "LE flags");
_Static_assert(offsetof(struct RoadTimerCar, finish_rank) == 0xe4, "LE finish rank");
_Static_assert(offsetof(struct RoadTimerCar, cooldown) == 0x10c, "LE command cooldown");
_Static_assert(offsetof(struct RoadTimerCar, boost) == 0x118, "LE boost timer");
_Static_assert(offsetof(struct RoadTimerCar, reverse) == 0x11a, "LE reverse timer");
_Static_assert(offsetof(struct RoadTimerCar, protection) == 0x11c, "LE protection timer");
_Static_assert(sizeof(struct RoadTimerMovingSlot) == 8, "LE timer object slot");

void road_timers_before_speed(struct RoadTimerCar *car, uint8_t *base, struct RoadTimerRegisters *regs)
{
    if ((int32_t)*(const LeDword *)(base + COUNTDOWN) <= 0 && (regs->ebp & 3u) == 3u) {
        uint32_t delta = *(LeDword *)(base + DELTA);
        regs->eax = delta;
        LeDword *fast = (void *)(base + FAST);
        LeDword *slow = (void *)(base + SLOW);
        if ((int32_t)*fast > 0)
            *fast -= delta;
        if ((int32_t)*slow > 0)
            *slow -= delta;
        LeDword *preview = (void *)(base + PREVIEW_SPEED);
        if ((int32_t)*preview >= 0xf000) {
            LeDword *timer = (int32_t)*preview > 0x12000 ? slow : fast;
            *timer = 0xc8;
            *preview = 0;
        }
    }
    if ((regs->ebp & 1u) && car->finish_rank != UINT32_MAX) {
        car->flags &= ~ACCELERATE;
        regs->ebp &= ~ACCELERATE;
    }
}

void road_timers_store_flags(struct RoadTimerCar *car, uint32_t flags)
{
    car->flags &= 0xf7f77fffu;
    car->previous_flags = flags;
}

void road_timers_icon(struct RoadTimerCar *car, uint8_t *base, struct RoadTimerRegisters *regs)
{
    uint32_t code = car->selector + 9;
    if ((int32_t)car->cooldown > 0) {
        car->cooldown -= *(const LeDword *)(base + DELTA);
        uint32_t mixed = (car->lateral | car->lateral_fraction) ^ car->distance;
        mixed += car->distance_fraction;
        mixed -= car->height;
        mixed *= *(const LeDword *)(base + 0x6805c);
        code = (code & ~255u) | (((mixed + (mixed >> 8)) & 7u) + 8u);
        regs->ebx = mixed;
    }
    base[0x4a0c0] = code;
    regs->eax = code;
}

static void move_timed_objects(uint8_t *base, uint32_t delta, struct RoadTimerRegisters *regs)
{
    unsigned count = *(const LeWord *)(base + MOVING_COUNT);
    if (!count)
        return;

    struct RoadTimerMovingSlot *slot = (void *)(base + MOVING_LIST);
    for (unsigned i = 0; i < count; ++i) {
        struct RoadTimerObject *object = slot[i].object;
        uint32_t velocity = slot[i].velocity;
        uint32_t step = velocity * delta;
        object->lateral += step;
        int16_t position = object->lateral;
        if ((position <= -400 && (int32_t)velocity <= 0) ||
            (position >= 1200 && (int32_t)velocity >= 0))
            slot[i].velocity = 0u - velocity;
        regs->eax = step;
        regs->ebx = (uintptr_t)object;
    }
    regs->ecx = 0;
}

void road_timers_after_command(struct RoadTimerCar *car, uint8_t *base, struct RoadTimerRegisters *regs)
{
    uint32_t delta = *(const LeDword *)(base + DELTA);
    move_timed_objects(base, delta, regs);
    if ((int16_t)car->boost > 0) {
        car->boost -= delta;
        regs->eax = delta;
    }
    if ((int16_t)car->reverse > 0) {
        car->reverse -= delta;
        regs->eax = delta;
    }
    if ((int16_t)*(const LeWord *)(base + TARGET_TIME) > 0) {
        int32_t offset = (uintptr_t)car - (uintptr_t)(base + CAR_TABLE);
        int32_t slot = offset / CAR_STRIDE;
        regs->eax = slot;
        regs->ebx = CAR_STRIDE;
        regs->edx = offset % CAR_STRIDE;
        if ((uint16_t)slot != *(const LeWord *)(base + TARGET))
            car->flags |= REVERSE;
    }
    if ((int16_t)car->protection > 0) {
        car->protection -= delta;
        regs->eax = delta;
    }
    car->flags &= ~COMMAND;
}

void road_timers_expire_target(uint8_t *base, struct RoadTimerRegisters *regs)
{
    LeWord *slot = (void *)(base + TARGET);
    if (*slot != UINT16_MAX) {
        uint32_t delta = *(const LeDword *)(base + DELTA);
        LeWord *time = (void *)(base + TARGET_TIME);
        *time -= delta;
        if ((int16_t)*time <= 0)
            *slot = UINT16_MAX;
        regs->eax = delta;
    }
}
