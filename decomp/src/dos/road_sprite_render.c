#include <stdint.h>

typedef uint16_t SpriteWord __attribute__((aligned(1)));
typedef uint32_t SpriteDword __attribute__((aligned(1)));

struct __attribute__((packed)) DrawEntry {
    uint16_t id;
    int16_t x, y, depth;
};

struct SpriteRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

_Static_assert(sizeof(struct DrawEntry) == 8, "LE draw-list stride");

enum {
    TIMER_STEP = 0x14200, CAMERA_SUBROW = 0x30fce, CAMERA_X = 0x30ff4, CAMERA_Y = 0x30ff8,
    TRACK_POSITION = 0x684f2, TRACK_END = 0x684f6, TRACK_START = 0x684fe,
    TRACK_GROUPS = 0x67aa4, VIEW_DISTANCE = 0x481d4,
    DRAW_CURSOR = 0x64c98, DRAW_LIST = 0x64ca4, STATIONARY_LIMIT = 0x67724,
    CAR_CURSOR = 0x432d4, CAR_LIST = 0x432e0, CAR_PHASE = 0x43922, CAR_TICKS = 0x43924,
    MOVING_CURSOR = 0x56c80, MOVING_DRAW = 0x56c84, MOVING_DRAW_END = 0x57084,
    MOVING_LIST = 0x570b4, MOVING_LIST_END = 0x590b4, MOVING_STRIDE = 32,
    DRAW_PASS = 0x64c5f, EDGE_CURSOR = 0x54318, EDGE_READERS = 0x5431c,
    UNCLIPPED_EDGE = 0x54334,
    OBJECT_DRAW = 0x344dc, WALL_DRAW = 0x28bf9, CAR_DRAW = 0x435e0, HERO_DRAW = 0x46e20,
};

extern void road_sprite_call_leaf(struct SpriteRegisters *regs, uintptr_t address);

static uint16_t read16(const uint8_t *base, unsigned offset)
{
    return *(const SpriteWord *)(base + offset);
}

static uint32_t read32(const uint8_t *base, unsigned offset)
{
    return *(const SpriteDword *)(base + offset);
}

static void write16(uint8_t *base, unsigned offset, uint16_t value)
{
    *(SpriteWord *)(base + offset) = value;
}

static void write32(uint8_t *base, unsigned offset, uint32_t value)
{
    *(SpriteDword *)(base + offset) = value;
}

static void *pointer(const uint8_t *base, unsigned offset)
{
    return (void *)(uintptr_t)read32(base, offset);
}

void road_prepare_stationary_sprites(uint8_t *base, struct SpriteRegisters *regs)
{
    struct DrawEntry *out = (void *)(base + DRAW_LIST);
    const struct DrawEntry *limit = (const void *)(base + STATIONARY_LIMIT);
    write32(base, DRAW_CURSOR, (uintptr_t)out);
    const uint8_t *track = pointer(base, TRACK_POSITION);
    const uint8_t *track_end = pointer(base, TRACK_END);
    int32_t subrow = read32(base, CAMERA_SUBROW);
    int32_t distance = 54 - subrow + 10;
    if (subrow < 10) {
        track = track == base + TRACK_START ? track_end - 14 : track - 14;
        distance -= 64;
    }

    int32_t x = read32(base, CAMERA_X) - 400u;
    int32_t y = read32(base, CAMERA_Y);
    int32_t view = read32(base, VIEW_DISTANCE);
    const uint8_t *object;
    do {
        object = pointer(base, TRACK_GROUPS + 4u * read16(track, 0));
        while (read16(object, 0) != UINT16_MAX && out < limit) {
            int32_t relative = (int16_t)read16(object, 6);
            int32_t depth = distance + relative;
            *out = (struct DrawEntry){read16(object, 0), (int16_t)read16(object, 2) + x,
                                      (int16_t)read16(object, 4) + y, depth};
            regs->edx = 2 * relative;
            if (depth >= 54 && depth < 2624)
                ++out;
            object += 8;
        }
        if (out == limit)
            break;
        track += 14;
        if (track == track_end)
            track = base + TRACK_START;
        distance += 64;
    } while (distance < view);
    write32(base, DRAW_CURSOR, (uintptr_t)out);
    regs->eax = read32(base, CAMERA_SUBROW);
    regs->ebx = (uintptr_t)track;
    regs->ecx = 0;
    regs->ebp = distance;
    regs->esi = (uintptr_t)object;
    regs->edi = (uintptr_t)out;
}

/* Both sources are ordered by depth. The car merge inserts before equal
   depths, the moving-object merge inserts after them and clears its scratch. */
static void merge_entries(uint8_t *base, struct DrawEntry *first, struct DrawEntry *last, int moving)
{
    struct DrawEntry *begin = (void *)(base + DRAW_LIST);
    struct DrawEntry *pending = pointer(base, DRAW_CURSOR);
    struct DrawEntry *write = pending + (last - first);
    write32(base, DRAW_CURSOR, (uintptr_t)write);
    while (last != first) {
        struct DrawEntry *entry = --last;
        int16_t depth = entry->depth;
        while (pending != begin && (pending[-1].depth > depth ||
                                    (!moving && pending[-1].depth == depth))) {
            --pending;
            *--write = *pending;
        }
        *--write = *entry;
        if (moving)
            *entry = (struct DrawEntry){UINT16_MAX, -1, -1, -1};
    }
}

void road_prepare_car_sprites(uint8_t *base, struct SpriteRegisters *regs)
{
    int32_t ticks = read32(base, TIMER_STEP);
    if (ticks > 4)
        ticks = 4;
    uint16_t phase = read16(base, CAR_TICKS) + ticks;
    if ((int16_t)phase >= 4) {
        write16(base, CAR_PHASE, ~read16(base, CAR_PHASE));
        phase -= 4;
    }
    write16(base, CAR_TICKS, phase);
    struct DrawEntry *first = (void *)(base + CAR_LIST);
    struct DrawEntry *last = pointer(base, CAR_CURSOR);
    if (last > first)
        merge_entries(base, first, last, 0);
    regs->eax = ticks;
    regs->edx = (uintptr_t)last - sizeof(*last);
}

static const uint8_t *seek_moving(uint8_t *base, int32_t camera)
{
    const uint8_t *cursor = pointer(base, MOVING_CURSOR);
    if (read16(cursor, 0) != UINT16_MAX && (int32_t)read32(cursor, 6) < camera) {
        do {
            write32(base, MOVING_CURSOR, (uintptr_t)cursor);
            if ((int32_t)read32(cursor, 6) > camera)
                return cursor;
            if (read16(cursor, 0) == UINT16_MAX)
                break;
            cursor += MOVING_STRIDE;
        } while (cursor != base + MOVING_LIST_END);
        if (cursor == base + MOVING_LIST_END)
            return 0;
    }
    do {
        write32(base, MOVING_CURSOR, (uintptr_t)cursor);
        if ((int32_t)read32(cursor - MOVING_STRIDE, 6) < camera)
            return cursor;
        cursor -= MOVING_STRIDE;
    } while (cursor != base + MOVING_LIST - MOVING_STRIDE);
    return 0;
}

void road_prepare_moving_sprites(uint8_t *base, struct SpriteRegisters *regs)
{
    if (read16(base, MOVING_LIST) == UINT16_MAX)
        return;
    int32_t offset = read32(base, TRACK_POSITION) - (uintptr_t)(base + TRACK_START);
    int32_t camera = (offset / 14) * 64 + (int32_t)read32(base, CAMERA_SUBROW) - 10;
    const uint8_t *object = seek_moving(base, camera);
    if (!object)
        return;

    struct DrawEntry *first = (void *)(base + MOVING_DRAW);
    struct DrawEntry *out = first;
    const struct DrawEntry *limit = (const void *)(base + MOVING_DRAW_END);
    int32_t track_bytes = read32(base, TRACK_END) - (uintptr_t)(base + TRACK_START);
    int32_t track_depth = (track_bytes / 14) * 64;
    int32_t view = read32(base, VIEW_DISTANCE) - 64u;
    int32_t x = read32(base, CAMERA_X) - 400u;
    int32_t y = read32(base, CAMERA_Y);
    int32_t lap = 0;
    while (out < limit) {
        if (read16(object, 0) == UINT16_MAX) {
            if (lap)
                break;
            object = base + MOVING_LIST;
            lap = track_depth;
        }
        int32_t depth = (int32_t)read32(object, 6) + lap - camera;
        if (depth < 0 || depth >= view)
            break;
        *out++ = (struct DrawEntry){read16(object, 0), (int16_t)read16(object, 2) + x,
                                    (int16_t)read16(object, 4) + y, depth + 54};
        object += MOVING_STRIDE;
    }
    regs->eax = out - first;
    if (out != first)
        merge_entries(base, first, out, 1);
}

void road_draw_sprite_pass(uint8_t *base, struct SpriteRegisters *regs)
{
    int near_pass = base[DRAW_PASS] == 0x7f;
    uint32_t edge = near_pass ? read32(base, EDGE_CURSOR) - 4 : (uintptr_t)(base + UNCLIPPED_EDGE);
    for (unsigned i = 0; i < 4; ++i)
        write32(base, EDGE_READERS + i * 4, edge);
    regs->eax = edge;
    int32_t camera_y = read32(base, CAMERA_Y);
    struct DrawEntry *first = (void *)(base + DRAW_LIST);
    struct DrawEntry *cursor = pointer(base, DRAW_CURSOR);
    while (cursor > first) {
        --cursor;
        int32_t height = cursor->y - camera_y;
        regs->eax = height;
        regs->esi = (uintptr_t)cursor;
        /* The LE pass byte is also the opcode for JG (near) or JL (far). */
        if (near_pass ? height > 0 : height < 0)
            continue;
        int16_t id = cursor->id;
        unsigned routine = id < 0x20 ? OBJECT_DRAW : id >= 0x1000 ? WALL_DRAW
                           : id < 0xc0 ? CAR_DRAW : HERO_DRAW;
        road_sprite_call_leaf(regs, (uintptr_t)(base + routine));
    }
    regs->esi = (uintptr_t)first - sizeof(*first);
}
