#include "front_font.h"
#include <string.h>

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
