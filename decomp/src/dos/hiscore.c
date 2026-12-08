#include <stdint.h>

#include "dos_le.h"

enum { WIDTH = 320, HEIGHT = 200, PAGE_COUNT = 4, PAGE_BYTES = WIDTH * HEIGHT };

typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));

static inline Unaligned32 *word(uint8_t *image, unsigned offset)
{
    return (Unaligned32 *)(image + offset);
}

static inline uint8_t *buffer(uint8_t *image, unsigned offset)
{
    return (uint8_t *)(uintptr_t)*word(image, offset);
}

extern void hiscore_text(const uint8_t *text, uint8_t *out);
extern void hiscore_two_digits(unsigned value, uint8_t *out);
extern void hiscore_directory(const uint8_t *path);
extern int hiscore_writable(const uint8_t *path);
extern unsigned hiscore_open_score(const uint8_t *path);
extern unsigned hiscore_file_size(void);

void hiscore_load_scores(uint8_t *image)
{
    const uint8_t *path = image + 0x449ab;
    hiscore_directory(buffer(image, 0x23337));
    if (!hiscore_writable(path)) {
        const int handle = dos_call(0x3c00, 0, 0x20, path);
        if (handle >= 0) {
            dos_call(0x4000, handle, 512, image + 0x24335);
            dos_call(0x3e00, handle, 0, 0);
        }
    }

    const unsigned handle = hiscore_open_score(path);
    const unsigned size = hiscore_file_size();
    uint8_t *scores = buffer(image, 0x44);
    *word(image, 0x449bf) = (uintptr_t)scores;
    dos_call(0x3f00, handle, size, scores);
    *word(image, 0x44) += size;
    dos_call(0x3e00, handle, 0, 0);
    hiscore_directory(buffer(image, 0x2333b));
}

static void font(uint8_t *image, unsigned glyphs, unsigned width, unsigned count)
{
    *word(image, 0x146a5) = (uintptr_t)(image + glyphs);
    *word(image, 0x146a9) = width;
    *word(image, 0x146ad) = count;
}

static void tile(uint8_t *out, const uint8_t *in)
{
    for (unsigned y = 0; y < 16; ++y) {
        for (unsigned x = 0; x < 16; ++x)
            out[x] = *in++;
        out += WIDTH;
    }
}

static void time_text(unsigned ticks, uint8_t *out, const uint8_t *punctuation)
{
    hiscore_text(punctuation, out);
    hiscore_two_digits(ticks / 4200, out);
    hiscore_two_digits(ticks / 70 % 60, out + 24);
    hiscore_two_digits(ticks % 70 * 100 / 70, out + 48);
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
        hiscore_text(title, page + 4 * WIDTH + 160 - 8 * title_length);

        tile(page + 4 * WIDTH + 8, buffer(image, 0x4491d));
        tile(page + 4 * WIDTH + 28, buffer(image, 0x44bd4));
        tile(page + 4 * WIDTH + 44, buffer(image, 0x44bd4) + 256);
        tile(page + 4 * WIDTH + 296, buffer(image, 0x44929));
        tile(page + 4 * WIDTH + 260, buffer(image, 0x44bd8));
        tile(page + 4 * WIDTH + 276, buffer(image, 0x44bd8) + 256);

        font(image, 0x14944, 8, 99);
        for (unsigned panel = 0; panel < 4; ++panel) {
            uint8_t *out = page + (28 + (panel / 2) * 88) * WIDTH + 8 + (panel % 2) * 160;
            hiscore_text(buffer(image, 0x44a4b + 4 * (4 * screen + panel)), out + 30);
            for (unsigned rank = 0; rank < 4; ++rank) {
                /* The fourth row has an extra four-pixel gap. */
                const unsigned y = 16 + 16 * rank + (rank == 3 ? 4 : 0);
                uint8_t *line = out + y * WIDTH;
                uint8_t *name = image + 0x44b23;
                for (unsigned i = 0; i < 3; ++i)
                    name[i] = scores[i + 1];
                hiscore_text(name, line);
                tile(line - 5 * WIDTH + 32,
                     buffer(image, 0x448fd + 4 * scores[0]));
                const unsigned ticks = *(const Unaligned32 *)(scores + 4);
                time_text(ticks, line + 56, image + 0x44b6f);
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
    uint8_t *frame = buffer(image, 0x984);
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

int hiscore_update(uint8_t *image)
{
    hiscore_overlay(image);
    unsigned top = *word(image, 0x448e6);
    Unaligned32 *remaining = word(image, 0x459d3);
    if (top % HEIGHT)
        top += 4;
    else {
        *remaining -= *word(image, 0x1451c);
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

    const unsigned key_released = image[0x14518] & 0x80;
    if (image[0x903])
        *word(image, 0x2455e) = 1;
    else if (top % HEIGHT == 0 && (!key_released || image[0x21cd4] || (image[0x2137d] & 0xf0)))
        *remaining = 0;

    if (*word(image, 0x2455e) == 0)
        return 0;
    if (*word(image, 0x24562))
        return *word(image, 0x2381d) == 0;
    *word(image, 0x24562) = 1;
    *word(image, 0x2381d) = 2;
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

    uint8_t *frame = buffer(image, 0x984);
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
