#include "front_font.h"
#include <string.h>

static uint32_t le32(const uint8_t *p)
{
    return (uint32_t)p[0] | (uint32_t)p[1] << 8 | (uint32_t)p[2] << 16 | (uint32_t)p[3] << 24;
}

int front_font_decode(const uint8_t *cod, size_t size, uint8_t *raster,
                      unsigned width, unsigned height, unsigned count)
{
    if (!count || count > size / 8 || !width || !height || width > 320 || height > 200)
        return 0;
    const uint8_t *body = cod + count * 8;
    size_t bytes = size - count * 8;
    for (unsigned glyph = 0; glyph < count; ++glyph, raster += width * height) {
        memset(raster, 0, width * height);
        size_t pixel = le32(cod + glyph * 8), cmd = le32(cod + glyph * 8 + 4);
        const size_t pixel_end = cmd;
        if (pixel > cmd || cmd >= bytes)
            return 0;
        unsigned x = 0, y = 0;
        for (;;) {
            if (cmd >= bytes)
                return 0;
            unsigned op = body[cmd++];
            if (op == 0xc3)
                break;
            if (op == 0x03) {
                if (cmd >= bytes || body[cmd++] != 0xfa || x != width || y >= height)
                    return 0;
                x = 0;
                ++y;
            } else if (op == 0xa4 || op == 0xa5) {
                unsigned run = op == 0xa4 ? 1 : 4;
                if (run > width - x || run > pixel_end - pixel || y >= height)
                    return 0;
                memcpy(raster + y * width + x, body + pixel, run);
                x += run;
                pixel += run;
            } else if (op == 0x47) {
                ++x;
            } else if (op == 0x83 || op == 0x81) {
                unsigned length = op == 0x83 ? 1 : 4;
                if (bytes - cmd < 1 + length || body[cmd++] != 0xc7)
                    return 0;
                uint32_t skip = length == 1 ? body[cmd] : le32(body + cmd);
                if (skip > width - x)
                    return 0;
                cmd += length;
                x += skip;
            } else {
                return 0;
            }
            if (x > width)
                return 0;
        }
    }
    return 1;
}

void front_text(uint8_t *frame, const uint8_t *raster, unsigned width, unsigned height,
                unsigned count, int x, int y, const char *text)
{
    static const char order[] = "0123456789abcdefghijklmnopqrstuvwxyz .,':!?()-+[]/%"
        "\234<>\357`|$;ABCDEFGHIJKLMNOPQRSTUVWXYZ_&@#^{}*=~\1\2\3\4";
    for (; *text && x < 320; ++text, x += (int)width) {
        const char *mapped = strchr(order, (unsigned char)*text);
        if (!mapped || (unsigned)(mapped - order) >= count)
            continue;
        const uint8_t *glyph = raster + (mapped - order) * width * height;
        for (unsigned row = 0; row < height; ++row) {
            int sy = y + (int)row;
            if (sy < 0 || sy >= 200)
                continue;
            for (unsigned col = 0; col < width; ++col) {
                int sx = x + (int)col;
                uint8_t color = glyph[row * width + col];
                if (color && sx >= 0 && sx < 320)
                    frame[sy * 320 + sx] = color;
            }
        }
    }
}
