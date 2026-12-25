#ifndef WRF_FRONT_FONT_H
#define WRF_FRONT_FONT_H
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Draw text from count tightly packed glyphs. Zero pixels are transparent. */
void front_text(uint8_t *frame, const uint8_t *raster, unsigned width, unsigned height,
                unsigned count, int x, int y, const char *text);

#ifdef __cplusplus
}
#endif
#endif
