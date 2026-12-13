#include <stddef.h>
#include <stdint.h>

struct Car {
    uint8_t before_distance[0x24];
    uint32_t distance, distance_fraction, speed, rate, raw_rate;
    uint8_t before_lateral[0xc];
    uint32_t lateral, lateral_fraction, steering;
    uint8_t before_height[0x10];
    uint32_t height, height_velocity, object_slope;
    uint8_t before_height_offsets[0xc];
    uint32_t height_offset, height_correction;
    uint8_t before_lap[0x22];
    uint16_t lap, lap_state;
    int16_t contact_ticks;
    uint8_t before_flags[0x24];
    uint32_t flags, previous_flags;
    uint8_t before_object_height[0x18];
    uint32_t object_height;
    uint8_t before_bonus_state[0x1c];
    uint32_t bonus_timer, last_bonus, bonus;
    uint8_t before_reverse[2];
    uint16_t reverse_ticks;
    int16_t protected_ticks;
    uint8_t before_pitch[0x18];
    uint16_t pitch;
    uint8_t before_surface_state[4];
    int32_t surface_state;
    uint8_t tail[8];
};

struct Object {
    uint16_t id, lateral, height, distance;
} __attribute__((packed));

struct MovingObject {
    struct Object position;
    int16_t distance_high;
    uint8_t state, parameter;
    uint32_t lateral_velocity, longitudinal_velocity;
    uint16_t lateral_fraction, distance_fraction;
    int32_t progress;
    uint32_t reserved;
} __attribute__((packed));

struct Box {
    int16_t left, bottom, right, top;
};

struct Descriptor {
    uint16_t flags, depth;
    struct Box boxes[4];
};

struct TrackRow {
    uint16_t objects;
    int16_t height;
    uint8_t surface[10];
} __attribute__((packed));

struct Range {
    uint32_t offset, object_start, car_end;
} __attribute__((packed));

struct FloorObject {
    int32_t lateral, height, distance;
} __attribute__((packed));

struct Scratch {
    uint16_t descriptor_flags;
    int32_t row_height, next_height;
    struct FloorObject ahead;
    int32_t left, right;
    struct FloorObject behind;
    int32_t object_ground, bonus_index;
} __attribute__((packed));

struct Impact {
    uint32_t frame, lateral, height;
};

struct BonusGate {
    uint32_t entry, object;
};

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

_Static_assert(sizeof(struct Car) == 0x148, "car stride");
_Static_assert(offsetof(struct Car, object_slope) == 0x68, "object slope");
_Static_assert(offsetof(struct Car, lap) == 0xa2, "car lap");
_Static_assert(offsetof(struct Car, flags) == 0xcc, "car flags");
_Static_assert(offsetof(struct Car, object_height) == 0xec, "object height");
_Static_assert(offsetof(struct Car, bonus) == 0x114, "bonus selector");
_Static_assert(offsetof(struct Car, pitch) == 0x136, "object sound pitch");
_Static_assert(offsetof(struct Car, surface_state) == 0x13c, "surface state");
_Static_assert(sizeof(struct MovingObject) == 0x20, "moving object stride");
_Static_assert(sizeof(struct Descriptor) == 0x24, "descriptor stride");
_Static_assert(sizeof(struct TrackRow) == 14, "track row stride");
_Static_assert(offsetof(struct Scratch, bonus_index) == 0x2e, "bonus index");

enum {
    PLAYER = 0x2, PRIMARY = 0x1, RECOVER = 0x800000, SOFT_CONTACT = 0x20000,
    LAUNCH = 0x40000, BUMP = 0x80000, LEFT_OF_CENTER = 0x200000, RIGHT_OF_CENTER = 0x400000,
    AIRBORNE = 0x6000000, CARS = 8, SPECIAL_ID = 0x1000,
    TRACK = 0x684fe, TRACK_END = 0x684f6, ROW_OBJECTS = 0x67aa4, DESCRIPTORS = 0x4bcee,
    SOUND_PITCH = 0x23aeb, SOUND_PAN = 0x23aed, LATERAL_ORIGIN = 400,
};

extern void road_object_contact_sound(struct Car *car, const struct Object *object);
extern void road_object_contact_flash(void);

static const struct Descriptor *descriptor(const uint8_t *base, uint16_t id)
{
    const struct Descriptor *table = (const void *)(base + (id < SPECIAL_ID ? DESCRIPTORS : 0x295be));
    return &table[id < SPECIAL_ID ? id : id - SPECIAL_ID];
}

static const struct Object *objects_at(const uint8_t *base, const struct TrackRow *row)
{
    const LeDword *lists = (const void *)(base + ROW_OBJECTS);
    return (const void *)(uintptr_t)lists[row->objects];
}

static int lateral_overlap(const struct Car *car, const struct Object *obj, const struct Box *box)
{
    int origin = (int16_t)obj->lateral - LATERAL_ORIGIN;
    return (int16_t)(origin + box->left) <= (int16_t)(car->lateral + 41) &&
           (int16_t)(origin + box->right) >= (int16_t)(car->lateral - 41);
}

static int height_overlap(const struct Car *car, int elevation, const struct Box *box)
{
    int height = (int32_t)(car->height_correction - car->height - car->height_offset) >> 16;
    return (int16_t)height >= (int16_t)(elevation + box->bottom) &&
           (int16_t)(height - 46) <= (int16_t)(elevation + box->top);
}

static void record_impact(uint8_t *base, const struct Car *car, const struct Object *obj,
                          const struct Box *box, int elevation, unsigned kind)
{
    if (!(car->flags & PLAYER) || kind == 2 || kind == 3 || kind == 6 || kind == 8 || kind == 9)
        return;

    struct Impact *impact = (void *)(base + 0x64814);
    const LeDword *camera = (const void *)(base + 0x30ff4);
    int height = (int32_t)(car->height_correction - car->height - car->height_offset) >> 16;
    int top = elevation + box->top;
    int16_t at_height = top + ((int16_t)(height - 46 - top) >> 1);
    int lateral = (int16_t)(box->left + box->right + obj->lateral - LATERAL_ORIGIN + car->lateral) >> 1;
    if ((int32_t)car->lateral <= lateral - 51 || (int32_t)car->lateral >= lateral + 51)
        lateral = (int32_t)car->lateral;
    impact->height = camera[1] + (uint32_t)at_height;
    impact->lateral = camera[0] + (uint32_t)lateral;
    if (impact->frame == UINT32_MAX)
        impact->frame = 0;
}

static void sound_parameters(uint8_t *base, uint16_t pitch, uint16_t pan)
{
    *(LeWord *)(base + SOUND_PITCH) = pitch;
    *(LeWord *)(base + SOUND_PAN) = pan;
}

static void moving_effect(uint8_t *base, struct Car *car, struct MovingObject *obj, unsigned kind, unsigned param)
{
    if (kind != 3 || car->speed) {
        sound_parameters(base, 0x168, 0);
        road_object_contact_sound(car, &obj->position);
    }

    LeDword *event = (void *)(base + 0x684d8);
    switch (kind) {
    case 4:
        if (car->protected_ticks <= 0 && (int32_t)car->speed >= 0x18000)
            car->flags |= LAUNCH;
        if (car->flags & PLAYER)
            *event = (uintptr_t)base + 0x684ec;
        obj->lateral_fraction = 0;
        obj->distance_fraction = 0;
        obj->lateral_velocity = car->steering * (car->flags & PRIMARY ? 40u : 640u);
        obj->longitudinal_velocity = car->speed * 70u;
        obj->state = 0;
        break;
    case 5:
        if (car->protected_ticks <= 0)
            car->flags |= LAUNCH;
        if (car->flags & PLAYER)
            *event = (uintptr_t)base + 0x684e6;
        obj->lateral_velocity = car->speed;
        obj->state = 1;
        obj->parameter = param;
        break;
    case 7:
        if (param == 0) {
            obj->lateral_velocity = car->speed >> 1;
            obj->state = 1;
            obj->parameter = 0;
            if (car->protected_ticks <= 0)
                car->flags |= RECOVER;
            if (car->flags & PLAYER)
                *event = (uintptr_t)base + 0x684e6;
            break;
        }
        if (param == 1) {
            int32_t threshold = (int32_t)obj->lateral_velocity >> 1;
            if (obj->progress <= threshold && car->protected_ticks <= 0)
                car->flags |= RECOVER;
            /* The LE dispatch compares the computed threshold with 3 here. */
            param = threshold;
        }
        if (param == 3) {
            obj->parameter = 1;
            if (car->protected_ticks > 0) {
                *(LeWord *)(base + SOUND_PITCH) = 0xaa;
                car->pitch = 0xaa;
            } else {
                car->reverse_ticks = 0x13b;
            }
        }
        break;
    }
}

static void moving_contact(uint8_t *base, struct Car *car, struct MovingObject *obj,
                          const struct TrackRow *first, const struct TrackRow *end,
                          struct Range *range, struct Scratch *scratch)
{
    range->offset = 0;
    for (;; ++obj) {
        uint16_t id = obj->position.id;
        if (id == UINT16_MAX) {
            if (range->offset)
                return;
            range->offset = (uint32_t)(((intptr_t)end - (intptr_t)first) / 14) * 64u;
        }
        if (id >= SPECIAL_ID)
            continue;
        const struct Descriptor *desc = descriptor(base, id);
        uint32_t distance = ((uint32_t)(uint16_t)obj->distance_high << 16) + obj->position.distance;
        uint32_t last = distance + range->offset;
        if ((int32_t)last < (int32_t)car->distance)
            continue;
        range->car_end = car->distance + 20;
        range->object_start = last - desc->depth;
        if ((int32_t)range->object_start > (int32_t)range->car_end)
            continue;
        scratch->descriptor_flags = desc->flags;
        unsigned kind = desc->flags >> 12;
        for (const struct Box *box = desc->boxes; box != desc->boxes + 4; ++box) {
            if (box->left == -1 && box->bottom == -1)
                break;
            if (!lateral_overlap(car, &obj->position, box))
                continue;
            int32_t row = (int32_t)distance / 64;
            int32_t fraction = (int32_t)distance % 64;
            int16_t current = first[row].height;
            const struct TrackRow *next = first + row + 1;
            int16_t after = (next == end ? first : next)->height;
            uint32_t floor = ((uint32_t)(int32_t)current << 16) + (int16_t)(after - current) * fraction * 1024;
            int elevation = (int16_t)obj->position.height - ((int32_t)floor >> 16);
            if (!height_overlap(car, elevation, box))
                continue;
            record_impact(base, car, &obj->position, box, elevation, kind);
            moving_effect(base, car, obj, kind, (desc->flags >> 8) & 15);
            if (kind == 4 || kind == 5 || kind == 7)
                return;
        }
    }
}

static int32_t row_floor(int32_t current, int32_t next, unsigned fraction)
{
    /* The track-list interpolation discards the high part of IMUL before IDIV. */
    int32_t product = (uint32_t)(next - current) * fraction << 16;
    return current + ((product / 64) >> 16);
}

static void sample_object_surface(uint8_t *base, struct Car *car, const struct TrackRow *first,
                                  const struct TrackRow *end, struct Scratch *scratch)
{
    car->object_height = INT32_MAX;
    car->object_slope = 0;
    scratch->ahead = (struct FloorObject){0, 0, INT32_MAX};
    scratch->behind = (struct FloorObject){0, 0, INT32_MIN};
    int32_t car_distance = (car->distance & 63) + 64;
    for (int offset = 128; offset >= 0; offset -= 64) {
        const struct TrackRow *row = first + ((int32_t)(car->distance - 64 + offset) >> 6);
        intptr_t track_bytes = (intptr_t)end - (intptr_t)first;
        if (row >= end)
            row = (const void *)((intptr_t)row - track_bytes);
        if (row < first)
            row = (const void *)((intptr_t)row + track_bytes);
        scratch->row_height = row->height;
        /* The original compares the current row with the end before reading the next height. */
        scratch->next_height = (row < end ? row + 1 : first)->height;
        for (const struct Object *obj = objects_at(base, row); obj->id != UINT16_MAX; ++obj) {
            if (obj->id >= SPECIAL_ID)
                continue;
            const struct Descriptor *desc = descriptor(base, obj->id);
            if (desc->flags >> 12 != 3)
                continue;
            int32_t distance = offset + obj->distance;
            int ahead = distance >= car_distance;
            struct FloorObject *candidate = ahead ? &scratch->ahead : &scratch->behind;
            if (ahead ? distance >= candidate->distance : distance < candidate->distance)
                continue;
            candidate->distance = distance;
            candidate->lateral = obj->lateral;
            candidate->height = row_floor(scratch->row_height, scratch->next_height, obj->distance) - obj->height;
            if (ahead) {
                scratch->left = desc->boxes[0].left;
                scratch->right = desc->boxes[0].right;
            }
        }
    }
    if (scratch->ahead.distance == INT32_MAX || scratch->behind.distance == INT32_MIN)
        return;

    int32_t gap = scratch->ahead.distance - scratch->behind.distance;
    int32_t lateral = scratch->ahead.lateral - LATERAL_ORIGIN;
    if (gap >= 32 || lateral + scratch->left > (int32_t)(car->lateral + 41) ||
        lateral + scratch->right < (int32_t)(car->lateral - 41))
        return;

    int32_t difference = (uint32_t)(scratch->ahead.height - scratch->behind.height) << 16;
    car->object_slope = difference / gap;
    car->object_height = ((uint32_t)scratch->behind.height << 16) +
                         car->object_slope * (uint32_t)(car_distance - scratch->behind.distance);
}

static void advance_gate(uint8_t *base, const struct Car *car)
{
    if (!(car->flags & PLAYER) || car->lap != *(LeWord *)(base + 0x5bb8b))
        return;

    LeDword *cursor = (void *)(base + 0x5baff);
    uintptr_t end = (uintptr_t)(base + 0x5bb03) + *(LeDword *)(base + 0x5bafb) * 8u;
    if ((int32_t)*cursor >= (int32_t)end)
        return;

    const struct BonusGate *gate = (const void *)(uintptr_t)*cursor;
    struct Object *previous = (void *)(uintptr_t)gate[0].object;
    struct Object *next = (void *)(uintptr_t)gate[1].object;
    previous->height += 0x4000;
    next->height -= 0x4000;
    *cursor += sizeof(*gate);
}

static int select_bonus(uint8_t *base, struct Car *car, const struct Object *obj, struct Scratch *scratch)
{
    uintptr_t address = (uintptr_t)obj;
    if (!(car->flags & PRIMARY) || car->last_bonus == address || car->bonus != UINT32_MAX)
        return 0;

    car->bonus_timer = 0;
    car->last_bonus = address;
    const struct BonusGate *bonus = (const void *)(base + 0x529cc);
    unsigned count = *(LeWord *)(base + 0x529ca);
    unsigned i = 0;
    while (i < count && bonus[i].entry != address)
        ++i;
    if (i == count)
        road_object_contact_flash();

    do {
        int32_t index = scratch->bonus_index;
        if (index == -1)
            index = base[0x6805c];
        ++index;
        if (index >= 256)
            index = 0;
        scratch->bonus_index = index;
        car->bonus = base[0x4cea6 + index];
    } while (*(LeWord *)(base + 0x6806c) == 1 && car->bonus == 2);
    return 1;
}

static int fixed_effect(uint8_t *base, struct Car *car, const struct Object *obj,
                        const struct Box *box, unsigned kind, struct Scratch *scratch)
{
    sound_parameters(base, 0x168, 0);
    if (kind == 0 || kind == 1) {
        int origin = (int16_t)obj->lateral - LATERAL_ORIGIN;
        int16_t side = car->lateral;
        if (kind == 0) {
            *(LeWord *)(base + SOUND_PAN) = 0xc20;
            car->flags |= SOFT_CONTACT;
        }
        int frontal = kind == 0 && side >= (int16_t)(origin + box->left) &&
                      side <= (int16_t)(origin + box->right) &&
                      (int32_t)(car->speed << 1) > (int32_t)car->raw_rate;
        int suppress = (int16_t)obj->id < SPECIAL_ID && car->surface_state > 0;
        if (!frontal && suppress) {
            car->flags &= ~SOFT_CONTACT;
            return 0;
        }
        if (frontal || car->contact_ticks >= 16) {
            *(LeWord *)(base + SOUND_PAN) = 0;
            car->flags = (car->flags & ~SOFT_CONTACT) | RECOVER;
        } else {
            int center = (int16_t)(origin + box->left + ((int16_t)(box->right - box->left) >> 1));
            car->flags |= (int32_t)car->lateral > center ? RIGHT_OF_CENTER : LEFT_OF_CENTER;
        }
    } else if (kind == 2) {
        if (car->surface_state > 0 || !car->speed)
            return 0;
        if ((int32_t)car->speed >= 0x28000 && !(car->flags & AIRBORNE))
            car->flags |= BUMP;
    } else if (kind == 6) {
        advance_gate(base, car);
    } else if (kind == 8) {
        if (!select_bonus(base, car, obj, scratch))
            return 0;
    } else if (kind == 9 && (int32_t)car->speed >= 0x28000 && !(car->flags & AIRBORNE)) {
        car->flags |= 0x8000;
    }
    return 1;
}

static void fixed_contact(uint8_t *base, struct Car *car, const struct TrackRow *first,
                          const struct TrackRow *end, struct Range *range, struct Scratch *scratch)
{
    for (range->offset = 0; range->offset <= 64; range->offset += 64) {
        const struct TrackRow *row = first + ((car->distance + range->offset) >> 6);
        if (row >= end)
            row = (const void *)((uintptr_t)row - ((uintptr_t)end - (uintptr_t)first));
        scratch->row_height = row->height;
        scratch->next_height = (row + 1 < end ? row + 1 : first)->height;
        for (const struct Object *obj = objects_at(base, row); obj->id != UINT16_MAX; ++obj) {
            const struct Descriptor *desc = descriptor(base, obj->id);
            uint32_t half = desc->depth >> 1;
            uint32_t center = (car->distance & ~63u) + range->offset + obj->distance;
            if ((int32_t)(center + half) < (int32_t)car->distance ||
                (int32_t)(center - half) > (int32_t)(car->distance + 20))
                continue;
            range->object_start = center - half;
            range->car_end = car->distance + 20;
            scratch->descriptor_flags = desc->flags;
            for (const struct Box *box = desc->boxes; box != desc->boxes + 4; ++box) {
                if (box->left == INT16_MIN && box->bottom == INT16_MIN)
                    break;
                if (!lateral_overlap(car, obj, box))
                    continue;
                scratch->object_ground = row_floor(scratch->row_height, scratch->next_height, obj->distance);
                int elevation = (int16_t)obj->height - scratch->object_ground;
                if (!height_overlap(car, elevation, box))
                    continue;
                unsigned kind = desc->flags >> 12;
                record_impact(base, car, obj, box, elevation, kind);
                if (fixed_effect(base, car, obj, box, kind, scratch))
                    road_object_contact_sound(car, obj);
                return;
            }
        }
    }
    range->offset = 64;
}

void road_object_contact_detect(struct Car cars[CARS], uint8_t *base)
{
    const struct TrackRow *first = (const void *)(base + TRACK);
    const struct TrackRow *end = (const void *)(uintptr_t)*(LeDword *)(base + TRACK_END);
    struct Range *range = (void *)(base + 0x4cd98);
    struct Scratch *scratch = (void *)(base + 0x4ce74);
    struct MovingObject *moving = (void *)(base + 0x570b4);
    for (unsigned i = 0; i < CARS; ++i) {
        struct Car *car = &cars[i];
        int recovering = car->previous_flags & RECOVER;
        if (!recovering)
            moving_contact(base, car, moving, first, end, range, scratch);
        sample_object_surface(base, car, first, end, scratch);
        if (!recovering)
            fixed_contact(base, car, first, end, range, scratch);
    }
}
