#pragma once

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Copy non-zero indexed pixels from src[0..count) over dst[0..count). */
void wrf_simd_blit_masked_u8(uint8_t *dst, const uint8_t *src, size_t count);

/* Select front[i] when non-zero, otherwise back[i], into dst[i]. */
void wrf_simd_blend_sky_u8(uint8_t *dst, const uint8_t *front, const uint8_t *back, size_t count);

/* Map 8-bit palette indices[0..count) through a 256-entry 32-bit LUT into dst. */
void wrf_simd_palette_u8_to_u32(uint32_t *dst, const uint8_t *indices,
                                const uint32_t *lut, size_t count);

/* Return the active Highway runtime dispatch target name. */
const char *wrf_simd_target_name(void);

#ifdef __cplusplus
}
#endif
