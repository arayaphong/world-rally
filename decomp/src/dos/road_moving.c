#include <stddef.h>
#include <stdint.h>

struct RoadMovingObject {
    uint16_t id, lateral, height;
    uint32_t distance;
    uint8_t type, parameter;
    union {
        uint32_t lateral_motion;
        struct { uint16_t base_height, wave_phase; };
        struct { uint8_t frames_left, animation_half, frame_ticks, reserved; };
    };
    union {
        uint32_t forward_motion, next_frame;
        struct { uint16_t half_height, target_lateral; };
    };
    union {
        uint32_t link;
        struct { uint16_t lateral_fraction, forward_fraction; };
    };
    union {
        uint32_t gap;
        struct { uint16_t height_limit; uint8_t arc_span, arc_frame; };
    };
    uint16_t origin_height;
    uint8_t hidden_ticks, visible_ticks;
} __attribute__((packed));

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    DELTA = 0x14200,
    PATTERNS = 0x56534, EFFECT_FRAMES = 0x56abb, OBJECT_TABLE = 0x570b4, OBJECT_COUNT = 256,
    EFFECT_ID = 0x5a2f4, TRACK_END = 0x684f6, TRACK = 0x684fe, ROW_SIZE = 14,
};

_Static_assert(sizeof(struct RoadMovingObject) == 32, "LE object stride");
_Static_assert(offsetof(struct RoadMovingObject, distance) == 6, "LE distance");
_Static_assert(offsetof(struct RoadMovingObject, lateral_motion) == 12, "LE motion fields");
_Static_assert(offsetof(struct RoadMovingObject, link) == 20, "LE link or position fractions");
_Static_assert(offsetof(struct RoadMovingObject, origin_height) == 28, "LE origin height");

extern int road_moving_reserve(struct RoadMovingObject *object, unsigned extra);
extern void road_moving_remove(struct RoadMovingObject *object);
extern void road_moving_place(struct RoadMovingObject *object);

static unsigned free_slots(const struct RoadMovingObject *objects)
{
    /* Reserve must retain two terminating records for the shared LE list helpers. */
    unsigned terminators = 0;
    for (unsigned i = 0; i < OBJECT_COUNT; ++i)
        if (objects[i].id == UINT16_MAX && objects[i].distance == UINT32_MAX && ++terminators == 2)
            return OBJECT_COUNT - 1 - i;
    return 0;
}

static void move_with_drag(struct RoadMovingObject *object, int32_t forward_limit)
{
    int32_t lateral_step = (int32_t)object->lateral_motion >> 5;
    int32_t forward_step = (int32_t)object->forward_motion >> 5;
    if (forward_step > forward_limit)
        forward_step = forward_limit;
    object->lateral_motion -= lateral_step;
    object->forward_motion -= forward_step;
    uint32_t lateral = ((uint32_t)object->lateral << 16) | object->lateral_fraction;
    lateral += lateral_step;
    object->lateral = lateral >> 16;
    object->lateral_fraction = lateral;
    uint32_t fraction = object->forward_fraction + (uint16_t)forward_step;
    object->forward_fraction = fraction;
    object->distance += (uint32_t)(forward_step >> 16) + (fraction >> 16);
}

static void update_drifting(struct RoadMovingObject *object, uint32_t ticks)
{
    if ((int32_t)object->forward_motion < 0x8000) {
        object->type = UINT8_MAX;
        object->parameter = UINT8_MAX;
    }
    for (uint32_t tick = 0; tick < ticks; ++tick)
        move_with_drag(object, INT32_MAX);
    road_moving_place(object);
}

static void split_object(struct RoadMovingObject *object, const uint8_t *base,
                         const struct RoadMovingObject *objects)
{
    const uint8_t *pattern = base + PATTERNS + object->parameter * 8;
    unsigned extra = 0;
    while (extra < 7 && pattern[extra + 1] != 0)
        ++extra;
    if (extra && (free_slots(objects) < extra || !road_moving_reserve(object, extra)))
        return;

    /* This is the same scratch record used by the LE list helpers. */
    struct RoadMovingObject *scratch = (void *)(base + 0x56afc);
    *scratch = *object;
    for (unsigned i = 0; i <= extra; ++i) {
        struct RoadMovingObject *fragment = object + i;
        uint16_t id = scratch->id + pattern[i];
        int32_t side = (int8_t)pattern[i + 0x20];
        int32_t vertical = (int8_t)pattern[i + 0x40];
        uint16_t descriptor = *(const LeWord *)(base + 0x35916 + id * 0x520u);
        fragment->id = id;
        fragment->height_limit = *(const LeWord *)(base + 0x3edb6 + descriptor + 2) >> 1;
        fragment->lateral = scratch->lateral + side;
        fragment->height = scratch->height + vertical;
        fragment->distance = scratch->distance;
        fragment->type = 2;
        fragment->parameter = 4;
        fragment->lateral_fraction = 0;
        fragment->forward_fraction = 0;
        fragment->hidden_ticks = 0;
        fragment->visible_ticks = 8 + i;
        int32_t toward_center = side < 0 ? side : -side;
        uint32_t forward = scratch->lateral_motion * 50u + toward_center * 0x20000u + vertical * 0x40000u;
        fragment->forward_motion = (int32_t)forward < 0 ? 0 : forward;
        uint32_t address = (uintptr_t)fragment;
        uint32_t spread = (address >> 4) & 0xf0000;
        if ((8 - i) & 1)
            spread = 0u - spread;
        fragment->lateral_motion = (side + (vertical >> 1)) * 0x40000u + spread;
        fragment->arc_span = ((address >> 3) & 0x3f) + 0x3f;
        fragment->arc_frame = 0;
        fragment->origin_height = fragment->height;
    }
}

static void update_fragment(struct RoadMovingObject *object, uint32_t ticks)
{
    if (!object->parameter) {
        object->type = UINT8_MAX;
        object->parameter = UINT8_MAX;
        road_moving_remove(object);
        return;
    }

    for (uint32_t tick = 0; tick < ticks; ++tick) {
        move_with_drag(object, 0x80000);
        int32_t half_span = object->arc_span >> 1;
        int32_t frame = object->arc_frame++ - half_span;
        uint16_t height = object->origin_height + (frame * frame >> 4) - (half_span * half_span >> 4);
        uint16_t limit = 0u - object->height_limit;
        if ((int16_t)height >= (int16_t)limit) {
            height = limit;
            object->origin_height = limit - 1u;
            --object->parameter;
            object->arc_frame = 0;
            object->arc_span >>= 1;
        }
        object->height = height;
    }

    uint8_t visible = object->visible_ticks - 1u;
    if ((int8_t)(visible - object->hidden_ticks) < 0) {
        object->height = 0x4000;
        visible = 16;
        object->hidden_ticks += ticks;
        if ((int8_t)object->hidden_ticks >= 16)
            object->hidden_ticks -= ticks;
    }
    object->visible_ticks = visible;
    road_moving_place(object);
}

static void update_sliding(struct RoadMovingObject *object, const uint8_t *base, uint32_t ticks)
{
    for (uint32_t tick = 0; tick < ticks; ++tick) {
        int16_t difference = object->target_lateral - object->lateral;
        object->lateral += difference >> 4;
    }
    object->lateral_motion += ticks << 14;
    int16_t rise = (int32_t)object->lateral_motion >> 16;
    if ((int16_t)(object->height + object->half_height) < 0)
        object->height += rise;

    const uint8_t *row = base + TRACK + (object->distance >> 6) * ROW_SIZE;
    int16_t lateral = object->lateral;
    unsigned lane = lateral < 0 ? 4 : lateral > 800 ? 8 : 6;
    if ((int16_t)*(const LeWord *)(row + lane) >= 24) {
        object->height += rise;
        if ((int16_t)object->height >= 50) {
            object->lateral_motion = 0;
            object->type = 1;
            object->parameter = 0;
        }
    } else if ((int16_t)(object->height + object->half_height) > 0) {
        object->height = 0u - object->half_height;
    }
}

static void emit_effect(struct RoadMovingObject *object, const uint8_t *base,
                        const struct RoadMovingObject *objects)
{
    if (free_slots(objects) < 5 || !road_moving_reserve(object, 5))
        return;
    uint16_t lateral = object->lateral;
    uint16_t height = object->height;
    uint32_t distance = object->distance;
    uint32_t origin = ((uint32_t)height << 16) | lateral;
    const uint8_t *frames = base + EFFECT_FRAMES;
    uint16_t id = *(const LeDword *)(base + EFFECT_ID) + 6;
    for (unsigned i = 0; i < 6; ++i, frames += 9, ++object) {
        object->id = id;
        object->type = 6;
        object->link = origin;
        object->next_frame = (uintptr_t)(frames + 3);
        object->parameter = frames[0];
        object->lateral = lateral + (int8_t)frames[1];
        object->height = height + (int8_t)frames[2];
        object->frames_left = 4;
        object->animation_half = 0;
        object->frame_ticks = object->parameter;
        object->distance = distance;
    }
}

static void update_homing(struct RoadMovingObject *object, const uint8_t *base,
                          const struct RoadMovingObject *objects, uint32_t ticks)
{
    if ((int32_t)object->gap <= 0) {
        emit_effect(object, base, objects);
        return;
    }

    uint32_t advance = ticks << 2;
    object->gap -= advance;
    if (object->link == UINT32_MAX) {
        object->distance += advance;
    } else {
        const uint8_t *target = (const void *)(uintptr_t)object->link;
        uint32_t position = *(const LeDword *)(target + 0x24) - object->gap;
        if ((int32_t)position < 0) {
            uint32_t bytes = *(const LeDword *)(base + TRACK_END) - (uintptr_t)(base + TRACK);
            position += (bytes >> 6) / ROW_SIZE;
        }
        object->distance = position;
    }

    uint32_t half_span = (int32_t)object->lateral_motion >> 1;
    uint32_t frame = object->gap - half_span;
    int32_t arc = (int32_t)(half_span * half_span - frame * frame) >> 7;
    object->height = object->origin_height - arc;
    road_moving_place(object);
}

static void update_wave(struct RoadMovingObject *object, uint32_t ticks)
{
    int32_t offset = (object->wave_phase & 0x3ff) - 0x200;
    int32_t rise = offset * offset / 0x8000;
    if ((int16_t)object->wave_phase > 0x3ff)
        rise = 16 - rise;
    object->height = object->base_height + rise;
    uint32_t phase = object->wave_phase + (ticks << 6);
    if ((int32_t)phase >= 0x800)
        phase -= 0x800;
    object->wave_phase = phase;
    if (object->parameter)
        road_moving_remove(object);
}

static void update_effect(struct RoadMovingObject *object, const uint8_t *base, uint32_t ticks)
{
    uint8_t remaining = object->frame_ticks - ticks;
    if ((int8_t)remaining < 0) {
        remaining = object->parameter;
        object->animation_half = (object->animation_half + 1u) & 1;
        if (!object->animation_half) {
            const int8_t *frame = (const void *)(uintptr_t)object->next_frame;
            object->next_frame += 2;
            object->lateral = (uint16_t)object->link + frame[0];
            object->height = (object->link >> 16) + frame[1];
            if (!--object->frames_left) {
                road_moving_remove(object);
                return;
            }
        }
    }
    object->frame_ticks = remaining;
    object->id = *(const LeDword *)(base + EFFECT_ID) + 6 + object->animation_half;
}

void road_moving_update(uint8_t *base)
{
    struct RoadMovingObject *objects = (void *)(base + OBJECT_TABLE);
    uint32_t ticks = *(const LeDword *)(base + DELTA);
    /* The shared helpers retain the original iterator slot after a move or removal. */
    for (unsigned i = 0; i < OBJECT_COUNT && objects[i].id != UINT16_MAX; ++i) {
        struct RoadMovingObject *object = &objects[i];
        switch (object->type) {
        case 0: update_drifting(object, ticks); break;
        case 1: split_object(object, base, objects); break;
        case 2: update_fragment(object, ticks); break;
        case 3: update_sliding(object, base, ticks); break;
        case 4: update_homing(object, base, objects, ticks); break;
        case 5: update_wave(object, ticks); break;
        case 6: update_effect(object, base, ticks); break;
        default: break;
        }
    }
}
