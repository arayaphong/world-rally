/* DOS LE entry for the menu and its RALLY handoff. */
#include <stdbool.h>
#include <stdint.h>

#include "dos_le.h"
#include "indexed_media.h"

enum {
    WIDTH = 320, HEIGHT = 200, PIXELS = WIDTH * HEIGHT,
    RAW_BYTES = 800 + PIXELS, ATTRACT_TICKS = 700, STATE_RESULT = 0xafacb, FADE_STEPS = 8,
    STAGE_INTRO2 = 3, STAGE_SETUP = 2, STAGE_HISCORE = 12, STAGE_ATTRACT = 5,
    VGA = 0xa0000
};
#define STAGE_QUIT UINT32_MAX

static uint8_t raw[RAW_BYTES];
static uint8_t frame[PIXELS];

static const struct option {
    const char *label;
    uint32_t stage;
} options[] = {
    {"START", STAGE_INTRO2}, {"SETUP", STAGE_SETUP},
    {"HIGH SCORES", STAGE_HISCORE}, {"QUIT", STAGE_QUIT}
};

enum { OPTION_COUNT = sizeof(options) / sizeof(*options) };

void __attribute__((regparm(1))) vga_wait_retrace(uint16_t crtc_base);

/* Five-column glyphs for the menu labels. Each seven-bit value is one column. */
static const uint8_t font[26][5] = {
    ['A'-'A'] = {0x7e,0x09,0x09,0x09,0x7e}, ['C'-'A'] = {0x3e,0x41,0x41,0x41,0x22},
    ['E'-'A'] = {0x7f,0x49,0x49,0x49,0x41}, ['G'-'A'] = {0x3e,0x41,0x49,0x49,0x7a},
    ['H'-'A'] = {0x7f,0x08,0x08,0x08,0x7f}, ['I'-'A'] = {0x41,0x41,0x7f,0x41,0x41},
    ['O'-'A'] = {0x3e,0x41,0x41,0x41,0x3e}, ['P'-'A'] = {0x7f,0x09,0x09,0x09,0x06},
    ['Q'-'A'] = {0x3e,0x41,0x51,0x21,0x5e}, ['R'-'A'] = {0x7f,0x09,0x19,0x29,0x46},
    ['S'-'A'] = {0x26,0x49,0x49,0x49,0x32}, ['T'-'A'] = {0x01,0x01,0x7f,0x01,0x01},
    ['U'-'A'] = {0x3f,0x40,0x40,0x40,0x3f}
};

static uint8_t port_in(uint16_t port)
{
    uint8_t value;
    __asm__ volatile ("inb %w1, %b0" : "=a"(value) : "Nd"(port));
    return value;
}

static void port_out(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(value), "Nd"(port) : "memory");
}

static int read_file(int file, uint8_t *out, unsigned capacity)
{
    unsigned total = 0;
    while (total < capacity) {
        unsigned remaining = capacity - total;
        unsigned count = remaining > 4096 ? 4096 : remaining;
        int received = dos_call(0x3f00, file, count, out + total);
        if (received < 0 || (unsigned)received > count)
            return -1;
        if (received == 0)
            break;
        total += (unsigned)received;
    }
    return total;
}

static bool enter_resources(void)
{
    uint8_t data[513];
    int file = dos_call(0x3d00, 0, 0, "roots.dir");
    if (file < 0)
        return false;
    int size = read_file(file, data, sizeof(data) - 1);
    dos_call(0x3e00, file, 0, 0);
    if (size < 0)
        return false;

    unsigned start = 0;
    while ((int)start < size && data[start] != '\r')
        ++start;
    if ((int)start + 2 >= size || data[start + 1] != '\n')
        return false;
    start += 2;
    unsigned end = start;
    while ((int)end < size && data[end] != '\r' && data[end] != '\n')
        ++end;
    if (start == end)
        return false;
    data[end] = 0;
    if (data[start + 1] == ':') {
        unsigned drive = (data[start] & ~0x20u) - 'A';
        dos_call(0x0e00, 0, 0, (const void *)(uintptr_t)drive);
    }
    return dos_call(0x3b00, 0, 0, data + start) >= 0;
}

static bool read_background(struct indexed_raw *image)
{
    int file = dos_call(0x3d00, 0, 0, "start\\bg_logo.raw");
    if (file < 0)
        return false;
    int size = read_file(file, raw, sizeof(raw));
    uint8_t trailing;
    int extra = dos_call(0x3f00, file, 1, &trailing);
    dos_call(0x3e00, file, 0, 0);
    return size == sizeof(raw) && extra == 0 && indexed_raw_read(raw, sizeof(raw), image)
        && image->width == WIDTH && image->height == HEIGHT;
}

static void copy_screen(uint8_t *dst, const uint8_t *src)
{
    unsigned count = PIXELS / 4;
    __asm__ volatile ("rep movsl" : "+D"(dst), "+S"(src), "+c"(count) : : "memory");
}

static void rect(unsigned x, unsigned y, unsigned w, unsigned h, uint8_t color)
{
    for (unsigned row = y; row < y + h; ++row) {
        for (unsigned col = x; col < x + w; ++col)
            frame[row * WIDTH + col] = color;
    }
}

static void label(const char *word, unsigned x, unsigned y, uint8_t color)
{
    for (; *word; ++word, x += 6) {
        if (*word < 'A' || *word > 'Z')
            continue;
        const uint8_t *glyph = font[*word - 'A'];
        for (unsigned col = 0; col < 5; ++col) {
            for (unsigned row = 0; row < 7; ++row) {
                if (glyph[col] & (1u << row))
                    frame[(y + row) * WIDTH + x + col] = color;
            }
        }
    }
}

static void draw_menu(const struct indexed_raw *image, unsigned selection)
{
    copy_screen(frame, image->pixels);
    for (unsigned i = 0; i < OPTION_COUNT; ++i) {
        unsigned y = 122 + i * 17;
        rect(96, y, 128, 15, i == selection ? 254 : 14);
        if (i == selection)
            rect(96, y, 4, 15, 235);
        label(options[i].label, 112, y + 4, 251);
    }
    vga_wait_retrace(0x3d4);
    copy_screen((uint8_t *)VGA, frame);
}

static void write_palette(const struct indexed_raw *image, unsigned gain)
{
    port_out(0x3c8, 0);
    for (unsigned i = 0; i < INDEXED_PALETTE_BYTES; ++i) {
        unsigned component = image->palette[i] >> 2;
        port_out(0x3c9, component * gain / FADE_STEPS);
    }
}

static uint32_t poll_menu(const struct indexed_raw *image)
{
    unsigned selection = 0, timeout = ATTRACT_TICKS;
    bool held[128] = {false};
    draw_menu(image, selection);
    while (timeout) {
        vga_wait_retrace(0x3d4);
        unsigned previous = selection;
        --timeout;
        for (unsigned i = 0; i < 32 && (port_in(0x64) & 1); ++i) {
            unsigned scan = port_in(0x60);
            if (scan == 0xe0 || scan == 0xe1)
                continue;
            unsigned key = scan & 0x7f;
            bool was_held = held[key];
            held[key] = !(scan & 0x80);
            if (!held[key] || was_held)
                continue;
            switch (key) {
                case 0x48: selection = (selection + OPTION_COUNT - 1) % OPTION_COUNT; break;
                case 0x50: selection = (selection + 1) % OPTION_COUNT; break;
                case 0x1c:
                case 0x39: return options[selection].stage;
                case 0x01: return STAGE_QUIT;
                default: continue;
            }
            timeout = ATTRACT_TICKS;
        }
        if (selection != previous)
            draw_menu(image, selection);
    }
    return STAGE_ATTRACT;
}

int start_main(void)
{
    __asm__ volatile ("push %%ds; pop %%es" : : : "memory");
    uint8_t settings[68];
    int file = dos_call(0x3d00, 0, 0, "setup\\setup.cfg");
    if (file < 0)
        return 1;
    int size = read_file(file, settings, sizeof(settings));
    dos_call(0x3e00, file, 0, 0);
    if (size != sizeof(settings) || settings[0] != 0x0b)
        return 1;

    struct indexed_raw image;
    if (!enter_resources() || !read_background(&image))
        return 2;
    unsigned mode = 0x0f00;
    __asm__ volatile ("int $0x10" : "+a"(mode) : : "ebx", "cc", "memory");
    if ((uint8_t)mode != 0x13)
        return 7;

    write_palette(&image, FADE_STEPS);

    uint8_t pic = port_in(0x21);
    port_out(0x21, pic | 2);
    uint32_t result = poll_menu(&image);
    port_out(0x21, pic);
    for (unsigned gain = FADE_STEPS; gain; --gain) {
        vga_wait_retrace(0x3d4);
        write_palette(&image, gain - 1);
    }
    volatile uint8_t *state = (volatile uint8_t *)STATE_RESULT;
    for (unsigned i = 0; i < 4; ++i) {
        state[i] = result >> (i * 8);
        state[i + 4] = UINT32_C(0xfffffffe) >> (i * 8);
    }
    return 0;
}
