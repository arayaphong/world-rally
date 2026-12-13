#include <stdint.h>

typedef uint16_t PresentWord __attribute__((aligned(1)));
typedef uint32_t PresentDword __attribute__((aligned(1)));

enum {
    WIDTH = 320, SAMPLED_ROWS = 196, VGA_ADDRESS = 0xa0000,
    DATA_BASE = 0x155, BACK_BUFFER = 0x665, TIMER_STEP = 0x14200,
    GRAPHICS = 0x481ce, PRESENT_COUNT = 0x4825f, ANGLE_LIMIT = 0x48263,
    SOURCE_WIDTH = 0x491c8, SOURCE_HEIGHT = 0x491cc,
    ANGLE = 0x491d8, ZOOM = 0x491dc, SIN_TABLE = 0x491f8,
    SIGNAL_NOTICE = 0x496f8, RACE_NOTICE = 0x49708, BLANK_DWORDS = 0x4987d,
    TEXT_CURSOR = 0x4a189, CAR_TABLE = 0x4f698, CAR_SIZE = 0x148, CARS = 8,
    SIGNAL_TICKS = 0x5266a, RACE_MODE = 0x59550, RACE_CLASS = 0x59552,
    TEXT_VISIBLE = 0x5bc13, SCENE_FRAME = 0x6473c,
    SHIFT_TICKS = 0x684d4, SHIFT_CURSOR = 0x684d8, SHIFT_END = 0x684f0,
};

extern void road_present_rank(void);
extern void road_present_lap(void);
extern void road_present_speed(void);

static uint16_t read16(const uint8_t *base, unsigned offset)
{
    return *(const PresentWord *)(base + offset);
}

static uint32_t read32(const uint8_t *base, unsigned offset)
{
    return *(const PresentDword *)(base + offset);
}

static void write32(uint8_t *base, unsigned offset, uint32_t value)
{
    *(PresentDword *)(base + offset) = value;
}

static void queue_text(uint8_t *base, unsigned text)
{
    uintptr_t cursor = read32(base, TEXT_CURSOR);
    write32((uint8_t *)cursor, 0, (uintptr_t)(base + text));
    write32(base, TEXT_CURSOR, cursor + 4);
}

static void queue_frame_notices(uint8_t *base, uint32_t step)
{
    int32_t ticks = read32(base, SIGNAL_TICKS);
    int visible = (int16_t)read16(base, TEXT_VISIBLE) >= 0;
    if (ticks > 0) {
        if (visible)
            queue_text(base, SIGNAL_NOTICE);
        write32(base, SIGNAL_TICKS, ticks - step);
    }
    if (!visible || read16(base, RACE_MODE) != 1 || read16(base, RACE_CLASS) == 2)
        return;

    for (unsigned i = 0; i < CARS; ++i) {
        const uint8_t *car = base + CAR_TABLE + CAR_SIZE * i;
        int32_t rank = read32(car, 0xe4);
        if ((read32(car, 0xcc) & 2) && (rank > 1 || rank == -1))
            return;
    }
    queue_text(base, RACE_NOTICE);
}

static unsigned frame_shift(uint8_t *base, uint32_t step)
{
    uintptr_t cursor = read32(base, SHIFT_CURSOR);
    unsigned blank = read16((const uint8_t *)(cursor - 2), 0);
    uint32_t ticks = read32(base, SHIFT_TICKS) + step;
    if ((int32_t)ticks >= 4) {
        uintptr_t end = (uintptr_t)(base + SHIFT_END);
        cursor += 2;
        write32(base, SHIFT_CURSOR, cursor > end ? end : cursor);
        ticks -= 4;
    }
    write32(base, SHIFT_TICKS, ticks);
    write32(base, BLANK_DWORDS, blank);
    return blank;
}

/* Forward copies deliberately repeat a row when the regions overlap. */
static void copy_dwords(volatile PresentDword *out, const volatile PresentDword *in, unsigned count)
{
    for (unsigned i = 0; i < count; ++i)
        out[i] = in[i];
}

static void clear_dwords(volatile void *out, unsigned count)
{
    __builtin_memset((void *)out, 0, count * 4);
}

static void copy_column(uint8_t *column, unsigned rows, int neighbor)
{
    while (rows--) {
        *column = column[neighbor];
        column += WIDTH;
    }
}

/* The tilted view can sample across row boundaries. Repair the strips at
   the corresponding corners in the same order as the LE renderer. */
static void repair_edges(uint8_t *buffer, int mode, int angle)
{
    if (mode == 2 && angle >= 0) {
        copy_column(buffer + 0xc1bf, 30, 1);
        copy_column(buffer + 0xca7e, 20, 1);
        copy_column(buffer + 0x1900, 34, -1);
        copy_column(buffer + 0x1901, 20, -1);
        copy_column(buffer + 0x1902, 6, -1);
    } else if (mode == 2) {
        copy_column(buffer + 0xc300, 28, -1);
        copy_column(buffer + 0xd341, 16, -1);
        copy_column(buffer + 0x18ff, 36, 1);
        copy_column(buffer + 0x18fe, 22, 1);
        copy_column(buffer + 0x18fd, 8, 1);
    } else if (mode == 3 && angle >= 3) {
        copy_column(buffer + 0xa8bf, 43, 1);
        copy_column(buffer + 0xb3fe, 34, 1);
        copy_column(buffer + 0xbdfd, 26, 1);
        copy_column(buffer + 0xca7c, 16, 1);
        copy_column(buffer + 0xd6fb, 6, 1);
        copy_column(buffer + 0x1f40, 52, -1);
        copy_column(buffer + 0x1f41, 44, -1);
        copy_column(buffer + 0x1f42, 34, -1);
        copy_column(buffer + 0x1f43, 26, -1);
        copy_column(buffer + 0x1f44, 15, -1);
        copy_column(buffer + 0x1f45, 7, -1);
    } else if (mode == 3 && angle < -3) {
        copy_column(buffer + 0xa8c0, 44, -1);
        copy_column(buffer + 0xb401, 35, -1);
        copy_column(buffer + 0xbe02, 27, -1);
        copy_column(buffer + 0xca83, 17, -1);
        copy_column(buffer + 0xd704, 7, -1);
        copy_column(buffer + 0x1f3f, 52, 1);
        copy_column(buffer + 0x1f3e, 44, 1);
        copy_column(buffer + 0x1f3d, 34, 1);
        copy_column(buffer + 0x1f3c, 26, 1);
        copy_column(buffer + 0x1f3b, 15, 1);
        copy_column(buffer + 0x1f3a, 7, 1);
    }
}

static void extend_rows(uint8_t *buffer, int mode)
{
    if (mode < 2)
        return;
    unsigned above = mode >= 3 ? 9 : 5;
    unsigned below = mode >= 3 ? 14 : 7;
    const PresentDword *first = (const void *)(buffer + WIDTH);
    const PresentDword *last = (const void *)(buffer + 198 * WIDTH);
    PresentDword *top = (PresentDword *)((uintptr_t)first - above * WIDTH);
    copy_dwords(top, first, WIDTH / 4);
    copy_dwords(top + WIDTH / 4, top, (above - 1) * WIDTH / 4);
    copy_dwords((PresentDword *)last + WIDTH / 4, last, below * WIDTH / 4);
}

struct Sampler {
    const uint8_t *source;
    volatile uint8_t *target;
    int32_t x, y, down_x, down_y, stride;
    int32_t column[WIDTH];
};

static void sample_rows(struct Sampler *s, int rows)
{
    while (rows--) {
        int32_t start = (s->x >> 8) + (s->y >> 8) * s->stride;
        const uint8_t *line = (const uint8_t *)((uintptr_t)s->source + start);
        volatile PresentWord *out = (volatile void *)s->target;
        const int32_t *column = s->column;
        for (unsigned i = 0; i < WIDTH / 2; ++i, column += 2) {
            uint16_t low = line[column[0]];
            uint16_t high = line[column[1]];
            out[i] = low | (high << 8);
        }
        s->target += WIDTH;
        s->x += s->down_x;
        s->y += s->down_y;
    }
}

static void draw_vga_hud(uint8_t *base, volatile uint8_t *vga, void (*draw)(void))
{
    uint32_t saved = read32(base, BACK_BUFFER);
    write32(base, BACK_BUFFER, (uintptr_t)vga);
    draw();
    write32(base, BACK_BUFFER, saved);
}

static void sample_frame(uint8_t *base, uint8_t *buffer, volatile uint8_t *vga,
                         unsigned blank, int mode, int hud)
{
    write32(base, PRESENT_COUNT, read32(base, PRESENT_COUNT) + 1);
    int angle = (int32_t)read32(base, ANGLE) >> 15;
    int limit = read32(base, ANGLE_LIMIT);
    if (angle > limit)
        angle = limit;
    if (angle < -limit)
        angle = -limit;
    write32(base, ANGLE, angle);
    repair_edges(buffer, mode, angle);
    extend_rows(buffer, mode);

    unsigned index = (2u * angle) & 0x3ff;
    int zoom = read32(base, ZOOM);
    int dx = (int16_t)read16(base, SIN_TABLE + ((index + 0x100) & 0x3ff)) * zoom / 256;
    int dy = (int16_t)read16(base, SIN_TABLE + index) * zoom / 256;
    int stride = read32(base, SOURCE_WIDTH);
    int height = read32(base, SOURCE_HEIGHT);

    struct Sampler sampler;
    sampler.source = buffer + 2 * WIDTH + 4 * blank;
    sampler.target = vga + WIDTH;
    sampler.x = ((stride << 7) & ~255) - dx * 160 + dy * 100;
    sampler.y = ((height << 7) & ~255) - dy * 160 - dx * 100;
    sampler.down_x = -dy;
    sampler.down_y = dx;
    sampler.stride = stride;

    /* The old generated row code reset its two fractional carries at the
       left edge and stepped before fetching the first pixel. */
    int32_t x = 0, y = 0;
    for (unsigned i = 0; i < WIDTH; ++i) {
        x += (int16_t)dx;
        y += (int16_t)dy;
        sampler.column[i] = (x >> 8) + (y >> 8) * stride;
    }

    int rows = SAMPLED_ROWS - (int)(4 * blank / WIDTH);
    sample_rows(&sampler, 70);
    if (hud)
        draw_vga_hud(base, vga, road_present_rank);
    sample_rows(&sampler, 84);
    if (hud)
        draw_vga_hud(base, vga, road_present_lap);
    sample_rows(&sampler, rows - 154);
    if (hud)
        draw_vga_hud(base, vga, road_present_speed);
    clear_dwords(sampler.target, blank);
}

void road_present_frame(uint8_t *base)
{
    uint32_t step = read32(base, TIMER_STEP);
    queue_frame_notices(base, step);
    unsigned blank = frame_shift(base, step);
    int mode = (int8_t)base[GRAPHICS];
    int hud = read32(base, SCENE_FRAME) != 0;
    volatile uint8_t *vga = (volatile uint8_t *)(uintptr_t)(VGA_ADDRESS - read32(base, DATA_BASE));
    uint32_t buffer = read32(base, BACK_BUFFER);
    if (mode != 0) {
        sample_frame(base, (uint8_t *)(uintptr_t)buffer, vga, blank, mode, hud);
        return;
    }
    if (hud) {
        write32(base, BACK_BUFFER, buffer + 2 * WIDTH);
        road_present_rank();
        road_present_lap();
        road_present_speed();
        write32(base, BACK_BUFFER, buffer);
        const PresentDword *first = (const void *)(uintptr_t)(buffer + WIDTH + 4 * blank);
        volatile PresentDword *out = (volatile void *)(vga + WIDTH);
        unsigned count = 198 * WIDTH / 4 - blank;
        __builtin_memcpy((void *)out, first, count * 4);
        clear_dwords(out + count, blank);
    }
}
