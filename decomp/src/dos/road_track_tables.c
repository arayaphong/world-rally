#include <stddef.h>
#include <stdint.h>

struct RoadTrackRow {
    uint16_t object_group;
    uint8_t geometry[12];
};

struct RoadTrackObject {
    uint16_t sprite, lateral, height, local_distance;
};

struct RoadTrackMovingSeed {
    uint16_t sprite, lateral, height;
    uint32_t distance;
    uint8_t motion[22];
} __attribute__((packed));

struct RoadTrackIndexedObject {
    struct RoadTrackObject *object;
    uint32_t velocity;
};

struct RoadTrackTrigger {
    uint32_t distance;
    struct RoadTrackObject *object;
};

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    TRACK_ROWS = 0x684fe, TRACK_END = 0x684f6, TRACK_ROW_COUNT = 0x684fa, TRACK_BYTES = 0x20d0,
    OBJECT_DATA = 0x6a5ce, OBJECT_BYTES = 0x3800, GROUPS = 0x67aa4, GROUP_END = 0x67aa0, GROUP_SLOTS = 256,
    DESCRIPTORS = 0x4bcee, DESCRIPTOR_STRIDE = 0x24, MAX_SCENERY_ID = 0x1000, ROW_DISTANCE = 64,
    MOVING = 0x570b4, MOVING_CURSOR = 0x56c80, MOVING_COUNT = 0x593d6, MAX_MOVING = 256,
    OSCILLATING = 0x529cc, OSCILLATING_COUNT = 0x529ca, TRIGGERS = 0x5bb03,
    TRIGGER_CURSOR = 0x5baff, TRIGGER_COUNT = 0x5bafb, MAX_INDEXED = 16,
    SOLID_MOVING_A = 4, SOLID_MOVING_B = 5, TRIGGER = 6, OSCILLATOR = 8, ELEVATED = 9,
};

_Static_assert(sizeof(struct RoadTrackRow) == 14, "LE track row stride");
_Static_assert(sizeof(struct RoadTrackObject) == 8, "LE scenery record stride");
_Static_assert(sizeof(struct RoadTrackMovingSeed) == 32, "LE moving object stride");
_Static_assert(offsetof(struct RoadTrackMovingSeed, distance) == 6, "LE moving distance");
_Static_assert(sizeof(struct RoadTrackIndexedObject) == 8, "LE oscillator stride");
_Static_assert(sizeof(struct RoadTrackTrigger) == 8, "LE trigger stride");

static unsigned object_type(const uint8_t *base, const struct RoadTrackObject *object)
{
    if (object->sprite >= MAX_SCENERY_ID)
        return 0;
    return *(const LeWord *)(base + DESCRIPTORS + object->sprite * DESCRIPTOR_STRIDE) >> 12;
}

static int is_moving_scenery(const uint8_t *base, const struct RoadTrackObject *object)
{
    unsigned type = object_type(base, object);
    return type == SOLID_MOVING_A || type == SOLID_MOVING_B;
}

int road_track_map_rows(uint8_t *base)
{
    const struct RoadTrackRow *rows = (const void *)(base + TRACK_ROWS);
    unsigned count = 0;
    while (count < TRACK_BYTES / sizeof(*rows) && rows[count].object_group != UINT16_MAX)
        ++count;
    if (count == TRACK_BYTES / sizeof(*rows))
        return 0;

    *(LeDword *)(base + TRACK_END) = (uintptr_t)(rows + count);
    *(LeDword *)(base + TRACK_ROW_COUNT) = count;
    *(LeDword *)(base + 0x68064) = 0;
    *(LeWord *)(base + 0x68060) = 0;
    *(LeWord *)(base + 0x68062) = 0;
    *(LeDword *)(base + 0x684d8) = (uintptr_t)(base + 0x684f0);
    *(LeDword *)(base + 0x684d4) = 0;
    *(LeDword *)(base + 0x64912) = 0;
    *(LeDword *)(base + 0x6490e) = *(const LeDword *)(base + 0x64546) + 0x20;
    *(LeDword *)(base + 0x30fc8) = 0;
    *(LeWord *)(base + 0x30c10) = 0;
    *(LeDword *)(base + 0x30fc0) = 0xc80000;
    *(LeWord *)(base + 0x2433e) = UINT16_MAX;
    return 1;
}

int road_track_object_groups(uint8_t *base)
{
    uint8_t *object = base + OBJECT_DATA;
    const uint8_t *end = object + OBJECT_BYTES;
    LeDword *groups = (void *)(base + GROUPS);
    unsigned count = 0;
    while (object + sizeof(LeWord) <= end) {
        groups[count++] = (uintptr_t)object;
        if (count == GROUP_SLOTS)
            return 0;
        while (object + sizeof(LeWord) <= end && *(const LeWord *)object != UINT16_MAX)
            object += sizeof(struct RoadTrackObject);
        if (object + 2 * sizeof(LeWord) > end)
            return 0;
        object += sizeof(LeWord);
        if (*(const LeWord *)object == UINT16_MAX) {
            groups[count] = UINT32_MAX;
            *(LeDword *)(base + GROUP_END) = (uintptr_t)&groups[count];
            return 1;
        }
    }
    return 0;
}

static void remove_moving_scenery(uint8_t *base)
{
    uint8_t *group = base + OBJECT_DATA;
    while (*(const LeDword *)group != UINT32_MAX) {
        if (*(const LeWord *)group == UINT16_MAX)
            group += sizeof(LeWord);
        struct RoadTrackObject *object = (void *)group;
        unsigned count = 0;
        while (object[count].sprite != UINT16_MAX)
            ++count;
        group += count * sizeof(*object);
        for (; count; --count) {
            if (!is_moving_scenery(base, object)) {
                ++object;
                continue;
            }
            /* Preserve the original forward copy, including the list terminator. */
            LeWord *destination = (void *)object;
            const LeWord *source = (const void *)(object + 1);
            for (unsigned i = 0; i < count * sizeof(*object) / sizeof(LeWord); ++i)
                destination[i] = source[i];
        }
    }
}

int road_track_initial_moving(uint8_t *base)
{
    const struct RoadTrackRow *rows = (const void *)(base + TRACK_ROWS);
    const struct RoadTrackRow *end = (const void *)(uintptr_t)*(const LeDword *)(base + TRACK_END);
    struct RoadTrackObject *const *groups = (const void *)(base + GROUPS);
    struct RoadTrackMovingSeed *moving = (void *)(base + MOVING);
    LeWord *words = (void *)moving;
    unsigned count = 0;
    uint32_t distance = 0;
    *(LeDword *)(base + MOVING_CURSOR) = (uintptr_t)moving;
    for (unsigned i = 0; i < MAX_MOVING * sizeof(*moving) / sizeof(*words); ++i)
        words[i] = UINT16_MAX;
    for (const struct RoadTrackRow *row = rows; row < end; ++row, distance += ROW_DISTANCE) {
        for (const struct RoadTrackObject *object = groups[row->object_group]; object->sprite != UINT16_MAX; ++object) {
            if (!is_moving_scenery(base, object))
                continue;
            moving[count].sprite = object->sprite;
            moving[count].lateral = object->lateral;
            moving[count].height = object->height;
            moving[count].distance = distance + object->local_distance;
            ++*(LeDword *)(base + MOVING_COUNT);
            if (++count == MAX_MOVING)
                return 0;
        }
    }
    remove_moving_scenery(base);
    return 1;
}

void road_track_initial_triggers(uint8_t *base)
{
    const struct RoadTrackRow *rows = (const void *)(base + TRACK_ROWS);
    const struct RoadTrackRow *end = (const void *)(uintptr_t)*(const LeDword *)(base + TRACK_END);
    struct RoadTrackObject *const *groups = (const void *)(base + GROUPS);
    struct RoadTrackTrigger *trigger = (void *)(base + TRIGGERS);
    LeDword *words = (void *)trigger;
    unsigned count = 0;
    uint32_t distance = 0;
    *(LeWord *)(base + 0x5bb8b) = 0;
    *(LeDword *)(base + 0x5baf1) = 0;
    *(LeDword *)(base + 0x5baf5) = 0;
    *(LeWord *)(base + 0x5baf9) = UINT16_MAX;
    *(LeDword *)(base + TRIGGER_CURSOR) = (uintptr_t)trigger;
    for (unsigned i = 0; i < MAX_INDEXED; ++i)
        words[i] = UINT32_MAX;
    for (const struct RoadTrackRow *row = rows; row < end && count < MAX_INDEXED; ++row, distance += ROW_DISTANCE) {
        for (struct RoadTrackObject *object = groups[row->object_group];
             object->sprite != UINT16_MAX && count < MAX_INDEXED; ++object) {
            if (object_type(base, object) != TRIGGER || (int16_t)object->height >= 1000)
                continue;
            object->height += 0x4000;
            trigger[count].distance = distance + object->local_distance;
            trigger[count++].object = object;
        }
    }
    *(LeDword *)(base + TRIGGER_COUNT) = count;
}

void road_track_initial_oscillators(uint8_t *base)
{
    const struct RoadTrackRow *rows = (const void *)(base + TRACK_ROWS);
    const struct RoadTrackRow *end = (const void *)(uintptr_t)*(const LeDword *)(base + TRACK_END);
    struct RoadTrackObject *const *groups = (const void *)(base + GROUPS);
    struct RoadTrackIndexedObject *oscillator = (void *)(base + OSCILLATING);
    unsigned count = 0;
    for (const struct RoadTrackRow *row = rows; row < end && count < MAX_INDEXED; ++row) {
        for (struct RoadTrackObject *object = groups[row->object_group];
             object->sprite != UINT16_MAX && count < MAX_INDEXED; ++object) {
            if (object_type(base, object) == OSCILLATOR)
                oscillator[count++] = (struct RoadTrackIndexedObject){object, 0};
        }
    }
    *(LeWord *)(base + OSCILLATING_COUNT) = count;
}

void road_track_raise_scenery(uint8_t *base)
{
    struct RoadTrackObject *const *groups = (const void *)(base + GROUPS);
    struct RoadTrackObject *const *end = (const void *)(uintptr_t)*(const LeDword *)(base + GROUP_END);
    for (; groups < end; ++groups)
        for (struct RoadTrackObject *object = *groups; object->sprite != UINT16_MAX; ++object)
            if (object_type(base, object) == ELEVATED)
                object->height += 200;
}
