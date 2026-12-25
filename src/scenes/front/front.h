#ifndef WRF_FRONT_H
#define WRF_FRONT_H
#include "indexed_png.h"
#include "module_abi.h"
#include "setup_config.h"
#include <memory>
#include <stddef.h>

struct front_bigi;
struct front_credits;
struct front_scores;
struct front_setup;

/* Each page file defines its own state and how to delete it. */
struct front_delete {
    void operator()(front_bigi *page) const;
    void operator()(front_credits *page) const;
    void operator()(front_scores *page) const;
    void operator()(front_setup *page) const;
};
template <class Page> using front_page = std::unique_ptr<Page, front_delete>;

struct front_ctx {
    const wrf_host_v2 *host;
    uint8_t frame[64000], palette[768], cfg[SETUP_SIZE];
    uint8_t small_font[99 * 8 * 8], large_font[43 * 16 * 16];
    unsigned scene, tick, selection, skip_tick, record_tick, idle_ticks;
    int boot_setup, menu_fade, previous_selection, trace, attract_trigger;
    size_t record;
    uint8_t held[WRF_PAD_END];
    indexed_png raw, logos[2];
    front_page<front_bigi> bigi;
    front_page<front_credits> credits;
    front_page<front_scores> scores;
    front_page<front_setup> setup;
};

void front_put32(uint8_t *at, uint32_t value);
uint32_t front_get32(const uint8_t *at);
void front_label(struct front_ctx *ctx, const char *text, int x, int y, int large);
int front_png(struct front_ctx *ctx, const char *path, indexed_png &image);
int front_scores_open(struct front_ctx *ctx);
int front_scores_tick(struct front_ctx *ctx, unsigned tick, wrf_key key, int *done, unsigned *shade);
int front_setup_open(struct front_ctx *ctx);
int front_setup_tick(struct front_ctx *ctx, wrf_key key, unsigned tick, int *done);
int front_bigi_open(struct front_ctx *ctx);
void front_bigi_frame(struct front_ctx *ctx, unsigned tick, unsigned *shade, int *done);
int front_credits_open(struct front_ctx *ctx);
int front_credits_tick(struct front_ctx *ctx, wrf_key key, int *done, unsigned *shade);
#endif
