/* DOS VGA viewer for the full-screen indexed RAW format. */
#include <stdint.h>
#include "dos_le.h"

enum {
    WIDTH = 320,
    HEIGHT = 200,
    HEADER_BYTES = 32,
    PALETTE_BYTES = 256 * 3,
    PIXEL_OFFSET = HEADER_BYTES + PALETTE_BYTES,
    IMAGE_BYTES = WIDTH * HEIGHT,
    VGA_DAC_MAX = 63,
    HOLD_TICKS = 210
};

static uint8_t raw[PIXEL_OFFSET + IMAGE_BYTES];
static char roots[513];

void __attribute__((regparm(1))) vga_wait_retrace(uint16_t crtc_base);

static unsigned read_port(uint16_t port)
{
    uint8_t value;
    __asm__ volatile ("inb %w1, %b0" : "=a"(value) : "Nd"(port));
    return value;
}

static void write_port(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(value), "Nd"(port) : "memory");
}

static int validate_config(void)
{
    int file = dos_call(0x3d00, 0, 0, "setup\\setup.cfg");
    if (file < 0)
        return 0;
    uint8_t settings[68];
    int size = dos_call(0x3f00, file, sizeof(settings), settings);
    dos_call(0x3e00, file, 0, 0);
    return size > 0 && settings[0] == 0x0b;
}

static char *resource_directory(void)
{
    int file = dos_call(0x3d00, 0, 0, "roots.dir");
    if (file < 0)
        return 0;
    int size = dos_call(0x3f00, file, sizeof(roots) - 1, roots);
    dos_call(0x3e00, file, 0, 0);
    if (size < 0)
        return 0;
    roots[size] = 0;

    char *line = roots;
    while (*line && *line != '\r')
        ++line;
    if (*line != '\r' || line + 2 >= roots + size)
        return 0;
    char *resources = line + 2;
    line = resources;
    while (*line && *line != '\r')
        ++line;
    *line = 0;
    return resources;
}

static unsigned big_endian_word(const uint8_t *bytes)
{
    return (unsigned)bytes[0] << 8 | bytes[1];
}

static int load_image(void)
{
    int file = dos_call(0x3d00, 0, 0, "logo\\split.raw");
    if (file < 0)
        return 0;
    unsigned cursor = 0;
    while (cursor < sizeof(raw)) {
        unsigned remaining = sizeof(raw) - cursor;
        unsigned count = remaining > 4096 ? 4096 : remaining;
        int read = dos_call(0x3f00, file, count, raw + cursor);
        if (read != (int)count)
            break;
        cursor += count;
    }
    dos_call(0x3e00, file, 0, 0);
    return cursor == sizeof(raw) && big_endian_word(raw + 8) == WIDTH
        && big_endian_word(raw + 10) == HEIGHT && big_endian_word(raw + 12) == 256;
}

static void display_pixels(void)
{
    const uint8_t *source = raw + PIXEL_OFFSET;
    uintptr_t framebuffer = 0xa0000;
    unsigned count = IMAGE_BYTES / 4;
    __asm__ volatile ("push %%es; push %%ds; pop %%es; rep movsl; pop %%es"
                      : "+S"(source), "+D"(framebuffer), "+c"(count) : : "memory");
}

static void set_palette(unsigned darkness)
{
    write_port(0x3c8, 0);
    for (unsigned i = 0; i < PALETTE_BYTES; ++i) {
        unsigned component = raw[HEADER_BYTES + i] >> 2;
        write_port(0x3c9, component > darkness ? component - darkness : 0);
    }
}

static void present_image(void)
{
    unsigned darkness = VGA_DAC_MAX - 1;
    set_palette(VGA_DAC_MAX);
    vga_wait_retrace(0x3d4);
    set_palette(darkness);
    display_pixels();

    for (unsigned tick = 1; tick < HOLD_TICKS; ++tick) {
        if (!(read_port(0x60) & 0x80))
            break;
        vga_wait_retrace(0x3d4);
        if (darkness)
            set_palette(--darkness);
    }

    while (darkness < VGA_DAC_MAX) {
        vga_wait_retrace(0x3d4);
        set_palette(++darkness);
    }
}

int split_main(void)
{
    char *resources = resource_directory();
    if (!resources)
        return 2;
    if (!validate_config())
        return 1;
    unsigned video_mode = 0x0f00;
    __asm__ volatile ("int $0x10" : "+a"(video_mode) : : "ebx", "cc", "memory");
    if ((uint8_t)video_mode != 0x13)
        return 7;
    if (resources[1] == ':') {
        unsigned drive = ((unsigned)resources[0] & ~0x20u) - 'A';
        dos_call(0x0e00, 0, 0, (const void *)(uintptr_t)drive);
    }
    if (dos_call(0x3b00, 0, 0, resources) < 0 || !load_image())
        return 2;
    present_image();
    dos_call(0x0cff, 0, 0, 0);
    return 0;
}
