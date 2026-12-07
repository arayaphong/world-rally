#include <stddef.h>
#include <stdint.h>

struct RoadHeightCar {
    uint8_t before_distance[0x24];
    uint32_t distance, distance_fraction, speed;
    uint8_t before_base_speed[4];
    uint32_t base_speed;
    uint8_t before_drag[8];
    uint32_t drag, lateral, lateral_fraction, steering;
    uint8_t before_height[0x10];
    uint32_t height, height_rate, obstacle_motion;
    uint8_t before_ground[4];
    uint32_t ground, turn_force, height_offset, height_correction;
    uint32_t arc_remaining, base_launch, arc_initial, lateral_adjustment, lateral_target, lateral_timer;
    uint16_t turn_ticks;
    uint8_t before_bounces[2];
    uint16_t bounces;
    uint8_t before_visual_hold[2];
    uint16_t visual_hold;
    uint8_t before_animation[2];
    uint16_t animation, surface_ticks;
    uint8_t before_surface_id[4];
    uint16_t surface_id, recovery_delay, recovery_aux;
    uint8_t before_ramp[6];
    uint32_t ramp_height;
    uint8_t before_vertical_effect[8];
    uint32_t vertical_effect;
    uint8_t before_flags[4];
    uint32_t flags, previous_flags;
    uint8_t before_obstacle[0x18];
    uint32_t obstacle;
    uint8_t before_recovery_cycle[8];
    uint16_t recovery_cycle, recovery_blink;
    uint32_t recovery_distance, pending_contact, pending_speed, special_timer;
    uint8_t before_boost[0xc];
    uint16_t boost, steering_timer, contact_timer;
    uint8_t before_bounce_timer[4];
    uint16_t bounce_timer;
};

struct RoadHeightRow {
    uint8_t before_height[2];
    int16_t height;
    uint8_t before_center[2];
    uint16_t center_surface;
    uint8_t before_lateral[4];
    uint16_t recovery_lateral;
} __attribute__((packed));

typedef uint16_t UnalignedWord __attribute__((aligned(1)));
typedef uint32_t UnalignedDword __attribute__((aligned(1)));

_Static_assert(offsetof(struct RoadHeightCar, distance) == 0x24, "LE position");
_Static_assert(offsetof(struct RoadHeightCar, height) == 0x60, "LE height");
_Static_assert(offsetof(struct RoadHeightCar, arc_remaining) == 0x80, "LE arc");
_Static_assert(offsetof(struct RoadHeightCar, bounces) == 0x9c, "LE bounce budget");
_Static_assert(offsetof(struct RoadHeightCar, recovery_delay) == 0xae, "LE recovery delay");
_Static_assert(offsetof(struct RoadHeightCar, ramp_height) == 0xb8, "LE ramp height");
_Static_assert(offsetof(struct RoadHeightCar, flags) == 0xcc, "LE flags");
_Static_assert(offsetof(struct RoadHeightCar, obstacle) == 0xec, "LE obstacle height");
_Static_assert(offsetof(struct RoadHeightCar, recovery_distance) == 0xfc, "LE recovery distance");
_Static_assert(offsetof(struct RoadHeightCar, boost) == 0x118, "LE boost");
_Static_assert(offsetof(struct RoadHeightCar, bounce_timer) == 0x122, "LE bounce timer");
_Static_assert(sizeof(struct RoadHeightRow) == 14, "LE track record");

extern void road_height_recovery_effect(struct RoadHeightCar *car);
extern void road_height_landing_effect(struct RoadHeightCar *car);
extern void road_height_takeoff_effect(struct RoadHeightCar *car);

enum {
    DRIVER = 1u, PLAYER = 2u, LOW_LAUNCH = 1u << 15, SURFACE_FLAG = 1u << 17,
    LAUNCH = 1u << 19, RETURN_OFFSET = 1u << 20, RECOVER = 1u << 23,
    CONTACT = 1u << 24, DESCENDING = 1u << 25, ASCENDING = 1u << 26, RAMP = 1u << 27,
    IN_AIR = DESCENDING | ASCENDING | RAMP,
};
enum { RESUME_SPEED, RESUME_STEERING, RESUME_AFTER_STEERING };
static const uint32_t no_obstacle = 0x7fffffff;

static int32_t signed32(uint32_t value)
{
    return (int32_t)value;
}

static uint32_t fixed_multiply(uint32_t left, uint32_t right)
{
    return (uint32_t)((uint64_t)((int64_t)signed32(left) * signed32(right)) >> 16);
}

static const struct RoadHeightRow *track_first(const uint8_t *base)
{
    return (const void *)(base + 0x684fe);
}

static const struct RoadHeightRow *track_end(const uint8_t *base)
{
    return (const void *)(uintptr_t)*(const UnalignedDword *)(base + 0x684f6);
}

static const struct RoadHeightRow *track_at(const uint8_t *base, uint32_t distance)
{
    return track_first(base) + (distance >> 6);
}

static const struct RoadHeightRow *previous_row(const uint8_t *base, const struct RoadHeightRow *row)
{
    return row == track_first(base) ? track_end(base) - 1 : row - 1;
}

static void set_track_event(uint8_t *base, uint32_t offset)
{
    *(UnalignedDword *)(base + 0x684d8) = (uintptr_t)base + offset;
}

static void clear_height_offsets(struct RoadHeightCar *car)
{
    car->height_offset = 0;
    car->height_correction = 0;
}

static void land_at(struct RoadHeightCar *car, uint32_t height)
{
    car->height = height;
    clear_height_offsets(car);
}

static void start_fall(struct RoadHeightCar *car, uint16_t bounces)
{
    car->bounces = bounces;
    car->arc_remaining = 0;
    car->obstacle_motion = 0;
    car->flags = (car->flags | DESCENDING) & ~CONTACT;
}

static int past_crest(const struct RoadHeightCar *car, const uint8_t *base)
{
    const struct RoadHeightRow *row = track_at(base, car->distance);
    const struct RoadHeightRow *previous = previous_row(base, row);
    if (previous->height <= previous_row(base, previous)->height || previous->height <= row->height)
        return 0;
    int16_t height = row->height;
    const struct RoadHeightRow *end = track_end(base);
    for (unsigned i = 0; i < 5; ++i) {
        if (++row >= end)
            row = track_first(base);
        if (height <= row->height)
            return signed32(car->speed) >= 0x70000;
        height = row->height;
    }
    return 0;
}

void road_height_contact(struct RoadHeightCar *car, uint32_t sampled_height, uint8_t *base)
{
    if (car->previous_flags & RETURN_OFFSET) {
        car->height = sampled_height;
        return;
    }
    uint32_t effective = car->height + car->height_offset - car->height_correction;
    uint32_t obstacle = car->obstacle;
    if (car->flags & DESCENDING) {
        if (obstacle != no_obstacle) {
            if (signed32(effective) > signed32(obstacle))
                return;
            if (signed32(effective + 0x2e0000u) >= signed32(obstacle)) {
                car->flags |= CONTACT;
                land_at(car, obstacle);
                return;
            }
        }
        if (car->height_offset)
            car->height += (uint32_t)(signed32(car->ground - car->height) >> 3);
        if (signed32(effective) > signed32(sampled_height))
            return;
        if (car->vertical_effect) {
            if (signed32(effective) <= signed32(car->vertical_effect)) {
                car->flags |= RECOVER | RETURN_OFFSET;
                road_height_recovery_effect(car);
            }
            return;
        }
        if ((car->flags & PLAYER) && signed32(car->height_correction) >= 0x1f0000)
            set_track_event(base, 0x684ee);
        car->flags |= CONTACT;
        land_at(car, sampled_height);
        return;
    }
    if (car->flags & (ASCENDING | RAMP)) {
        if (obstacle == no_obstacle || signed32(effective + 0x3e0000u) < signed32(obstacle))
            car->height += (uint32_t)(signed32(car->ground - car->height) >> 2);
        else if (signed32(effective + 0x100000u) <= signed32(obstacle))
            car->flags |= CONTACT;
        return;
    }
    if (obstacle != no_obstacle && signed32(effective + 0x300000u) >= signed32(obstacle)) {
        if (signed32(effective - 0x300000u) > signed32(obstacle)) {
            start_fall(car, 4);
            return;
        }
        uint32_t motion = car->obstacle_motion;
        if (signed32(motion) < 0)
            motion = 0u - motion;
        if (signed32(motion) >= 0x8000)
            car->flags &= ~RAMP;
        car->height = obstacle;
        return;
    }
    car->obstacle_motion = 0;
    if (signed32(car->vertical_effect) < 0 ||
        (signed32(effective) > signed32(sampled_height) &&
         signed32(effective - 0x4e0000u) > signed32(sampled_height)))
        start_fall(car, 4);
    else if (past_crest(car, base))
        start_fall(car, 2);
    else
        land_at(car, sampled_height);
}

static uint16_t surface_word(const uint8_t *surface, unsigned offset)
{
    return *(const UnalignedWord *)(surface + offset);
}

static void update_ramp(struct RoadHeightCar *car, uint32_t *flags, uint32_t delta, const uint8_t *surface)
{
    uint32_t desired = (uint32_t)surface_word(surface, 0x12) << 16;
    if (desired) {
        if (car->ramp_height == desired)
            return;
        *flags &= ~RAMP;
        if (*flags & IN_AIR)
            return;
        uint32_t step = (car->speed * delta) >> 4;
        uint32_t minimum = delta << 14;
        car->visual_hold = 0;
        car->ramp_height += signed32(step) < signed32(minimum) ? minimum : step;
        if (signed32(car->ramp_height) > signed32(desired))
            car->ramp_height = desired;
    } else if (car->ramp_height) {
        uint32_t step = (*flags & RECOVER) ? delta << 16 : (car->speed * delta) >> 2;
        car->visual_hold = 0x12;
        car->ramp_height -= step;
        if (signed32(car->ramp_height) < 0)
            car->ramp_height = 0;
    }
}

static void begin_recovery(struct RoadHeightCar *car, uint32_t flags, uint8_t *base)
{
    car->boost = 0;
    car->steering_timer = 0;
    car->contact_timer = 0;
    const struct RoadHeightRow *row = track_at(base, car->distance) + 1;
    const struct RoadHeightRow *end = track_end(base);
    car->recovery_distance = 0x400000;
    while (surface_word(base + 0x4d296 + (row->center_surface >> 1) * 32u, 0x10)) {
        car->recovery_distance += 0x400000u;
        if (++row == end)
            row = track_first(base);
    }
    car->recovery_delay = 0x50;
    car->recovery_aux = 0;
    if (flags & car->flags & PLAYER)
        set_track_event(base, 0x684de);
}

static void add_position(uint32_t *whole, uint32_t *fraction, uint32_t step)
{
    uint32_t before = *fraction;
    *fraction += step << 16;
    *whole += (uint32_t)(signed32(step) >> 16) + (*fraction < before);
}

static void move_recovering_car(struct RoadHeightCar *car, const uint8_t *base, uint32_t delta)
{
    uint32_t cycle = car->recovery_cycle + delta;
    if (signed32(cycle) >= 8) {
        cycle = 0;
        car->recovery_blink = (uint16_t)~car->recovery_blink;
    }
    car->recovery_cycle = (uint16_t)cycle;
    for (uint32_t tick = 0; tick < delta; ++tick) {
        uint32_t step = (uint32_t)(signed32(car->recovery_distance) >> 5);
        if ((step >> 16) > 4)
            step = 4u << 16;
        add_position(&car->distance, &car->distance_fraction, step);
        car->recovery_distance -= step;
    }
    const struct RoadHeightRow *row = track_at(base, car->distance + (car->recovery_distance >> 16));
    int32_t target = signed32((uint32_t)row->recovery_lateral << 20) >> 20;
    if (signed32(car->lateral) >= target - 2 && signed32(car->lateral) <= target + 2 &&
        (int16_t)(car->recovery_distance >> 16) <= 0) {
        car->flags &= ~(RECOVER | RETURN_OFFSET);
        car->recovery_blink = 0;
        return;
    }
    for (uint32_t tick = 0; tick < delta; ++tick) {
        uint32_t whole = (uint32_t)target - car->lateral - (car->lateral_fraction != 0);
        uint32_t fraction = 0u - car->lateral_fraction;
        uint32_t step = (uint32_t)(signed32((whole << 16) | (fraction >> 16)) / 30);
        add_position(&car->lateral, &car->lateral_fraction, step);
    }
}

uint32_t road_height_recover(struct RoadHeightCar *car, uint32_t flags, const uint8_t *surface, uint8_t *base)
{
    uint32_t delta = *(const UnalignedDword *)(base + 0x14200);
    update_ramp(car, &flags, delta, surface);
    if (!(flags & RECOVER))
        return flags;
    if (!(car->previous_flags & RECOVER))
        begin_recovery(car, flags, base);
    if (flags & RETURN_OFFSET) {
        if (!(car->previous_flags & RETURN_OFFSET)) {
            car->height_offset = 0;
            car->height_correction = 0u - car->vertical_effect;
        }
        car->height_correction -= delta << 17;
        if (signed32(car->height_correction) <= 0)
            car->height_correction = 0;
        flags = (flags & ~UINT32_C(0x0e080000)) | CONTACT;
        car->flags = (car->flags & ~UINT32_C(0x0e080000)) | CONTACT;
        car->arc_remaining = 0;
    }
    car->pending_speed = UINT32_MAX;
    car->pending_contact = UINT32_MAX;
    car->turn_ticks = 0;
    car->special_timer = 0;
    car->turn_force = 0;
    car->lateral_adjustment = 0;
    car->lateral_target = 0;
    car->lateral_timer = 0;
    car->steering = 0;
    car->speed = 0;
    car->drag = 0;
    flags &= UINT32_C(0x07ffffff);
    car->recovery_delay -= (uint16_t)delta;
    if (!(flags & IN_AIR)) {
        if ((int16_t)car->recovery_delay > 0x82)
            car->visual_hold = 0;
        if ((int16_t)car->recovery_delay < 0)
            move_recovering_car(car, base, delta);
    }
    return flags;
}

void road_height_prepare(struct RoadHeightCar *car, uint32_t flags)
{
    if (!(flags & UINT32_C(0x0f900000))) {
        car->bounces = 3;
        car->flags |= DESCENDING;
    }
}

static uint32_t arc_height(uint32_t speed)
{
    return (uint32_t)(signed32(fixed_multiply(speed, speed)) >> 2);
}

static int above_half_arc(uint32_t remaining, uint32_t initial)
{
    /* The caller compares the signed 16.16 quotient with 0x8000. */
    if (initial == (remaining << 16))
        return 0;
    int64_t numerator = (int64_t)signed32(remaining) * 65536;
    int64_t divisor = signed32(initial);
    if (numerator < 0) {
        numerator = -numerator;
        divisor = -divisor;
    }
    return divisor > 0 && numerator >= divisor * 0x8001;
}

static void advance_animation(struct RoadHeightCar *car, uint32_t delta)
{
    car->animation += (uint16_t)((delta << 8) >> 2);
    if ((int16_t)car->animation > 0xc00)
        car->animation = 0xc00;
}

static void launch_car(struct RoadHeightCar *car, uint32_t *flags, uint8_t *base)
{
    uint32_t launch = *flags & (LAUNCH | LOW_LAUNCH);
    if (!launch) {
        if (!(*flags & RAMP))
            return;
        road_height_takeoff_effect(car);
    }
    if (car->speed == 0)
        return;
    car->animation = 0;
    car->bounces = 3;
    uint32_t speed = car->speed * 2u;
    if (signed32(speed) > signed32(car->base_speed))
        speed = car->base_speed;
    uint32_t ratio = (uint32_t)(signed32(speed) / (signed32(car->base_speed) >> 16));
    uint32_t factor = car->base_launch;
    if (base[0x5cac0] == 0)
        factor += (uint32_t)(signed32(factor) >> ((*flags & DRIVER) ? 3 : 2));
    if (launch) {
        if (launch & LOW_LAUNCH) {
            if (!(launch & LAUNCH))
                factor = (uint32_t)(signed32(factor) >> 1);
        } else {
            car->speed = (uint32_t)(signed32(car->speed) >> 1);
            car->drag = (uint32_t)(signed32(car->drag) >> 1);
            if (car->flags & PLAYER)
                set_track_event(base, 0x684ec);
        }
        factor = (uint32_t)(signed32(factor) >> 1);
    } else if ((int16_t)*(const UnalignedWord *)(base + 0x5294e) > 0) {
        uint16_t slot = (uint16_t)(signed32((uintptr_t)car - (uintptr_t)(base + 0x4f698)) / 0x148);
        if (slot != *(const UnalignedWord *)(base + 0x5294c))
            ratio = (uint32_t)(signed32(car->base_speed) >> 1);
    }
    clear_height_offsets(car);
    car->arc_initial = car->arc_remaining = fixed_multiply(ratio, factor);
    *flags |= ASCENDING;
    car->flags = (car->flags | ASCENDING) & ~CONTACT;
}

unsigned road_height_air(struct RoadHeightCar *car, uint32_t *flags, const uint8_t *surface, uint8_t *base)
{
    uint32_t delta = *(const UnalignedDword *)(base + 0x14200);
    uint32_t arc_step = (uint32_t)(signed32(delta << 16) / 2);
    if (*flags & ASCENDING) {
        car->lateral_timer = 0;
        car->surface_id = 0;
        if (!(*flags & CONTACT)) {
            car->height_offset = arc_height(car->arc_initial) - arc_height(car->arc_remaining);
            car->arc_remaining -= arc_step;
        }
        if ((*flags & CONTACT) || signed32(car->arc_remaining) < 0) {
            car->arc_remaining = 0;
            car->flags = (car->flags & ~(ASCENDING | CONTACT)) | DESCENDING;
        }
        if (!car->arc_initial || above_half_arc(car->arc_remaining, car->arc_initial))
            car->visual_hold = 0x12;
    } else if ((*flags & (DESCENDING | RETURN_OFFSET)) == DESCENDING) {
        car->surface_id = 0;
        car->lateral_timer = 0;
        if (!(*flags & CONTACT)) {
            car->height_correction = arc_height(car->arc_remaining);
            car->arc_remaining += arc_step;
        } else {
            road_height_landing_effect(car);
            *flags &= ~DESCENDING;
            car->flags &= ~DESCENDING;
            land_at(car, car->height + car->height_offset - car->height_correction);
            if (surface_word(surface, 0x12)) {
                car->bounces = 1;
                set_track_event(base, 0x684f0);
            }
            if (signed32(car->arc_remaining) <= 0x180000)
                --car->bounces;
            if (!car->bounces) {
                car->flags |= CONTACT;
                goto resume_after_air;
            }
            car->bounce_timer = 0;
            uint32_t half = (uint32_t)(signed32(car->arc_remaining) >> 1);
            car->arc_remaining = car->arc_initial = half - (uint32_t)(signed32(half) >> 2);
            car->flags = (car->flags | ASCENDING) & ~CONTACT;
        }
        car->visual_hold = 0;
        return (*flags & RECOVER) ? RESUME_STEERING : RESUME_AFTER_STEERING;
    } else {
        launch_car(car, flags, base);
        advance_animation(car, delta);
        return RESUME_SPEED;
    }

resume_after_air:
    if (*flags & RECOVER)
        return RESUME_STEERING;
    if (*flags & DRIVER)
        return RESUME_AFTER_STEERING;
    advance_animation(car, delta);
    return RESUME_SPEED;
}

uint16_t road_height_surface_ticks(struct RoadHeightCar *car)
{
    uint16_t previous = car->surface_ticks;
    car->surface_ticks = 0;
    if (car->flags & car->previous_flags & SURFACE_FLAG)
        car->surface_ticks = ++previous;
    return previous;
}

void road_height_integrate(struct RoadHeightCar *car, uint32_t delta)
{
    car->height += car->height_rate * delta;
    if (signed32(car->height) < 0)
        car->height = 0;
}
