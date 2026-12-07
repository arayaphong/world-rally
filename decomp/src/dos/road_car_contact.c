#include <stddef.h>
#include <stdint.h>

struct RoadContactCar {
    uint8_t before_distance[0x24];
    uint32_t distance;
    uint8_t before_speed[4];
    uint32_t speed;
    uint8_t before_drag[0x10];
    uint32_t drag, lateral;
    uint8_t before_height[0x18];
    uint32_t height;
    uint8_t before_force[0x10];
    uint32_t turn_force, height_offset, height_correction;
    uint8_t before_lateral_adjustment[0xc];
    uint32_t lateral_adjustment, lateral_target, lateral_timer;
    uint16_t turn_ticks;
    uint8_t before_flags[0x32];
    uint32_t flags, previous_flags;
    uint8_t before_pending_contact[0x2c];
    uint32_t pending_contact, pending_speed, special_timer;
    uint8_t before_contact_timer[0x10];
    int16_t contact_timer;
    uint8_t after_contact_timer[0x2a];
};

struct RoadContactPair {
    uint32_t distance, other_distance, lateral, other_lateral;
} __attribute__((packed));

struct RoadContactImpact {
    uint32_t frame, lateral, height;
};

typedef uint32_t RoadContactAddress __attribute__((aligned(1)));

_Static_assert(sizeof(struct RoadContactCar) == 0x148, "LE car stride");
_Static_assert(offsetof(struct RoadContactCar, distance) == 0x24, "LE longitudinal position");
_Static_assert(offsetof(struct RoadContactCar, lateral) == 0x44, "LE lateral position");
_Static_assert(offsetof(struct RoadContactCar, height) == 0x60, "LE car height");
_Static_assert(offsetof(struct RoadContactCar, turn_force) == 0x74, "LE turn force");
_Static_assert(offsetof(struct RoadContactCar, lateral_timer) == 0x94, "LE lateral timer");
_Static_assert(offsetof(struct RoadContactCar, flags) == 0xcc, "LE car flags");
_Static_assert(offsetof(struct RoadContactCar, pending_contact) == 0x100, "LE pending contact");
_Static_assert(offsetof(struct RoadContactCar, contact_timer) == 0x11c, "LE contact timer");

extern void road_car_contact_effect(struct RoadContactCar *car);

enum {
    PLAYER = 0x2, CAR_CONTACT = 0x4000, CONTACT_RIGHT = 0x200000, CONTACT_LEFT = 0x400000,
    RECOVER = 0x800000, CARS = 8, SEAM_ZONE = 0xa00, LONGITUDINAL_LIMIT = 20, LATERAL_LIMIT = 41,
    HEIGHT_LIMIT = 46,
};

static uint32_t track_length(const uint8_t *base)
{
    uint32_t end = *(const RoadContactAddress *)(base + 0x684f6);
    uint32_t first = (uintptr_t)base + 0x684fe;
    return (uint32_t)((int32_t)(end - first) / 14) * 64u;
}

static uint32_t contact_height(const struct RoadContactCar *car)
{
    uint32_t height = car->height_correction - car->height - car->height_offset;
    return (uint32_t)((int32_t)height >> 16);
}

static void record_player_impact(uint8_t *base, const struct RoadContactPair *pair,
                                 uint32_t height, uint32_t other_height)
{
    struct RoadContactImpact *impact = (void *)(base + 0x64814);
    const uint32_t *camera = (const void *)(base + 0x30ff4);
    impact->height = (uint32_t)((int32_t)(height + other_height - HEIGHT_LIMIT) >> 1) + camera[1];
    impact->lateral = (uint32_t)((int32_t)(pair->lateral + pair->other_lateral) >> 1) + camera[0];
    if (impact->frame == UINT32_MAX)
        impact->frame = 0;
}

static void queue_contact_speed(struct RoadContactCar *car, const struct RoadContactCar *other,
                                int at_or_ahead)
{
    if (other->contact_timer > 0)
        car->pending_contact = 0x80000;
    if (car->contact_timer > 0)
        return;

    uint32_t speed = car->speed - car->drag;
    uint32_t other_speed = other->speed - other->drag;
    if (at_or_ahead) {
        car->pending_speed = other->contact_timer > 0 ? speed >> 1 : speed + (other_speed >> 2);
    } else if (other->contact_timer > 0) {
        car->pending_speed = 0;
    } else {
        uint32_t slower = (int32_t)other_speed < (int32_t)speed ? other_speed : speed;
        car->pending_speed = slower - (uint32_t)((int32_t)slower >> 2);
    }
}

static void detect_pair(struct RoadContactCar *car, const struct RoadContactCar *other,
                        uint8_t *base, uint32_t length)
{
    struct RoadContactPair *pair = (void *)(base + 0x4d266);
    uint32_t distance = car->distance;
    uint32_t other_distance = other->distance;
    int32_t seam_start = (int32_t)(length - SEAM_ZONE);
    if ((int32_t)distance > seam_start) {
        if ((int32_t)other_distance < SEAM_ZONE)
            other_distance += length;
    } else if ((int32_t)other_distance > seam_start && (int32_t)distance < SEAM_ZONE) {
        distance += length;
    }
    pair->distance = distance;
    pair->other_distance = other_distance;
    if ((int32_t)other_distance >= (int32_t)(distance + LONGITUDINAL_LIMIT) ||
        (int32_t)(other_distance + LONGITUDINAL_LIMIT) <= (int32_t)distance)
        return;

    uint32_t lateral = car->lateral;
    uint32_t other_lateral = other->lateral;
    if (car->flags & PLAYER) {
        const int16_t *correction = (const void *)(base + 0x31228);
        other_lateral += (uint32_t)correction[(int32_t)(other_distance - distance)];
    }
    pair->lateral = lateral;
    pair->other_lateral = other_lateral;
    if ((int32_t)(other_lateral + LATERAL_LIMIT) < (int32_t)(lateral - LATERAL_LIMIT) ||
        (int32_t)(lateral + LATERAL_LIMIT) < (int32_t)(other_lateral - LATERAL_LIMIT))
        return;

    uint32_t height = contact_height(car);
    uint32_t other_height = contact_height(other);
    if ((int32_t)(other_height - HEIGHT_LIMIT) > (int32_t)height ||
        (int32_t)(height - HEIGHT_LIMIT) > (int32_t)other_height)
        return;

    car->flags |= CAR_CONTACT;
    if ((car->flags & PLAYER) && car->speed)
        record_player_impact(base, pair, height, other_height);
    road_car_contact_effect(car);
    car->flags |= (int32_t)lateral > (int32_t)other_lateral ? CONTACT_LEFT : CONTACT_RIGHT;
    queue_contact_speed(car, other, (int32_t)distance >= (int32_t)other_distance);
}

static void clear_pending_motion(struct RoadContactCar *car)
{
    car->lateral_adjustment = 0;
    car->lateral_target = 0;
    car->lateral_timer = 0;
    car->drag = 0;
    car->special_timer = 0;
    car->turn_ticks = 0;
    car->turn_force = 0;
}

void road_car_contact_detect(struct RoadContactCar cars[CARS], uint8_t *base)
{
    uint32_t length = track_length(base);
    for (unsigned i = 0; i < CARS; ++i) {
        struct RoadContactCar *car = &cars[i];
        if (car->previous_flags & RECOVER)
            continue;
        for (unsigned j = 0; j < CARS; ++j) {
            const struct RoadContactCar *other = &cars[j];
            if (i == j || (other->previous_flags & RECOVER))
                continue;
            detect_pair(car, other, base, length);
            if (!car->pending_contact)
                clear_pending_motion(car);
        }
    }
}
