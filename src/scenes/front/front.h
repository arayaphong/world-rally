#ifndef WRF_FRONT_H
#define WRF_FRONT_H
#include "indexed_png.h"
#include "module_abi.h"
#include <stddef.h>

extern const wrf_host_v2 *front_host;
extern uint8_t front_frame[64000], front_palette[768], front_cfg[68];
extern uint8_t front_small[99 * 8 * 8], front_large[43 * 16 * 16];

void front_put32(uint8_t *at, uint32_t value);
uint32_t front_get32(const uint8_t *at);
void front_label(const char *text, int x, int y, int large);
int front_png(const char *path, struct indexed_png *image);
int front_scores_open(void);
int front_scores_tick(unsigned tick, wrf_key key, int *done, unsigned *shade);
void front_scores_close(void);
int front_setup_open(void);
int front_setup_tick(wrf_key key, unsigned tick, int *done);
void front_setup_close(void);
int front_bigi_open(void);
void front_bigi_frame(unsigned tick, unsigned *shade, int *done);
void front_bigi_close(void);
#endif
