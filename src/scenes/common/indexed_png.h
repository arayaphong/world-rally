#ifndef WRF_INDEXED_PNG_H
#define WRF_INDEXED_PNG_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { INDEXED_PNG_PALETTE_BYTES = 256 * 3 };

struct indexed_png {
    unsigned width;
    unsigned height;
    uint8_t palette[INDEXED_PNG_PALETTE_BYTES];
    uint8_t *pixels;
    size_t pixel_count;
};

#ifdef __cplusplus
extern "C" {
#endif

bool indexed_png_decode(const uint8_t *data, size_t size, struct indexed_png *image);
void indexed_png_free(struct indexed_png *image);

#ifdef __cplusplus
}
#endif

#endif
