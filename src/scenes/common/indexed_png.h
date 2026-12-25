#ifndef WRF_INDEXED_PNG_H
#define WRF_INDEXED_PNG_H

#include <cstddef>
#include <cstdint>
#include <vector>

struct indexed_png {
    unsigned width, height;
    uint8_t palette[256 * 3];
    std::vector<uint8_t> pixels; /* rows from the top, without gaps */
};

/* Leaves image as it was when the data is damaged or not an 8-bit indexed PNG. */
bool indexed_png_decode(const uint8_t *data, size_t size, indexed_png &image);

#endif
