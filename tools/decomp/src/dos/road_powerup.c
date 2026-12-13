#include <stddef.h>
#include <stdint.h>

struct RoadPowerupCar {
    uint8_t before_distance[0x24];
    uint32_t distance;
    uint8_t before_speed[4];
    uint32_t speed;
    uint8_t before_lateral[0x44 - 0x30];
    uint32_t lateral;
    uint8_t before_height[0x60 - 0x48];
    uint32_t height;
    uint8_t before_ground[0x70 - 0x64];
    uint32_t ground;
    uint8_t before_height_offset[4];
    uint32_t height_offset, height_correction;
    uint8_t before_flags[0xcc - 0x80];
    uint32_t flags;
    uint8_t before_cooldown[0x10c - 0xd0];
    int32_t cooldown;
    uint8_t before_selector[4];
    int32_t selector;
    uint16_t boost;
    uint8_t before_protection[2];
    uint16_t protection;
    uint8_t before_sound[0x124 - 0x11e];
    uint16_t sound, pitch, pan, level;
    uint8_t tail[0x148 - 0x12c];
};

struct RoadPowerupObject {
    uint16_t id, lateral, height;
    uint32_t distance;
    uint8_t type, parameter;
    uint32_t motion;
    uint16_t half_height, target_lateral;
    uint32_t target_car, gap;
    uint16_t launch_height, tail;
} __attribute__((packed));

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    CAR_TABLE = 0x4f698, CARS = 8, OBJECT_TABLE = 0x570b4, OBJECT_COUNT = 256,
    TRACK = 0x684fe, TRACK_END = 0x684f6, COMMAND_REQUEST = 0x10000,
    NO_POWERUP = -1, PLAYER = 2, BURST_COUNT = 7,
};

_Static_assert(sizeof(struct RoadPowerupCar) == 0x148, "LE car stride");
_Static_assert(offsetof(struct RoadPowerupCar, flags) == 0xcc, "LE flags");
_Static_assert(offsetof(struct RoadPowerupCar, cooldown) == 0x10c, "LE cooldown");
_Static_assert(offsetof(struct RoadPowerupCar, selector) == 0x114, "LE selector");
_Static_assert(offsetof(struct RoadPowerupCar, protection) == 0x11c, "LE protection");
_Static_assert(offsetof(struct RoadPowerupCar, sound) == 0x124, "LE command cue");
_Static_assert(sizeof(struct RoadPowerupObject) == 0x20, "LE moving object stride");
_Static_assert(offsetof(struct RoadPowerupObject, distance) == 6, "LE moving object distance");
_Static_assert(offsetof(struct RoadPowerupObject, target_car) == 0x14, "LE moving object target");

extern int road_powerup_reserve(struct RoadPowerupObject *objects);
extern void road_powerup_place(struct RoadPowerupObject *object);

static uint32_t track_length(const uint8_t *base)
{
    int32_t bytes = *(const LeDword *)(base + TRACK_END) - (uintptr_t)(base + TRACK);
    return (uint32_t)(bytes / 14) * 64u;
}

static unsigned object_capacity(const struct RoadPowerupObject *objects)
{
    /* Both list terminators must survive the LE helper's right shift. */
    unsigned terminators = 0;
    for (unsigned i = 0; i < OBJECT_COUNT; ++i) {
        if (objects[i].id == UINT16_MAX && objects[i].distance == UINT32_MAX && ++terminators == 2)
            return OBJECT_COUNT - 1 - i;
    }
    return 0;
}

static uint16_t half_object_height(const uint8_t *base, uint32_t id)
{
    uint16_t descriptor = *(const LeWord *)(base + 0x35916 + id * 0x520u);
    return *(const LeWord *)(base + 0x3edb6 + descriptor + 2) >> 1;
}

static uint16_t object_height(const struct RoadPowerupCar *car, uint16_t half, unsigned clearance)
{
    uint32_t height = car->height_correction + car->ground - car->height - car->height_offset;
    return ((int32_t)height >> 16) - (int32_t)half - (int32_t)clearance;
}

static void place_behind_car(const uint8_t *base, const struct RoadPowerupCar *car, struct RoadPowerupObject *object,
                             int16_t spread, int stationary)
{
    uint32_t id = *(const LeDword *)(base + 0x5a2f4) + (stationary ? 9u : 0u);
    uint16_t half = half_object_height(base, id);
    uint32_t distance = car->distance - 1;
    if ((int32_t)distance < -1)
        distance = track_length(base) + 63;
    object->id = id;
    object->lateral = car->lateral + 400u + (uint32_t)(spread >> 4);
    object->height = object_height(car, half, stationary ? 18 : 40);
    object->distance = distance;
    if (stationary) {
        object->type = 5;
        object->parameter = 0;
        object->motion = object->height;
    } else {
        object->type = 3;
        object->motion = car->speed + 0x40000u;
        object->half_height = half;
        object->target_lateral = object->lateral + spread;
        object->launch_height = object->height;
    }
    road_powerup_place(object);
}

static void launch_front(uint8_t *base, const struct RoadPowerupCar *car, struct RoadPowerupObject *object,
                         unsigned capacity)
{
    uint32_t length = track_length(base);
    uint32_t origin = car->distance + 1;
    if ((int32_t)origin >= (int32_t)length)
        origin -= length;
    uint32_t seam = (int32_t)(origin + 0xa00) >= (int32_t)length ? length : 0;
    uint32_t nearest = 0x320;
    const struct RoadPowerupCar *cars = (const void *)(base + CAR_TABLE);
    const struct RoadPowerupCar *target = car;
    uintptr_t target_pointer = UINT32_MAX;
    for (unsigned i = 0; i < CARS; ++i) {
        uint32_t distance = cars[i].distance;
        if ((int32_t)distance < 0xa00)
            distance += seam;
        if ((int32_t)distance < (int32_t)origin || (int32_t)distance > (int32_t)(origin + 0x320u))
            continue;
        uint32_t gap = distance - origin;
        if (gap >= 0x30 && gap <= nearest) {
            nearest = gap;
            target = &cars[i];
            target_pointer = (uintptr_t)target;
        }
    }
    *(LeDword *)(base + 0x52ccc) = nearest;
    *(LeDword *)(base + 0x52cd0) = target_pointer;
    if (!capacity || !road_powerup_reserve(object))
        return;

    uint32_t id = *(const LeDword *)(base + 0x5a2f4) + 4;
    uint16_t half = half_object_height(base, id);
    object->id = id;
    object->lateral = car->lateral + 400;
    object->height = object_height(target, half, 15);
    object->distance = car->distance;
    object->type = 4;
    object->motion = nearest & ~1u;
    object->half_height = half;
    object->target_lateral = target->lateral + 400;
    object->target_car = target_pointer;
    object->gap = nearest & ~1u;
    object->launch_height = object->height;
    road_powerup_place(object);
}

static void schedule_effect(uint8_t *base, struct RoadPowerupCar *car)
{
    car->selector = 4;
    LeWord *slot = (void *)(base + 0x5294c);
    if ((car->flags & 0x6000000) || *slot != UINT16_MAX)
        return;
    *slot = ((int32_t)((uintptr_t)car - (uintptr_t)(base + CAR_TABLE))) / 0x148;
    *(LeWord *)(base + 0x5294e) = 0x78;
    car->selector = NO_POWERUP;
}

static void launch_burst(uint8_t *base, const struct RoadPowerupCar *car, struct RoadPowerupObject *object,
                         unsigned capacity)
{
    LeWord *count = (void *)(base + 0x52f0d);
    if ((int16_t)*count >= 4)
        return;
    ++*count;
    const LeWord *spread = (const void *)(base + 0x52f13);
    LeDword *cursor = (void *)(base + 0x52f0f);
    *cursor = (uintptr_t)spread;
    for (unsigned i = 0; i < BURST_COUNT && i < capacity; ++i) {
        if (!road_powerup_reserve(object))
            break;
        *cursor = (uintptr_t)&spread[i + 1];
        place_behind_car(base, car, object, (int16_t)spread[i], 0);
    }
}

void road_powerup_dispatch(struct RoadPowerupCar *car, uint32_t live_flags, uint8_t *base)
{
    if (car->cooldown > 0)
        car->flags &= ~COMMAND_REQUEST;
    if (!(car->flags & COMMAND_REQUEST))
        return;

    int32_t selector = car->selector;
    if (selector != NO_POWERUP && (live_flags & PLAYER)) {
        car->sound = 0x33;
        car->pitch = 0x116;
        car->pan = 0;
        car->level = 0x37;
    }
    car->selector = NO_POWERUP;
    struct RoadPowerupObject *objects = (void *)(base + OBJECT_TABLE);
    switch (selector) {
    case 0:
    case 3:
        if (object_capacity(objects) && road_powerup_reserve(objects))
            place_behind_car(base, car, objects, 0, selector == 3);
        break;
    case 1:
        launch_front(base, car, objects, object_capacity(objects));
        break;
    case 2:
        car->boost += 0x1c2;
        break;
    case 4:
        schedule_effect(base, car);
        break;
    case 5:
        car->protection += 0x2bc;
        break;
    case 6:
        launch_burst(base, car, objects, object_capacity(objects));
        break;
    }
}
