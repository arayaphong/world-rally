#ifndef WRF_FRONT_H
#define WRF_FRONT_H
#include "indexed_png.h"
#include "module_abi.h"
#include "setup_config.h"
#include <stddef.h>

struct front_bigi;
struct front_credits;
struct front_scores;
struct front_setup;

struct front_ctx {
    const wrf_host_v2 *host;
    uint8_t frame[64000], palette[768], cfg[SETUP_SIZE];
    uint8_t small_font[99 * 8 * 8], large_font[43 * 16 * 16];
    unsigned scene, tick, selection, skip_tick, record_tick, idle_ticks;
    int boot_setup, menu_fade, previous_selection, trace, attract_trigger;
    size_t record;
    uint8_t held[WRF_KEY_COUNT];
    struct indexed_png raw, logos[2];
    struct front_bigi *bigi;
    struct front_credits *credits;
    struct front_scores *scores;
    struct front_setup *setup;
};

void front_put32(uint8_t *at, uint32_t value);
uint32_t front_get32(const uint8_t *at);
void front_label(struct front_ctx *ctx, const char *text, int x, int y, int large);
int front_png(struct front_ctx *ctx, const char *path, struct indexed_png *image);
int front_scores_open(struct front_ctx *ctx);
int front_scores_tick(struct front_ctx *ctx, unsigned tick, wrf_key key, int *done, unsigned *shade);
void front_scores_close(struct front_ctx *ctx);
int front_setup_open(struct front_ctx *ctx);
int front_setup_tick(struct front_ctx *ctx, wrf_key key, unsigned tick, int *done);
void front_setup_close(struct front_ctx *ctx);
int front_bigi_open(struct front_ctx *ctx);
void front_bigi_frame(struct front_ctx *ctx, unsigned tick, unsigned *shade, int *done);
void front_bigi_close(struct front_ctx *ctx);
int front_credits_open(struct front_ctx *ctx);
int front_credits_tick(struct front_ctx *ctx, wrf_key key, int *done, unsigned *shade);
void front_credits_close(struct front_ctx *ctx);
#endif
