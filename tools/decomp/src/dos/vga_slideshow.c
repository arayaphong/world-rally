/* DOS Mode 13h player for user-supplied indexed image records. */
#include <stdint.h>

enum {
    SCREEN_WIDTH = 320, SCREEN_HEIGHT = 200,
    PALETTE_ENTRIES = 256, CHANNELS = 3, PALETTE_BYTES = PALETTE_ENTRIES * CHANNELS,
    FADE_RETRACES = 100, DISPLAY_CENTISECONDS = 100
};

static uint8_t pixels[SCREEN_WIDTH * 32];
static uint8_t palette[PALETTE_BYTES];

void slideshow_vga_fill(uint8_t index);
void slideshow_vga_copy(uint16_t destination, const uint8_t *source, uint16_t bytes);
void __attribute__((regparm(1))) vga_wait_retrace(uint16_t crtc_base);

static int dos_open(const char *path)
{
    uint16_t ax = 0x3d00;
    unsigned carry;
    __asm__ volatile ("int $0x21" : "+a"(ax), "=@ccc"(carry) : "d"((uint16_t)(uintptr_t)path) : "memory");
    return carry ? -(int)ax : ax;
}

static int dos_read(uint16_t file, void *buffer, uint16_t count)
{
    uint16_t ax = 0x3f00;
    unsigned carry;
    __asm__ volatile ("int $0x21" : "+a"(ax), "=@ccc"(carry)
                      : "b"(file), "c"(count), "d"((uint16_t)(uintptr_t)buffer) : "memory");
    return carry ? -(int)ax : ax;
}

static void dos_close(uint16_t file)
{
    __asm__ volatile ("int $0x21" : : "a"(0x3e00), "b"(file) : "cc", "memory");
}

static void set_mode(uint16_t mode)
{
    __asm__ volatile ("int $0x10" : : "a"(mode) : "cc", "memory");
}

static inline void write_port(uint16_t port, uint8_t byte)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(byte), "Nd"(port));
}

static void set_palette(unsigned intensity)
{
    write_port(0x3c6, 0xff);
    for (unsigned entry = 0; entry < PALETTE_ENTRIES; ++entry) {
        write_port(0x3c8, entry);
        for (unsigned channel = 0; channel < CHANNELS; ++channel) {
            unsigned dac = palette[entry * CHANNELS + channel] * intensity / (4 * FADE_RETRACES);
            write_port(0x3c9, dac);
        }
    }
}

static unsigned dos_centiseconds(void)
{
    uint16_t minutes_hours, centiseconds_seconds;
    __asm__ volatile ("int $0x21" : "=c"(minutes_hours), "=d"(centiseconds_seconds)
                      : "a"(0x2c00) : "cc", "memory");
    return ((minutes_hours & 0xff) * 60 + (centiseconds_seconds >> 8)) * 100
        + (centiseconds_seconds & 0xff);
}

static void hold_image(void)
{
    unsigned start = dos_centiseconds();
    unsigned elapsed;
    do {
        unsigned now = dos_centiseconds();
        elapsed = (now + 360000 - start) % 360000;
    } while (elapsed < DISPLAY_CENTISECONDS);
}

/* Format is little-endian width and height, 256 RGB triples, then row-order
   8-bit indices. The full-width image is placed at the vertical center. */
static int show_record(uint16_t file)
{
    uint16_t dimensions[2];
    int size = dos_read(file, dimensions, sizeof(dimensions));
    if (size == 0)
        return 0;
    if (size != sizeof(dimensions) || dimensions[0] != SCREEN_WIDTH
            || dimensions[1] == 0 || dimensions[1] > SCREEN_HEIGHT)
        return -1;
    if (dos_read(file, palette, sizeof(palette)) != sizeof(palette))
        return -1;

    unsigned height = dimensions[1];
    unsigned offset = SCREEN_WIDTH * ((SCREEN_HEIGHT - height) / 2);
    unsigned remaining = SCREEN_WIDTH * height;
    set_palette(0);
    while (remaining) {
        unsigned count = remaining < sizeof(pixels) ? remaining : sizeof(pixels);
        if (dos_read(file, pixels, count) != (int)count)
            return -1;
        if (remaining == SCREEN_WIDTH * height)
            slideshow_vga_fill(pixels[0]);
        slideshow_vga_copy(offset, pixels, count);
        offset += count;
        remaining -= count;
    }

    for (unsigned i = 0; i < FADE_RETRACES; ++i) {
        vga_wait_retrace(0x3d4);
        set_palette(i);
    }
    hold_image();
    for (unsigned i = 0; i < FADE_RETRACES; ++i) {
        vga_wait_retrace(0x3d4);
        set_palette(FADE_RETRACES - i);
    }
    return 1;
}

int slideshow_main(void)
{
    int file = dos_open("LOGO\\LOGO.DAT");
    if (file < 0)
        file = dos_open("LOGO.DAT");
    if (file < 0)
        return 1;
    set_mode(0x13);
    int result;
    do {
        result = show_record(file);
    } while (result > 0);
    dos_close(file);
    set_mode(3);
    return result < 0;
}
