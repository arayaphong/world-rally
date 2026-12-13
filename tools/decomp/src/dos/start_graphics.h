#ifndef WRF_START_GRAPHICS_H
#define WRF_START_GRAPHICS_H
#include <stdint.h>

void start_draw_menu(uint8_t *image);
void start_present(uint8_t *image);
void start_palette_init(uint8_t *image);
void start_palette_tick(uint8_t *image);
void start_black_dac(void);
#endif
