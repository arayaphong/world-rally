#ifndef WRF_FRONT_FONT_H
#define WRF_FRONT_FONT_H
#include <stddef.h>
#include <stdint.h>

/* Decode the game COD raster commands into count tightly packed glyphs.
   Returns one on success. Zero pixels in the glyphs are transparent. */
int front_font_decode(const uint8_t *cod, size_t size, uint8_t *raster,
                      unsigned width, unsigned height, unsigned count);
void front_text(uint8_t *frame, const uint8_t *raster, unsigned width, unsigned height,
                unsigned count, int x, int y, const char *text);
#endif
