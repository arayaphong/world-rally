#include <stddef.h>
#include <stdint.h>

struct RoadLateralCar {
    uint32_t previous_distance;
    uint8_t before_curve[0x10 - 4];
    uint32_t curve;
    uint8_t before_distance[0x24 - 0x14];
    uint32_t distance;
    uint8_t before_lateral[0x44 - 0x28];
    uint32_t lateral, lateral_fraction, steering;
    uint8_t before_turn_force[0x74 - 0x50];
    uint32_t turn_force;
    uint8_t before_lateral_adjustment[0x8c - 0x78];
    uint32_t lateral_adjustment;
    uint8_t before_flags[0xcc - 0x90];
    uint32_t flags;
};

struct RoadTrackRow {
    uint8_t before_heading[10];
    int16_t heading;
    uint8_t tail[2];
} __attribute__((packed));

/* Layout of the i386 PUSHAD frame. */
struct RoadLateralRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    TRACK = 0x684fe, TRACK_END = 0x684f6, PLAYER = 2, MOTION_ENABLED = 1,
    HISTORY = 0x30ffc, HISTORY_COUNT = 12, STEERING_HISTORY = 11,
    CAMERA_YAW = 0x30fec, CAMERA_LATERAL = 0x30ff4, CAMERA_RESET = 0x30fe0,
};

_Static_assert(sizeof(struct RoadTrackRow) == 14, "LE track row");
_Static_assert(offsetof(struct RoadLateralCar, curve) == 0x10, "LE curve compensation");
_Static_assert(offsetof(struct RoadLateralCar, distance) == 0x24, "LE track position");
_Static_assert(offsetof(struct RoadLateralCar, lateral_fraction) == 0x48, "LE lateral fraction");
_Static_assert(offsetof(struct RoadLateralCar, steering) == 0x4c, "LE steering");
_Static_assert(offsetof(struct RoadLateralCar, lateral_adjustment) == 0x8c, "LE lateral adjustment");
_Static_assert(offsetof(struct RoadLateralCar, flags) == 0xcc, "LE stored flags");

static void update_steering_history(uint8_t *base, uint32_t steering, uint32_t delta)
{
    LeDword *history = (void *)(base + HISTORY);
    history[STEERING_HISTORY + delta] = steering;
    int32_t difference = steering - history[STEERING_HISTORY + delta - 1];
    uint32_t step = difference / (int32_t)delta;
    for (uint32_t i = delta; i > 1; --i) {
        steering -= step;
        history[STEERING_HISTORY + i - 1] = steering;
    }
    *(LeDword *)(base + CAMERA_YAW) += history[0] * (12u * base[0x481cf]);
    for (unsigned i = 0; i < HISTORY_COUNT; ++i)
        history[i] = history[i + delta];
}

static uint32_t curve_step(const struct RoadTrackRow **row, const struct RoadTrackRow *first,
                           const struct RoadTrackRow *end, uint32_t span, struct RoadLateralRegisters *regs)
{
    int32_t heading = -((*row)->heading >> 2);
    ++*row;
    if (*row == end)
        *row = first;
    int32_t difference = -((*row)->heading >> 2) - heading;
    if (difference >= 1440)
        difference -= 2880;
    else if (difference <= -1440)
        difference += 2880;
    regs->ebx = heading;
    return (uint32_t)difference * 1024u * span;
}

static void move_along_curve(struct RoadLateralCar *car, const uint8_t *base,
                             struct RoadLateralRegisters *regs)
{
    const struct RoadTrackRow *first = (const void *)(base + TRACK);
    const struct RoadTrackRow *end = (const void *)(uintptr_t)*(const LeDword *)(base + TRACK_END);
    uint32_t before = car->previous_distance;
    uint32_t after = car->distance;
    if ((int32_t)after < (int32_t)before) {
        int32_t track_bytes = (uintptr_t)end - (uintptr_t)first;
        after += (uint32_t)(track_bytes / 14) * 64u;
    }
    uint32_t remaining = after - before;
    const struct RoadTrackRow *row = first + (before >> 6);
    /* The first span uses the 0x63 mask from the shipped LE instructions. */
    uint32_t span = (~before & 0x63u) + 1u;
    uint32_t curve = 0;
    while ((int32_t)span < (int32_t)remaining) {
        remaining -= span;
        curve += curve_step(&row, first, end, span, regs);
        span = 64;
    }
    uint32_t last = curve_step(&row, first, end, remaining, regs);
    curve += last;
    car->curve = curve;
    regs->eax = last;
    regs->ecx = remaining;
    regs->edi = (uintptr_t)row;

    if (car->flags & MOTION_ENABLED) {
        uint32_t fraction = curve << 16;
        uint32_t borrow = car->lateral_fraction < fraction;
        car->lateral_fraction -= fraction;
        car->lateral -= (uint32_t)((int32_t)curve >> 16) + borrow;
        regs->eax = fraction;
    }
}

void road_lateral_update(struct RoadLateralCar *car, uint8_t *base, struct RoadLateralRegisters *regs)
{
    uint32_t delta = *(const LeDword *)(base + 0x14200);
    if (regs->ebp & PLAYER)
        update_steering_history(base, car->steering, delta);

    uint32_t movement = (car->turn_force + car->lateral_adjustment + car->steering) * delta;
    if (regs->ebp & MOTION_ENABLED) {
        uint32_t fraction = car->lateral_fraction;
        car->lateral_fraction += movement << 16;
        car->lateral += (uint32_t)((int32_t)movement >> 16) + (car->lateral_fraction < fraction);
    }
    move_along_curve(car, base, regs);

    int32_t lateral = car->lateral;
    if (lateral <= -800 || lateral >= 800) {
        lateral = lateral < 0 ? -800 : 800;
        car->lateral = (uint32_t)lateral;
        car->lateral_fraction = 0;
    }
    regs->edx = 800;

    if (regs->ebp & PLAYER) {
        LeDword *camera = (void *)(base + CAMERA_LATERAL);
        uint32_t target = 0u - car->lateral;
        int32_t step = (int32_t)(target - *camera) >> 1;
        *camera += (uint32_t)step;
        *(LeDword *)(base + CAMERA_RESET) = 0;
        regs->eax = target;
        regs->ebx = step;
        regs->ecx = 0;
    }
}
