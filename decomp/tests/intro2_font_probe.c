#include <stdint.h>
#include "../src/dos/dos_le.h"

enum {
    FONT_SET = 0x149a9, GLYPH_MAP = 0x149b5, GLYPH_ORDER = 0x14ab5,
    FRAME_WIDTH = 320, FRAME_BYTES = FRAME_WIDTH * 16 + 2, UNLOADED_FONT = 0x1bf58
};
typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));

extern unsigned font_probe_render(const uint8_t *text, uint8_t *out);

static int load_font(const char *name, uint8_t *destination, unsigned size)
{
    int handle = dos_call(0x3d00, 0, 0, name);
    if (handle < 0)
        return 0;
    int read = dos_call(0x3f00, handle, size, destination);
    int close = dos_call(0x3e00, handle, 0, 0);
    return read == (int)size && close >= 0;
}

static int dump_case(int file, uint8_t *frame, const uint8_t *text, unsigned width,
                     unsigned length, unsigned flags)
{
    for (unsigned i = 0; i < FRAME_BYTES; ++i)
        frame[i] = 0xa7;
    if (font_probe_render(text, frame + 1) != flags || frame[0] != 0xa7 ||
            frame[FRAME_BYTES - 1] != 0xa7)
        return 0;
    for (unsigned y = 0; y < 16; ++y)
        for (unsigned x = y < width ? width * length : 0; x < FRAME_WIDTH; ++x)
            if (frame[1 + FRAME_WIDTH * y + x] != 0xa7)
                return 0;
    return dos_call(0x4000, file, FRAME_BYTES, frame) == FRAME_BYTES;
}

static int check_font(uint8_t *image, int file, unsigned offset, unsigned width, unsigned count)
{
    Unaligned32 *font = (Unaligned32 *)(image + FONT_SET);
    font[0] = (uintptr_t)(image + offset);
    font[1] = width;
    font[2] = count;

    /* Only two font banks are loaded here. Use the unused 32x32 bank as the
       test canvas so it doesn't consume the LE program's 4 KiB stack. */
    uint8_t *frame = image + UNLOADED_FONT;
    const uint8_t *order = image + GLYPH_ORDER;
    for (unsigned i = 0; i < count; ++i) {
        uint8_t text[] = {order[i], 0};
        if (!dump_case(file, frame, text, width, 1, 1))
            return 0;
    }
    uint8_t plain[] = {order[0], order[5], order[8], 0};
    uint8_t stopped[] = {order[0], order[5], 0xff, order[8], 0};
    uint8_t empty[] = {0, 0};
    return dump_case(file, frame, plain, width, 3, 1) &&
           dump_case(file, frame, stopped, width, 2, 0x100) &&
           dump_case(file, frame, empty, width, 1, 1);
}

int font_probe_main(uint8_t *image)
{
    char narrow[] = "NARROW";
    char wide[] = "WIDE";
    char output[] = "GLYPHS";
    if (!load_font(narrow, image + 0x14c48, 9711) || !load_font(wide, image + 0x17adc, 13748))
        return 2;
    for (unsigned index = 0; index < 99; ++index)
        image[GLYPH_MAP + image[GLYPH_ORDER + index]] = index;

    int file = dos_call(0x3c00, 0, 0, output);
    if (file < 0)
        return 3;
    int checked = check_font(image, file, 0x14c48, 8, 99) &&
                  check_font(image, file, 0x17adc, 16, 43);
    dos_call(0x3e00, file, 0, 0);
    return checked ? 0 : 4;
}
