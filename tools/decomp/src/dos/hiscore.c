#include <stdint.h>

#include "dos_le.h"
#include "hiscore_scene.h"
#include "wav_playback.h"

enum { WIDTH = 320, HEIGHT = 200, PAGE_COUNT = 4, PAGE_BYTES = WIDTH * HEIGHT, VGA_BASE = 0xa0000 };
enum {
    FRAME_POINTER = SCENE_OFFSET(0x984, 0x97f, 0xd44), FRAME_STORAGE = 0x1608,
    SHARED_STORAGE = 0x2420e, SHARED_BYTES = 8 * 24 + 27,
};
enum {
    DAC_INDEX = 0x3c8, DAC_DATA = 0x3c9, DAC_COLORS = 256, DAC_MAX = 63,
    PALETTE_BYTES = DAC_COLORS * 3,
#ifdef WRF_START_RUNTIME
    FADE_MODE = 0x23e1c, FADE_LATCH = 0x23e2c, FADE_SPEED = 0x23e30,
    FADE_SHADE = 0x23e31, PALETTE_POINTER = 0x23e3b, FADE_PALETTE = 0x23e47,
#else
    FADE_MODE = 0x2381d, FADE_LATCH = 0x2382d,
    FADE_SPEED = 0x23831, FADE_SHADE = 0x23832, PALETTE_POINTER = 0x2383c,
    FADE_PALETTE = 0x23848,
#endif
    SCORE_PALETTE = 0x24566, SCENE_TICKS = SCENE_OFFSET(0x1451c, 0x14518, 0x148dc),
};
enum {
#ifdef WRF_INTRO2_KEYBOARD
    KEY_PREFIX = 0xb25, LAST_SCAN = 0x1481c,
#else
    KEY_PREFIX = SCENE_OFFSET(0x824, 0x81f, 0xbe4),
    LAST_SCAN = SCENE_OFFSET(0x14518, 0x14514, 0x148d8),
#endif
    SCAN_RELEASE = 0x80,
};
enum { MUSIC_TRACK = 16, MUSIC_FADE_STEP = 3 };
enum {
    BIOS_PIT_ACCUMULATOR = SCENE_OFFSET(0x14508, 0x14504, 0x148c8),
    PREVIOUS_IRQ0_OFFSET = SCENE_OFFSET(0x1450a, 0x14506, 0x148ca),
    PREVIOUS_IRQ0_SELECTOR = SCENE_OFFSET(0x1450e, 0x1450a, 0x148ce),
    PIT_PERIOD = SCENE_OFFSET(0x14510, 0x1450c, 0x148d0),
    IRQ_TICKS = SCENE_OFFSET(0x1451a, 0x14516, 0x148da),
    MINIMUM_TICKS = SCENE_OFFSET(0x14520, 0x1451c, 0x148e0),
    IRQ_TICK_MODE = SCENE_OFFSET(0x22dd4, 0x22dd0, 0x2330c),
    PIC_COMMAND = 0x20, PIT_COUNT = 0x40, PIT_CONTROL = 0x43,
    KEYBOARD_DATA = 0x60, VGA_STATUS = 0x3da, VGA_RETRACE = 8, IRQ0_VECTOR = 8,
    LEGACY_IRQ0_ENTRY = SCENE_OFFSET(0x22db1, 0x22dad, 0x232eb),
    TIMER_ACKNOWLEDGED = 0, TIMER_CHAIN = 1, TIMER_LEGACY = 2,
};
enum {
    SPLIT_FRAME_TICKS = SCENE_OFFSET(0x233f2, 0x233ee, 0x2394a),
    SPLIT_COPY_TICKS = SCENE_OFFSET(0x233f6, 0x233f2, 0x2394e),
    SPLIT_RATIO = SCENE_OFFSET(0x233fa, 0x233f6, 0x23952),
    SPLIT_DELAY = SCENE_OFFSET(0x22f45, 0x22f41, 0x2349d),
    JOYSTICK_TICKS = SCENE_OFFSET(0x213a9, 0x213a5, 0x21769),
    VGA_WINDOW_BYTES = 65536,
    SPLIT_MIN_RATIO = 0x10000, SPLIT_MAX_RATIO = 0xe1000, SPLIT_DIVISOR = 0xd3800,
};
enum { SCORE_RECORDS = 64, SCORE_RECORD_BYTES = 8, SCORE_BYTES = SCORE_RECORDS * SCORE_RECORD_BYTES,
       SCORE_DEFAULTS = 0x24335, SCORE_ARENA = 0x44, SCORE_BUFFER = 0x449bf, COUNTRY_COUNT = 8 };
    enum { COD_TABLE = SCENE_OFFSET(0x148cf, 0x148cb, 0x14c8f),
    COD_ENTRY_BYTES = 22,
    GLYPH_MAP = SCENE_OFFSET(0x146b1, 0x146ad, 0x14a71),
       GLYPH_ORDER = SCENE_OFFSET(0x147b1, 0x147ad, 0x14b71), GLYPH_COUNT = 99, FLAG_RAW = 0x46278,
       FLAG_RAW_BYTES = 32 + 768 + 8192, PORT_RAW = 0x24556, PORT_RAW_BYTES = 4384,
       PORT_TILE_BYTES = 16 * 16, PORT_TILES = 32 + 768 };

static inline uint8_t *buffer(uint8_t *image, unsigned offset)
{
    return (uint8_t *)(uintptr_t)*word(image, offset);
}

extern void hiscore_wait_retrace(void);

void hiscore_music_start(uint8_t *image)
{
    wav_start(MUSIC_TRACK, 0, 0, image[MUSIC_VOLUME]);
}

static void music_volume(uint8_t *image)
{
    wav_volume(image[MUSIC_VOLUME]);
}

void hiscore_music_fade(uint8_t *image)
{
    const int saved = image[MUSIC_VOLUME];
    for (int level = saved; level >= 0; level -= MUSIC_FADE_STEP) {
        hiscore_wait_retrace();
        image[MUSIC_VOLUME] = (uint8_t)level;
        music_volume(image);
    }
    image[MUSIC_VOLUME] = (uint8_t)saved;
}

void hiscore_music_stop(uint8_t *image)
{
    wav_stop();
    music_volume(image);
}

void hiscore_load_scores(uint8_t *image)
{
    const uint8_t *path = image + 0x449ab;
    const uint8_t *defaults = image + SCORE_DEFAULTS;
    uint8_t *scores = buffer(image, SCORE_ARENA);
    hiscore_directory(buffer(image, PROGRAM_ROOT), 0);
    int handle = dos_call(0x3d00, 0, 0, path);
    if (handle == -2) {
        /* Create only a missing file. A damaged save stays on disk. */
        const int created = dos_call(0x5b00, 0, 0x20, path);
        if (created >= 0) {
            dos_call(0x4000, created, SCORE_BYTES, defaults);
            dos_call(0x3e00, created, 0, 0);
        } else {
            handle = dos_call(0x3d00, 0, 0, path);
        }
    }

    int count = 0;
    if (handle >= 0) {
        count = dos_call(0x3f00, handle, SCORE_BYTES, scores);
        dos_call(0x3e00, handle, 0, 0);
    }
    const unsigned complete_records = count > 0 ? (unsigned)count / SCORE_RECORD_BYTES : 0;
    for (unsigned i = 0; i < SCORE_RECORDS; ++i) {
        const unsigned offset = i * SCORE_RECORD_BYTES;
        if (i >= complete_records || scores[offset] >= COUNTRY_COUNT) {
            for (unsigned j = 0; j < SCORE_RECORD_BYTES; ++j)
                scores[offset + j] = defaults[offset + j];
        }
    }
    *word(image, SCORE_BUFFER) = (uintptr_t)scores;
    *word(image, SCORE_ARENA) += SCORE_BYTES;
    hiscore_directory(buffer(image, ASSET_ROOT), 0);
}

void hiscore_asset_error(uint8_t *image, const uint8_t *path)
{
    unsigned mode = 3;
    __asm__ volatile ("int $0x10" : "+a"(mode) : : "cc", "memory");
    unsigned length = 0;
    while (path[length])
        ++length;
    dos_call(0x0900, 0, 0, image + SCENE_OFFSET(0x53f, 0x53a, 0x8ff));
    dos_call(0x4000, 1, length, path);
    dos_call(0x0900, 0, 0, image + SCENE_OFFSET(0x555, 0x550, 0x915));
    dos_call(0x4c02, 0, 0, 0);
    __builtin_unreachable();
}

static void load_asset(uint8_t *image, const uint8_t *path, uint8_t *destination,
                       unsigned size)
{
    const int handle = dos_call(0x3d00, 0, 0, path);
    if (handle < 0)
        hiscore_asset_error(image, path);
    const int count = dos_call(0x3f00, handle, size, destination);
    uint8_t extra;
    const int tail = count == (int)size ? dos_call(0x3f00, handle, 1, &extra) : 0;
    dos_call(0x3e00, handle, 0, 0);
    if (count != (int)size || tail != 0)
        hiscore_asset_error(image, path);
}

static void load_cod(uint8_t *image, unsigned index, unsigned size)
{
    const unsigned entry = COD_TABLE + index * COD_ENTRY_BYTES;
#ifdef WRF_START_RUNTIME
    /* Each COD occupies part of one contiguous font bank. Short files leave
       the existing tail intact. Long files can reach later fonts, whose own
       reads overwrite their prefixes. Bound these writes at the bank end. */
    uint8_t *dest = buffer(image, entry);
    uint8_t *end = image + 0x21354;
    const uint8_t *path = image + entry + 4;
    int handle = dos_call(0x3d00, 0, 0, path);
    if (handle < 0)
        hiscore_asset_error(image, path);
    while (dest < end) {
        unsigned remaining = end - dest;
        unsigned block = remaining > 0xff00 ? 0xff00 : remaining;
        int got = dos_call(0x3f00, handle, block, dest);
        if (got != (int)block)
            break;
        dest += block;
    }
    dos_call(0x3e00, handle, 0, 0);
    (void)size;
#else
    load_asset(image, image + entry + 4, buffer(image, entry), size);
#endif
}

void hiscore_load_fonts(uint8_t *image)
{
    *word(image, SCENE_OFFSET(0x14814, 0x14810, 0x14bd4)) = 0x006c656d;
    for (unsigned i = 0; i < GLYPH_COUNT; ++i)
        image[GLYPH_MAP + image[GLYPH_ORDER + i]] = i;

    load_cod(image, 0, 9711);
    load_cod(image, 1, 2211);
    load_cod(image, 2, 13748);
    load_cod(image, 3, 3779);
    load_cod(image, 4, 21310);
}

void hiscore_load_background(uint8_t *image)
{
    load_asset(image, image + 0x45c1d, image + FLAG_RAW, FLAG_RAW_BYTES);
    *word(image, 0x48598) = (uintptr_t)(image + 0x485bc);
    for (unsigned offset = 0x45d7c; offset <= 0x45d88; offset += 4)
        *word(image, offset) = (uintptr_t)(image + 0x45d8c);
}

void hiscore_load_portraits(uint8_t *image)
{
    uint8_t *raw = buffer(image, SCORE_ARENA);
    load_asset(image, image + 0x448ea, raw, PORT_RAW_BYTES);
    *word(image, PORT_RAW) = (uintptr_t)raw;
    *word(image, SCORE_ARENA) += PORT_RAW_BYTES;

    uint8_t *tile = raw + PORT_TILES;
    for (unsigned i = 0; i < COUNTRY_COUNT; ++i, tile += PORT_TILE_BYTES)
        *word(image, 0x448fd + 4 * i) = (uintptr_t)tile;
    for (unsigned rank = 0; rank < 4; ++rank)
        *word(image, 0x4491d + 4 * rank) = (uintptr_t)(tile + (rank == 3 ? PORT_TILE_BYTES : 0));
    *word(image, 0x44bd4) = (uintptr_t)(tile + 2 * PORT_TILE_BYTES);
    *word(image, 0x44bd8) = (uintptr_t)(tile + 4 * PORT_TILE_BYTES);
}

static void font(uint8_t *image, unsigned glyphs, unsigned width, unsigned count)
{
    *word(image, 0x146a5) = (uintptr_t)(image + glyphs);
    *word(image, 0x146a9) = width;
    *word(image, 0x146ad) = count;
}

static void draw_glyph(const uint8_t *body, unsigned body_size, const Unaligned32 *entry,
                       unsigned width, unsigned height, uint8_t *out)
{
    unsigned pixels = entry[0];
    unsigned command = entry[1];
    const unsigned pixels_end = command;
    unsigned x = 0;
    unsigned y = 0;
    if (pixels > command)
        return;

    /* The COD assets alternate literal pixel data with commands for drawing
       or skipping pixels, then advance to the next 320-pixel scanline. */
    while (command < body_size && y < height) {
        const unsigned opcode = body[command++];
        unsigned run;
        switch (opcode) {
        case 0x47:  /* inc edi */
            ++x;
            break;
        case 0x83:  /* add edi, imm8 */
            if (body_size - command < 2 || body[command++] != 0xc7)
                return;
            x += body[command++];
            break;
        case 0xa4:  /* movsb */
        case 0xa5:  /* movsd */
            run = opcode == 0xa4 ? 1 : 4;
            if (run > width - x || run > pixels_end - pixels)
                return;
            for (unsigned i = 0; i < run; ++i)
                out[x++] = body[pixels++];
            break;
        case 0x03:  /* add edi, edx */
            if (x != width || command == body_size || body[command++] != 0xfa)
                return;
            out += WIDTH;
            x = 0;
            ++y;
            break;
        case 0xc3:  /* ret */
        default:
            return;
        }
        if (x > width)
            return;
    }
}

#ifdef WRF_INTRO2_COD
uint8_t hiscore_draw_text(uint8_t *image, const uint8_t *text, uint8_t *out)
#else
void hiscore_draw_text(uint8_t *image, const uint8_t *text, uint8_t *out)
#endif
{
    /* The five font resources and the three renderer parameters have the
       same relative layout in START and INTRO2. */
#if defined(WRF_INTRO2_COD)
    enum { FONT_SHIFT = 0x304, DRAW_GLYPH_MAP = 0x149b5 };
#elif defined(WRF_START_RUNTIME)
    enum { FONT_SHIFT = 0x3c0, DRAW_GLYPH_MAP = GLYPH_MAP };
#else
    enum { FONT_SHIFT = 0, DRAW_GLYPH_MAP = GLYPH_MAP };
#endif
    const uint8_t *table = buffer(image, 0x146a5 + FONT_SHIFT);
    const unsigned width = *word(image, 0x146a9 + FONT_SHIFT);
    const unsigned count = *word(image, 0x146ad + FONT_SHIFT);
    unsigned size;
    unsigned height;
    switch (table - image - FONT_SHIFT) {
    case 0x14944:
        size = 0x26f34 - 0x24944;
        height = 8;
        break;
    case 0x16f34:
        size = 0x277d8 - 0x26f34;
        height = 16;
        break;
    case 0x177d8:
        size = 0x2ad90 - 0x277d8;
        height = 16;
        break;
    default:
        goto invalid_font;
    }
    if (!count || count > size / 8 || (width != 8 && width != 16))
        goto invalid_font;

    const uint8_t *body = table + 8 * count;
    const uint8_t *map = image + DRAW_GLYPH_MAP;
    /* The LE routine always draws the first byte, then stops when the next
       byte is zero or has its high bit set. The decimal buffer uses FFh. */
    do {
        const unsigned glyph = map[*text++];
        if (glyph < count) {
            const Unaligned32 *entry = (const Unaligned32 *)(table + 8 * glyph);
            draw_glyph(body, size - 8 * count, entry, width, height, out);
        }
        out += width;
    } while ((int8_t)*text > 0);
#ifdef WRF_INTRO2_COD
    return *text;
invalid_font:
    return 0;
#else
invalid_font:
    return;
#endif
}

void hiscore_draw_number(uint8_t *image, int32_t value, unsigned digits, uint8_t *out)
{
    uint8_t text[22];
    uint8_t *number = text;
    if (!digits || digits > 20)
        return;
    if (value < 0) {
        *number++ = '-';
        value = (int32_t)(0u - (uint32_t)value);
    }
    number[digits] = 0xff;
    while (digits) {
        number[--digits] = '0' + value % 10;
        value /= 10;
    }
    hiscore_draw_text(image, text, out);
}

static void tile(uint8_t *out, const uint8_t *in)
{
    for (unsigned y = 0; y < 16; ++y) {
        for (unsigned x = 0; x < 16; ++x)
            out[x] = *in++;
        out += WIDTH;
    }
}

static void time_text(uint8_t *image, unsigned ticks, uint8_t *out)
{
    hiscore_draw_text(image, image + 0x44b6f, out);
    hiscore_draw_number(image, ticks / 4200, 2, out);
    hiscore_draw_number(image, ticks / 70 % 60, 2, out + 24);
    hiscore_draw_number(image, ticks % 70 * 100 / 70, 2, out + 48);
}

void hiscore_compose(uint8_t *image)
{
    uint8_t *page = buffer(image, 0x44);
    *word(image, 0x2455a) = (uintptr_t)page;
    *word(image, 0x44) += PAGE_COUNT * PAGE_BYTES;
    const uint8_t *scores = buffer(image, 0x449bf);
    for (unsigned i = 0; i < PAGE_COUNT * PAGE_BYTES; ++i)
        page[i] = 0;

    for (unsigned screen = 0; screen < PAGE_COUNT; ++screen) {
        const uint8_t *title = buffer(image, 0x44a21 + 4 * screen);
        unsigned title_length = 0;
        while (title[title_length])
            ++title_length;
        font(image, 0x177d8, 16, 43);
        hiscore_draw_text(image, title, page + 4 * WIDTH + 160 - 8 * title_length);

        tile(page + 4 * WIDTH + 8, buffer(image, 0x4491d));
        tile(page + 4 * WIDTH + 28, buffer(image, 0x44bd4));
        tile(page + 4 * WIDTH + 44, buffer(image, 0x44bd4) + 256);
        tile(page + 4 * WIDTH + 296, buffer(image, 0x44929));
        tile(page + 4 * WIDTH + 260, buffer(image, 0x44bd8));
        tile(page + 4 * WIDTH + 276, buffer(image, 0x44bd8) + 256);

        font(image, 0x14944, 8, 99);
        for (unsigned panel = 0; panel < 4; ++panel) {
            uint8_t *out = page + (28 + (panel / 2) * 88) * WIDTH + 8 + (panel % 2) * 160;
            hiscore_draw_text(image, buffer(image, 0x44a4b + 4 * (4 * screen + panel)), out + 30);
            for (unsigned rank = 0; rank < 4; ++rank) {
                /* The fourth row has an extra four-pixel gap. */
                const unsigned y = 16 + 16 * rank + (rank == 3 ? 4 : 0);
                uint8_t *line = out + y * WIDTH;
                uint8_t *name = image + 0x44b23;
                for (unsigned i = 0; i < 3; ++i)
                    name[i] = scores[i + 1];
                hiscore_draw_text(image, name, line);
                tile(line - 5 * WIDTH + 32,
                     buffer(image, 0x448fd + 4 * scores[0]));
                const unsigned ticks = *(const Unaligned32 *)(scores + 4);
                time_text(image, ticks, line + 56);
                tile(line - 5 * WIDTH + 124,
                     buffer(image, 0x4491d + 4 * rank));
                for (unsigned dy = 0; dy < 8; ++dy) {
                    uint8_t *row = line + dy * WIDTH;
                    for (unsigned x = 0; x < 128; ++x)
                        if (row[x] == 0xfb || row[x] == 0xf5)
                            row[x] = 0xf0 + rank;
                }
                scores += 8;
            }
        }
        page += PAGE_BYTES;
    }

    *word(image, 0x44a15) = PAGE_COUNT;
    *word(image, 0x44a19) = 4;
    *word(image, 0x44a1d) = (uintptr_t)page;
}

void hiscore_index_rows(uint8_t *image)
{
    const uint8_t *sheet = buffer(image, 0x2455a);
    Unaligned32 *runs = word(image, 0x254e6);
    for (unsigned row = 0; row < PAGE_COUNT * HEIGHT; ++row, sheet += WIDTH) {
        *word(image, 0x24866 + 4 * row) = (uintptr_t)runs;
        unsigned x = 0;
        while (x < WIDTH - 1) {
            /* The LE scan drops a span if its delimiter consumes the last byte. */
            const unsigned start = x;
            while (x < WIDTH - 1 && sheet[x] == 0)
                ++x;
            if (x == WIDTH - 1)
                break;
            *runs++ = x - start;
            const unsigned first = x;
            while (x < WIDTH - 1 && sheet[x] != 0)
                ++x;
            if (x == WIDTH - 1)
                break;
            *runs++ = x - first;
        }
        *runs++ = UINT32_MAX;
    }
}

void hiscore_overlay(uint8_t *image)
{
    const unsigned top = *word(image, 0x448e6);
    const uint8_t *sheet = buffer(image, 0x2455a) + top * WIDTH;
    uint8_t *frame = buffer(image, SCENE_OFFSET(0x984, 0x97f, 0xd44));
    for (unsigned row = 0; row < HEIGHT; ++row) {
        const Unaligned32 *run = (const Unaligned32 *)buffer(image, 0x24866 + 4 * (top + row));
        unsigned x = 0;
        while (*run != UINT32_MAX) {
            x += *run++;
            const unsigned length = *run++;
            if (length == UINT32_MAX)
                break;
            const unsigned end = x + length;
            while (x < end) {
                frame[x] = sheet[x];
                ++x;
            }
        }
        sheet += WIDTH;
        frame += WIDTH;
    }
}

static volatile uint8_t *vga_pixels(uint8_t *image)
{
    /* PMODE/W supplies the DOS segment base adjustment used by the scene. */
    return (volatile uint8_t *)(uintptr_t)(VGA_BASE - *word(image, VGA_BASE_ADJUSTMENT));
}

static inline void clear_dwords(volatile uint8_t *frame, unsigned words)
{
    /* The LE call gate supplies flat ES and clears DF for string operations. */
    __asm__ volatile ("rep stosl" : "+D"(frame), "+c"(words) : "a"(0) : "memory");
}

void hiscore_begin_scene(uint8_t *image)
{
    volatile uint8_t *vga = vga_pixels(image);
    for (unsigned i = 0; i < SHARED_BYTES; ++i)
        image[SHARED_STORAGE + i] = vga[PAGE_BYTES + i];

    image[RETRACE_SPLIT] = 0;
    clear_dwords(vga, PAGE_BYTES / sizeof(uint32_t));
    *word(image, SCENE_MUSIC_TRACK) = MUSIC_TRACK;
    *word(image, FRAME_POINTER) = (uintptr_t)(image + FRAME_STORAGE);
    *word(image, SCORE_ARENA) = *word(image, ARENA_START);
}

void hiscore_clear_frame(uint8_t *image)
{
    clear_dwords(buffer(image, FRAME_POINTER), PAGE_BYTES / sizeof(uint32_t));
}

void hiscore_restore_shared(uint8_t *image)
{
    volatile uint8_t *vga = vga_pixels(image);
    for (unsigned i = 0; i < SHARED_BYTES; ++i)
        vga[PAGE_BYTES + i] = image[SHARED_STORAGE + i];
}

void hiscore_end_scene(uint8_t *image)
{
    hiscore_restore_shared(image);
    image[SCENE_DONE] = 1;
    image[SCENE_REPEAT] = 0;
}

void hiscore_present(uint8_t *image)
{
    const Unaligned32 *frame = (const Unaligned32 *)buffer(image, FRAME_POINTER);
    volatile Unaligned32 *vga = (volatile Unaligned32 *)vga_pixels(image);
    for (unsigned i = 0; i < PAGE_BYTES / sizeof(*vga); ++i)
        vga[i] = frame[i];
}

typedef uint16_t Unaligned16 __attribute__((aligned(1), may_alias));

static inline volatile Unaligned16 *timer_word(uint8_t *image, unsigned offset)
{
    return (volatile Unaligned16 *)(image + offset);
}

static void pit_count(uint16_t count)
{
    out8(PIT_COUNT, count);
    out8(PIT_COUNT, count >> 8);
}

static uint16_t pit_elapsed(void)
{
    const unsigned low = in8(PIT_COUNT);
    const unsigned high = in8(PIT_COUNT);
    return 0u - (low | high << 8);
}

static void wait_retrace_start(void)
{
    while (in8(VGA_STATUS) & VGA_RETRACE)
        ;
    while (!(in8(VGA_STATUS) & VGA_RETRACE))
        ;
}

static unsigned disable_virtual_irqs(void)
{
    unsigned ax = 0x900;
    __asm__ volatile ("int $0x31" : "+a"(ax) : : "cc", "memory");
    return 0x900 | (ax & 1);
}

static void restore_virtual_irqs(unsigned state)
{
    __asm__ volatile ("int $0x31" : "+a"(state) : : "cc", "memory");
}

void hiscore_measure_display(uint8_t *image)
{
    if (!image[RETRACE_SPLIT])
        return;

    const unsigned interrupts = disable_virtual_irqs();
    const uint8_t mask = in8(PIC_MASK);
    out8(PIC_MASK, 0xfe);
    uint8_t *frame = buffer(image, FRAME_POINTER);
    volatile uint8_t *vga = vga_pixels(image);
    clear_dwords(frame, VGA_WINDOW_BYTES / sizeof(uint32_t));

    for (unsigned sample = 0; sample < 2; ++sample) {
        out8(PIT_CONTROL, 0x30);
        wait_retrace_start();
        pit_count(0);
        wait_retrace_start();
        *word(image, SPLIT_FRAME_TICKS) = pit_elapsed();

        const uint8_t *source = frame;
        volatile uint8_t *destination = vga;
        unsigned words = VGA_WINDOW_BYTES / sizeof(uint32_t);
        wait_retrace_start();
        pit_count(0);
        __asm__ volatile ("rep movsl" : "+S"(source), "+D"(destination), "+c"(words) : : "memory");
        *word(image, SPLIT_COPY_TICKS) = pit_elapsed();
    }

    const uint32_t copy_ticks = *word(image, SPLIT_COPY_TICKS);
    uint32_t ratio = copy_ticks ? (*word(image, SPLIT_FRAME_TICKS) << 16) / copy_ticks : SPLIT_MAX_RATIO;
    if (ratio < SPLIT_MIN_RATIO)
        ratio = SPLIT_MIN_RATIO;
    if (ratio > SPLIT_MAX_RATIO)
        ratio = SPLIT_MAX_RATIO;
    *word(image, SPLIT_RATIO) = ratio;
    clear_dwords(vga, VGA_WINDOW_BYTES / sizeof(uint32_t));
    out8(PIC_MASK, mask);
    restore_virtual_irqs(interrupts);
}

void hiscore_configure_split(uint8_t *image)
{
    if (!image[RETRACE_SPLIT])
        return;

    const uint16_t period = *timer_word(image, PIT_PERIOD);
    uint16_t slice = period >> 1;
    if (image[JOYSTICK_ENABLED] && slice < *timer_word(image, JOYSTICK_TICKS))
        slice = period - *timer_word(image, JOYSTICK_TICKS);

    const uint32_t factor = *word(image, SPLIT_RATIO) - SPLIT_MIN_RATIO;
    uint32_t scaled = slice;
    uint32_t remainder;
    /* Divide the full 64-bit product without a compiler runtime dependency. */
    __asm__ ("mull %2; divl %3" : "+&a"(scaled), "=&d"(remainder)
             : "r"(factor), "r"(SPLIT_DIVISOR) : "cc");
    *timer_word(image, SPLIT_DELAY) = slice - scaled;
}

static int __attribute__((noinline)) irq0_vector(unsigned function, unsigned *selector, uint32_t *offset)
{
    unsigned vector = IRQ0_VECTOR;
    unsigned success;
    __asm__ volatile ("int $0x31" : "+a"(function), "+b"(vector), "+c"(*selector),
                      "+d"(*offset), "=@ccnc"(success) : : "memory");
    return success;
}

static int install_irq0(uint8_t *image, uint32_t entry)
{
    unsigned selector = 0;
    uint32_t offset = 0;
    if (!irq0_vector(0x204, &selector, &offset))
        return 0;

    const unsigned old_selector = selector;
    __asm__ volatile ("mov %%cs, %w0" : "=r"(selector));
    if (!irq0_vector(0x205, &selector, &entry))
        return 0;

    *word(image, PREVIOUS_IRQ0_OFFSET) = offset;
    *timer_word(image, PREVIOUS_IRQ0_SELECTOR) = old_selector;
    return 1;
}

int hiscore_timer_start(uint8_t *image, uint32_t entry)
{
    const unsigned interrupts = disable_virtual_irqs();
    if (!install_irq0(image, entry) &&
        !install_irq0(image, (uintptr_t)(image + LEGACY_IRQ0_ENTRY))) {
        restore_virtual_irqs(interrupts);
        return 0;
    }

    out8(PIT_CONTROL, 0x30);
    pit_count(0x4100);
    out8(PIT_CONTROL, 0x30);
    wait_retrace_start();
    pit_count(0);
    wait_retrace_start();
    const uint16_t period = pit_elapsed() - 0xc0;
    *timer_word(image, PIT_PERIOD) = period;
    while (!(in8(VGA_STATUS) & VGA_RETRACE))
        ;
    while (in8(VGA_STATUS) & VGA_RETRACE)
        ;
    pit_count(period);
    out8(PIC_MASK, in8(PIC_MASK) & ~1u);
    restore_virtual_irqs(interrupts);
    return 1;
}

void hiscore_timer_stop(uint8_t *image)
{
    const unsigned interrupts = disable_virtual_irqs();
    unsigned selector = *timer_word(image, PREVIOUS_IRQ0_SELECTOR);
    uint32_t offset = *word(image, PREVIOUS_IRQ0_OFFSET);
    irq0_vector(0x205, &selector, &offset);
    out8(PIT_CONTROL, 0x36);
    pit_count(0);
    restore_virtual_irqs(interrupts);
}

static void wait_irq_tick(const volatile uint16_t *ticks)
{
    const uint16_t previous = *ticks;
    while (*ticks == previous)
        ;
}

void hiscore_timer_prime(uint8_t *image)
{
    volatile uint16_t *ticks = timer_word(image, IRQ_TICKS);
    for (unsigned i = 0; i < 2; ++i) {
        wait_irq_tick(ticks);
        *ticks = 0;
    }
}

void hiscore_timer_wait(uint8_t *image)
{
    volatile uint16_t *ticks = timer_word(image, IRQ_TICKS);
    wait_irq_tick(ticks);
    uint32_t elapsed = *ticks;
    const uint32_t minimum = *word(image, MINIMUM_TICKS);
    if ((int32_t)elapsed < (int32_t)minimum) {
        while ((int16_t)*ticks < (int16_t)minimum)
            ;
        elapsed = minimum;
    }
    *word(image, SCENE_TICKS) = elapsed;
    *ticks = 0;
}

void hiscore_key_event(volatile uint8_t *image, unsigned scan);

int hiscore_timer_irq(uint8_t *image)
{
    /* Keep the original dispatch for split retrace or optional DOS input devices. */
    if (
#ifdef WRF_START_RUNTIME
        image[0x39883] == 0x10 || /* The Gravis UltraSound tracker advances on IRQ0. */
#endif
        image[RETRACE_SPLIT] || image[JOYSTICK_ENABLED] ||
        (*word(image, INPUT_DRIVER) && image[INPUT_DEVICE] != 0xff))
        return TIMER_LEGACY;

    uint16_t period = *timer_word(image, PIT_PERIOD);
    if (*word(image, IRQ_TICK_MODE) == 0) {
        period += 1 - (in8(VGA_STATUS) & VGA_RETRACE);
        *timer_word(image, PIT_PERIOD) = period;
        while (!(in8(VGA_STATUS) & VGA_RETRACE))
            ;
    }
    pit_count(period);
    hiscore_key_event(image, in8(KEYBOARD_DATA));
    if (*word(image, IRQ_TICK_MODE) != 1)
        ++*timer_word(image, IRQ_TICKS);

    volatile uint16_t *accumulator = timer_word(image, BIOS_PIT_ACCUMULATOR);
    const unsigned sum = *accumulator + period;
    *accumulator = sum;
    if (sum > UINT16_MAX)
        return TIMER_CHAIN;
    out8(PIC_COMMAND, 0x20);
    return TIMER_ACKNOWLEDGED;
}

void hiscore_palette_write(const uint8_t *colors, unsigned first, unsigned count, unsigned shift)
{
    out8(DAC_INDEX, first);
    for (unsigned i = 0; i < count * 3; ++i)
        out8(DAC_DATA, colors[i] >> shift);
}

void hiscore_initial_palette(uint8_t *image)
{
    hiscore_palette_write(image + 0x48, 0, DAC_COLORS, 2);
}

void hiscore_palette_seed(uint8_t *image)
{
    const uint8_t *raw = buffer(image, PORT_RAW) + 32;
    uint8_t *palette = image + SCORE_PALETTE;
    for (unsigned i = 0; i < PALETTE_BYTES; ++i)
        palette[i] = raw[i] >> 2;
    *word(image, PALETTE_POINTER) = (uintptr_t)palette;
}

void hiscore_palette_start(uint8_t *image)
{
    uint8_t *palette = image + SCORE_PALETTE;
    *word(image, PALETTE_POINTER) = (uintptr_t)palette;
    hiscore_palette_write(palette, 0, DAC_COLORS, 0);

    for (unsigned offset = FADE_MODE; offset <= FADE_LATCH; offset += 4)
        *word(image, offset) = 0;
    *word(image, FADE_MODE) = 1;
    image[FADE_SPEED] = 4;

    const unsigned hold = *word(image, 0x242d9) ? 700 : 210;
    *word(image, 0x448e6) = 0;
    *word(image, 0x459cf) = hold;
    *word(image, 0x459d3) = hold;
    *word(image, 0x2455e) = 0;
    *word(image, 0x24562) = 0;
}

void hiscore_palette_tick(uint8_t *image)
{
    const unsigned mode = *word(image, FADE_MODE);
    if (!mode)
        return;

    const int darkening = mode == 2;
    uint8_t shade = image[FADE_SHADE];
    if (*word(image, FADE_LATCH) != 1) {
        *word(image, FADE_LATCH) = 1;
        shade = darkening ? 0 : DAC_MAX;
    }

    /* The LE multiplies in 32 bits, then uses only the low byte and signed
       comparisons. The endpoint stays active until the following overshoot. */
    const uint8_t step = image[FADE_SPEED] * *word(image, SCENE_TICKS);
    shade = darkening ? shade + step : shade - step;
    if (darkening ? (int8_t)shade > DAC_MAX : (int8_t)shade < 0) {
        shade = darkening ? DAC_MAX : 0;
        *word(image, FADE_MODE) = 0;
        *word(image, FADE_LATCH) = 0;
    }
    image[FADE_SHADE] = shade;

    const uint8_t *palette = buffer(image, PALETTE_POINTER);
    uint8_t *faded = image + FADE_PALETTE;
    for (unsigned i = 0; i < PALETTE_BYTES; ++i) {
        const uint8_t component = palette[i] - shade;
        faded[i] = (int8_t)component >= 0 ? component : 0;
    }
    hiscore_palette_write(faded, 0, DAC_COLORS, 0);
}

void hiscore_key_event(volatile uint8_t *image, unsigned scan)
{
    const unsigned prefix = image[KEY_PREFIX];
    /* Suppress the extended prefix and the fake Shift in E0 2A E0 xx. */
    if (((prefix == 0 || prefix == 2) && scan == 0xe0) || (prefix == 1 && scan == 0x2a)) {
        image[KEY_PREFIX] = prefix + 1;
        return;
    }

    image[KEY_PREFIX] = 0;
    image[LAST_SCAN] = scan;
    image[KEY_DOWN + (scan & 0x7f)] = (scan & SCAN_RELEASE) ? 0 : SCAN_RELEASE;
}

int hiscore_update(uint8_t *image)
{
    hiscore_overlay(image);
    unsigned top = *word(image, 0x448e6);
    Unaligned32 *remaining = word(image, 0x459d3);
    if (top % HEIGHT)
        top += 4;
    else {
        *remaining -= *word(image, SCENE_TICKS);
        if ((int32_t)*remaining <= 0) {
            *remaining = *word(image, 0x459cf);
            top += 4;
        }
    }
    if (top > (PAGE_COUNT - 1) * HEIGHT) {
        top = (PAGE_COUNT - 1) * HEIGHT;
        *word(image, 0x2455e) = 1;
    }
    *word(image, 0x448e6) = top;

    const volatile uint8_t *input = image;
    if (input[KEY_DOWN + 1])
        *word(image, 0x2455e) = 1;
    else if (top % HEIGHT == 0 && (!(input[LAST_SCAN] & SCAN_RELEASE) ||
                                  input[0x21cd4] || (input[0x2137d] & 0xf0)))
        *remaining = 0;

    if (*word(image, 0x2455e) == 0)
        return 0;
    if (*word(image, 0x24562))
        return *word(image, FADE_MODE) == 0;
    *word(image, 0x24562) = 1;
    *word(image, FADE_MODE) = 2;
    return 0;
}

static const uint8_t *shift_wave(uint8_t *image, unsigned offset, int delta)
{
    const uint8_t *origin = image + 0x45d8c;
    int index = buffer(image, offset) - origin + delta;
    if (index < 0)
        index += 630;
    else if (index >= 630)
        index -= 630;
    *word(image, offset) = (uintptr_t)(origin + index);
    return origin + index;
}

void hiscore_background(uint8_t *image)
{
    enum { TEXTURE_WIDTH = 384, BAND_HEIGHT = 64 };
    const uint8_t *horizontal = shift_wave(image, 0x45d7c, 2);
    const uint8_t *vertical = shift_wave(image, 0x45d80, -1);
    const uint8_t *row_wave = shift_wave(image, 0x45d84, -3);
    const uint8_t *column_wave = shift_wave(image, 0x45d88, 3);
    uint8_t *texture = buffer(image, 0x48598);
    const uint8_t *pattern = image + 0x46598;

    for (unsigned x = 0; x < TEXTURE_WIDTH; ++x) {
        unsigned first = ((vertical[x] + column_wave[x]) >> 3) & 63;
        first += (x * 128) & 8191;
        for (unsigned y = 0; y < BAND_HEIGHT; ++y)
            texture[y * TEXTURE_WIDTH + x] = pattern[first + y];
    }

    uint8_t *frame = buffer(image, SCENE_OFFSET(0x984, 0x97f, 0xd44));
    for (unsigned y = 0; y < HEIGHT; ++y) {
        const unsigned offset = (horizontal[y] + row_wave[3 * y]) >> 3;
        const uint8_t *row = texture + (y % BAND_HEIGHT) * TEXTURE_WIDTH + offset;
        Unaligned32 *out = (Unaligned32 *)frame;
        const Unaligned32 *in = (const Unaligned32 *)row;
        for (unsigned x = 0; x < WIDTH / 4; ++x)
            out[x] = in[x];
        frame += WIDTH;
    }
}
