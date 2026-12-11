#include <stdint.h>

typedef uint16_t Word __attribute__((aligned(1)));
typedef uint32_t Dword __attribute__((aligned(1)));

enum {
    WIDTH = 320, HEIGHT = 200, DAC_BYTES = 768, VGA = 0xa0000,
    JOYSTICK_ENABLED = 0x13,
    MENU_UP = 0x42ea, MENU_DOWN = 0x42ee, MENU_ENTER = 0x42f2,
    MENU_SELECTION = 0x42f6, MENU_EXIT = 0x42fa,
    CURSOR_WIDTH = 0x42fe, CURSOR_X = 0x4302, CURSOR_Y = 0x4306,
    CURSOR_SPEED = 0x430a, CURSOR_PHASE = 0x430e, CURSOR_PITCH = 0x4312,
    CURSOR_PIXELS = 0x431a, MENU_REDRAW = 0x431e, MENU_FOOTER = 0x3738,
    SCROLL_X = 0x8322, SCROLL_DX = 0x8326, TILE_WIDTH = 0x832a,
    SCROLL_Y = 0x832e, SCROLL_DY = 0x8332, TILE_HEIGHT = 0x8336,
    TILE_PITCH = 0x833a, TILE_PIXELS = 0x8342,
    DATA_LINEAR = 0x100c5, SCAN_PREFIX = 0x10475, DOWN_KEYS = 0x10553, BUFFER = 0x105d5,
    LAST_SCAN = 0x2416c, TICKS = 0x24170,
    FONT = 0x242f9, GLYPH_WIDTH = 0x242fd, FONT_GLYPHS = 0x24301,
    CHARACTER_MAP = 0x24305,
    SMALL_FONT = 0x24598, LARGE_FONT = 0x2742c,
    JOYSTICK_BITS = 0x30fcd, FADE_MODE = 0x3165a, FADE_STARTED = 0x3166a,
    FADE_SPEED = 0x3166e, FADE_LEVEL = 0x3166f, PALETTE = 0x31679, FADE_PALETTE = 0x31685,
    GRIP_PRESENT = 0x324d0, GRIP_BITS = 0x324d8,
    MENU_END = 0x4d456e64, SELECTABLE = 1, VISIBLE = 2, LARGE_TEXT = 4, ESCAPE_ACTION = 8,
};

enum { SCAN_UP = 0x48, SCAN_DOWN = 0x50, SCAN_ENTER = 0x1c, SCAN_ESCAPE = 1 };

typedef struct {
    uint32_t flags;
    const char *label;
    uint32_t argument;
    uintptr_t action;
    uintptr_t submenu;
    int32_t x;
    int32_t y;
    uintptr_t cursor;
} MenuRow;

_Static_assert(sizeof(MenuRow) == 32, "SETUP menu entries are 32 bytes");

extern void setup_draw_glyph(const uint8_t *code, const uint8_t *source, uint8_t *dest, unsigned row_gap);
extern void setup_menu_action(const MenuRow *row, const MenuRow *active, uintptr_t eax);
extern void setup_open_submenu(uintptr_t menu);

static uint32_t read32(const uint8_t *base, unsigned at)
{
    return *(const Dword *)(base + at);
}

static void write32(uint8_t *base, unsigned at, uint32_t value)
{
    *(Dword *)(base + at) = value;
}

static uint8_t scan_code(const uint8_t *base)
{
    return *(const volatile uint8_t *)(base + LAST_SCAN);
}

static uint32_t ticks(const uint8_t *base)
{
    return *(const volatile Dword *)(base + TICKS);
}

static uint8_t *buffer(const uint8_t *base)
{
    return (uint8_t *)(uintptr_t)read32(base, BUFFER);
}

static void out8(uint16_t port, uint8_t value)
{
    __asm__ volatile("outb %0, %w1" : : "a"(value), "Nd"(port));
}

void setup_read_keyboard(uint8_t *base)
{
    uint8_t scan;
    __asm__ volatile("inb $0x60, %0" : "=a"(scan));
    unsigned prefix = base[SCAN_PREFIX];
    if ((scan == 0xe0 && (prefix == 0 || prefix == 2)) || (scan == 0x2a && prefix == 1)) {
        base[SCAN_PREFIX] = prefix + 1;
    } else {
        base[SCAN_PREFIX] = 0;
        base[LAST_SCAN] = scan;
        base[DOWN_KEYS + (scan & 0x7f)] = 0x80 - (scan & 0x80);
    }
    out8(0x20, 0x20);
}

static unsigned menu_count(const MenuRow *menu)
{
    const MenuRow *end = menu;
    while (end->flags != MENU_END)
        ++end;
    return end - menu;
}

static int press(uint8_t *base, unsigned latch, unsigned scan, uint32_t grip_mask, uint16_t joystick_mask)
{
    int active = scan_code(base) == scan;
    if (!active) {
        if (read32(base, GRIP_PRESENT) == 1 && base[JOYSTICK_ENABLED] == 1)
            active = (*(const volatile Dword *)(base + GRIP_BITS) & grip_mask) != 0;
        else
            active = (*(const volatile Word *)(base + JOYSTICK_BITS) & joystick_mask) != 0;
    }
    if (active && read32(base, latch) == 1)
        return 0;
    write32(base, latch, active);
    return active;
}

static void move_selection(uint8_t *base, const MenuRow *menu, int step)
{
    int count = menu_count(menu);
    int selection = read32(base, MENU_SELECTION);
    do {
        selection += step;
        if (selection < 0)
            selection = count - 1;
        else if (selection == count)
            selection = 0;
    } while (!(menu[selection].flags & SELECTABLE));
    write32(base, MENU_SELECTION, selection);
    write32(base, MENU_REDRAW, 1);
}

void setup_menu_keys(uint8_t *base, const MenuRow *menu)
{
    if (press(base, MENU_UP, SCAN_UP, 1u << 10, 4)) {
        move_selection(base, menu, -1);
        return;
    }
    if (press(base, MENU_DOWN, SCAN_DOWN, 1u << 11, 8)) {
        move_selection(base, menu, 1);
        return;
    }
    unsigned selected = read32(base, MENU_SELECTION);
    if (press(base, MENU_ENTER, SCAN_ENTER, 0xff, 0xf0)) {
        const MenuRow *row = &menu[selected];
        if (row->flags & SELECTABLE) {
            setup_menu_action(row, row, selected * sizeof(*row));
            if (row->submenu) {
                write32(base, MENU_REDRAW, 2);
                setup_open_submenu(row->submenu);
                write32(base, MENU_REDRAW, 1);
            }
            write32(base, MENU_SELECTION, selected);
        }
        return;
    }
    if (scan_code(base) == SCAN_ESCAPE) {
        const MenuRow *last = &menu[menu_count(menu) - 1];
        if (last->flags & ESCAPE_ACTION) {
            setup_menu_action(last, menu, (uintptr_t)last);
            write32(base, MENU_SELECTION, selected);
        } else {
            write32(base, MENU_EXIT, 1);
        }
    }
}

static unsigned label_length(const char *label)
{
    const char *end = label;
    while (*end)
        ++end;
    return end - label;
}

/* Each of the shipped COD fonts has two relative offsets per glyph. Both
 * refer past the table, one to the pixels and one to the raster instructions. */
void setup_text_line(const uint8_t *base, const char *text, uint8_t *dest, unsigned pitch)
{
    const uint8_t *font = (const uint8_t *)(uintptr_t)read32(base, FONT);
    const uint8_t *data = font + 8 * read32(base, FONT_GLYPHS);
    unsigned width = read32(base, GLYPH_WIDTH);
    do {
        unsigned glyph = 8 * base[CHARACTER_MAP + (uint8_t)*text++];
        setup_draw_glyph(data + read32(font, glyph + 4), data + read32(font, glyph),
                         dest, pitch - width);
        dest += width;
    } while ((int8_t)*text > 0);
}

void setup_draw_menu(uint8_t *base, const MenuRow *menu)
{
    uint8_t *pixels = buffer(base);
    unsigned selected = read32(base, MENU_SELECTION);
    for (unsigned i = 0; menu[i].flags != MENU_END; ++i) {
        const MenuRow *row = &menu[i];
        if (!(row->flags & VISIBLE))
            continue;

        unsigned width = 8;
        uintptr_t font = (uintptr_t)(base + SMALL_FONT);
        unsigned glyphs = 99;
        if (row->flags & LARGE_TEXT) {
            width = 16;
            font = (uintptr_t)(base + LARGE_FONT);
            glyphs = 43;
        }
        write32(base, FONT, font);
        write32(base, GLYPH_WIDTH, width);
        write32(base, FONT_GLYPHS, glyphs);
        int x = row->x;
        if (x == -1)
            x = WIDTH / 2 - (label_length(row->label) * width) / 2;
        int y = 0;
        const MenuRow *anchor = row;
        while (anchor->y == -1) {
            y += 10;
            --anchor;
        }
        y += anchor->y;
        uint8_t *label = pixels + y * WIDTH + x;
        setup_text_line(base, row->label, label, WIDTH);
        if (i == selected) {
            uint8_t *highlight = label - WIDTH;
            for (unsigned j = 0; j < 9 * WIDTH; ++j)
                if (highlight[j] >= 0xf0)
                    highlight[j] += 0xf0;
        }
    }
    setup_text_line(base, (const char *)base + MENU_FOOTER, pixels + 188 * WIDTH, WIDTH);
}

void setup_draw_cursor(uint8_t *base)
{
    unsigned phase = read32(base, CURSOR_PHASE);
    unsigned pitch = read32(base, CURSOR_PITCH);
    unsigned width = read32(base, CURSOR_WIDTH);
    const uint8_t *source = (const uint8_t *)(uintptr_t)read32(base, CURSOR_PIXELS) + (phase >> 16);
    uint8_t *dest = buffer(base) + WIDTH * read32(base, CURSOR_Y) + read32(base, CURSOR_X);
    for (unsigned y = 0; y < 8; ++y) {
        for (unsigned x = 0; x < width; ++x)
            if (source[x])
                dest[x] = source[x];
        source += pitch;
        dest += WIDTH;
    }
    phase += read32(base, CURSOR_SPEED) * ticks(base);
    if (phase >= ((pitch - WIDTH) << 16))
        phase = 0;
    write32(base, CURSOR_PHASE, phase);
}

/* The scroll coordinates wrap in signed 16.16. The resource loader tiles one
 * extra screen of data so each row can be copied across the tile boundary. */
static void advance_scroll(uint8_t *base, unsigned position, unsigned speed, unsigned size)
{
    int32_t next = read32(base, position) + read32(base, speed) * ticks(base);
    int32_t limit = read32(base, size) << 16;
    while (next >= limit)
        next -= limit;
    while (next < 0)
        next += limit;
    write32(base, position, next);
}

static void copy_dwords(uint8_t *dest, const uint8_t *source, unsigned count)
{
    __asm__ volatile("rep movsl" : "+D"(dest), "+S"(source), "+c"(count) : : "memory");
}

void setup_draw_background(uint8_t *base)
{
    unsigned pitch = read32(base, TILE_PITCH);
    int32_t x = (int32_t)read32(base, SCROLL_X) >> 16;
    int32_t y = (int32_t)read32(base, SCROLL_Y) >> 16;
    const uint8_t *tile = (const uint8_t *)(uintptr_t)read32(base, TILE_PIXELS) + y * pitch + x;
    uint8_t *dest = buffer(base);
    for (unsigned row = 0; row < HEIGHT; ++row) {
        copy_dwords(dest, tile, WIDTH / 4);
        dest += WIDTH;
        tile += pitch;
    }
    advance_scroll(base, SCROLL_X, SCROLL_DX, TILE_WIDTH);
    advance_scroll(base, SCROLL_Y, SCROLL_DY, TILE_HEIGHT);
}

static void fade_palette(uint8_t *base)
{
    unsigned mode = read32(base, FADE_MODE);
    if (!mode)
        return;

    uint8_t level = base[FADE_LEVEL];
    if (read32(base, FADE_STARTED) != 1) {
        write32(base, FADE_STARTED, 1);
        level = mode == 2 ? 0 : 63;
    }
    uint8_t step = base[FADE_SPEED] * ticks(base);
    level = mode == 2 ? level + step : level - step;
    if ((mode == 2 && (int8_t)level > 63) || (mode != 2 && (int8_t)level < 0)) {
        write32(base, FADE_MODE, 0);
        write32(base, FADE_STARTED, 0);
        level = mode == 2 ? 63 : 0;
    }
    base[FADE_LEVEL] = level;
    const uint8_t *palette = (const uint8_t *)(uintptr_t)read32(base, PALETTE);
    uint8_t *faded = base + FADE_PALETTE;
    for (unsigned i = 0; i < DAC_BYTES; ++i) {
        int8_t channel = (uint8_t)(palette[i] - level);
        faded[i] = channel < 0 ? 0 : channel;
    }
    out8(0x3c8, 0);
    for (unsigned i = 0; i < DAC_BYTES; ++i)
        out8(0x3c9, faded[i]);
}

void setup_present_frame(uint8_t *base)
{
    fade_palette(base);
    copy_dwords((uint8_t *)(uintptr_t)(VGA - read32(base, DATA_LINEAR)), buffer(base), WIDTH * HEIGHT / 4);
}
