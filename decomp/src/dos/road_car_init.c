#include <stddef.h>
#include <stdint.h>

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    CARS = 8, CAR_BYTES = 0x148, TEMPLATE_BYTES = CAR_BYTES + 4,
    TEMPLATES = 0x4ec38, CAR_TABLE = 0x4f698, CAR_METADATA = 0x5c3a4,
    GRID_OFFSETS = 0x527b8, TRACK_ROWS = 0x684fa,
    DISTANCE = 0x24, LATERAL = 0x44, CAR_TYPE = 0xb6, CAR_VALUE = 0xc8, CAR_FLAGS = 0xcc,
    VGA_SHARED = 0xafa00, VGA_BIAS = 0x155, STATE_MAGIC = 0x12345678,
    TEMPLATE_MAGIC = 0x006c656d, DRIVER = 0x246ae, SELECTION = 0x2499c,
    COURSE = 0x593da, OPTIONS = 0x5cac0, LAP_LIMIT = 0x5954e,
    COURSES_PER_CUP = 5, CUPS = 4, LAP_OPTIONS_SET = 0x5cb15, LAP_OPTIONS_CLEAR = 0x5cb29,
};

struct RallyStartRow {
    uint32_t car, flags, value, reserved[3];
};

struct RallyStart {
    struct RallyStartRow rows[CARS];
    uint8_t driver[3];
    uint32_t selection, course, transition, options, magic;
} __attribute__((packed));

struct CarMetadata {
    const uint8_t *car;
    uint32_t value, other[2];
};

_Static_assert(sizeof(struct RallyStartRow) == 0x18, "shared car stride");
_Static_assert(offsetof(struct RallyStart, magic) == 0xd3, "shared magic");
_Static_assert(sizeof(struct CarMetadata) == 16, "LE metadata stride");

unsigned road_init_car_templates(uint8_t *base)
{
    *(LeDword *)(base + 0x5266a) = 0;
    *(LeDword *)(base + 0x511da) = 0;
    *(LeDword *)(base + 0x511de) = 0;
    *(LeDword *)(base + 0x511e2) = 0;
    *(LeDword *)(base + 0x52771) = 0;
    *(LeDword *)(base + 0x23d6a) = UINT32_MAX;

    const uint8_t *source = base + TEMPLATES;
    uint8_t *car = base + CAR_TABLE;
    for (unsigned i = 0; i < CARS; ++i, source += TEMPLATE_BYTES, car += CAR_BYTES) {
        for (unsigned j = 0; j < CAR_BYTES; ++j)
            car[j] = source[j];
        if (*(const LeDword *)(source + CAR_BYTES) != TEMPLATE_MAGIC)
            return 0;
    }
    for (car = base + CAR_TABLE; car < base + CAR_TABLE + CARS * CAR_BYTES; car += CAR_BYTES) {
        *(LeDword *)(car + 0x5c) = *(const LeDword *)(car + 0x54);
        *(LeDword *)(car + 0x3c) = *(const LeDword *)(car + 0x34);
        *(LeDword *)(car + 0xd0) = *(const LeDword *)(car + CAR_FLAGS);
    }
    return 1;
}

unsigned road_init_rally_cars(uint8_t *base)
{
    uint32_t address = VGA_SHARED - *(const LeDword *)(base + VGA_BIAS);
    volatile struct RallyStart *state = (void *)(uintptr_t)address;
    if (state->magic != STATE_MAGIC)
        return 0;

    struct CarMetadata *metadata = (void *)(base + CAR_METADATA);
    uint32_t *grid_offsets = (void *)(base + GRID_OFFSETS);
    unsigned seen = 0;
    int lateral = 128;
    for (unsigned slot = 0; slot < CARS; ++slot) {
        unsigned type = state->rows[slot].car;
        if (type >= CARS || (seen & (1u << type)))
            return 0;
        seen |= 1u << type;
        uint8_t *car = base + CAR_TABLE + type * CAR_BYTES;
        unsigned flags = state->rows[slot].flags & 3;
        *(LeDword *)(car + CAR_FLAGS) = (*(const LeDword *)(car + CAR_FLAGS) & ~3u) | flags;
        if (flags & 2) {
            unsigned selected_type = *(const LeWord *)(car + CAR_TYPE);
            *(LeDword *)(base + 0x52775) = selected_type;
            base[0x4660d] = (uint8_t)('0' + selected_type);
        }
        uint32_t value = state->rows[slot].value;
        *(LeDword *)(car + CAR_VALUE) = value;
        *(LeDword *)(car + LATERAL) = (uint32_t)lateral;
        metadata[slot].car = car;
        metadata[slot].value = value;
        grid_offsets[type] = (CARS - 1 - slot) * 64;
        lateral = -lateral;
    }
    state->magic = 0;
    for (unsigned i = 0; i < sizeof(state->driver); ++i)
        base[DRIVER + i] = state->driver[i];
    *(LeDword *)(base + SELECTION) = state->selection;
    base[OPTIONS] = (uint8_t)~state->options;
    return 1;
}

unsigned road_init_lap_limit(uint8_t *base)
{
    uint32_t selector = ~*(const LeDword *)(base + COURSE);
    unsigned cup = (selector >> 8) & 0xff;
    unsigned course = selector & 0xff;
    if (cup >= CUPS || course >= COURSES_PER_CUP)
        return 0;
    unsigned table = base[OPTIONS] ? LAP_OPTIONS_SET : LAP_OPTIONS_CLEAR;
    *(LeWord *)(base + LAP_LIMIT) = base[table + cup * COURSES_PER_CUP + course];
    return 1;
}

void road_init_grid_distances(uint8_t *base)
{
    uint32_t origin = *(const LeDword *)(base + TRACK_ROWS) * 64 - 1000;
    const uint32_t *grid_offsets = (const void *)(base + GRID_OFFSETS);
    for (unsigned type = 0; type < CARS; ++type)
        *(LeDword *)(base + CAR_TABLE + type * CAR_BYTES + DISTANCE) = origin + grid_offsets[type];
}
