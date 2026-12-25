#ifndef WRF_SELECTION_POST_RACE_H
#define WRF_SELECTION_POST_RACE_H

#include "course_catalog.h"
#include "indexed_png.h"
#include "profile.h"

#include <memory>
#include <stddef.h>
#include <stdint.h>
#include <string>

enum {
    SEL_WIDTH = 320,
    SEL_HEIGHT = 200,
    SEL_MAX_RAW = 800 + SEL_WIDTH * SEL_HEIGHT,
};

struct art {
    indexed_png raw;
};

struct post_race_ctx;
struct post_race_delete {
    void operator()(post_race_ctx *post) const;
};

struct selection_ctx {
    struct art bg, map, sprites[8], flags[8];
    uint8_t frame[SEL_WIDTH * SEL_HEIGHT], palette[768], staging[SEL_MAX_RAW + 1];
    uint8_t small_font[99 * 8 * 8], large_font[43 * 16 * 16];
    uint32_t scene;
    unsigned cup, stage, course_index, driver, name_slot, letter, ticks;
    unsigned cheat_pos;
    struct profile profile;
    uint8_t old_wins;       /* cups won according to SETUP.CFG */
    uint8_t locked[256];    /* the grey that stands for each color on a locked stage */
    bool pro_cheat;
    char draft[4];
    int angle, target_angle, car_x, car_y, dust_x, dust_tick, caption_x;
    int32_t bounce_peak, bounce_position;
    bool held[WRF_KEY_COUNT], trace, final_frame_reported;
    uint8_t music_volume;
    bool effects_enabled;
    std::unique_ptr<post_race_ctx, post_race_delete> post;
};

size_t sel_read_file(struct selection_ctx *ctx, const wrf_host_v2 *host, const char *path);
bool sel_load_art(struct selection_ctx *ctx, const wrf_host_v2 *host, struct art *dest, const std::string &name);
int sel_play_effect(const struct selection_ctx *ctx, const wrf_host_v2 *host, unsigned instrument);
void sel_set_palette(struct selection_ctx *ctx, const uint8_t *source);
void sel_blit(struct selection_ctx *ctx, const struct art *a, int left, int top);
void sel_text8(struct selection_ctx *ctx, int x, int y, const char *s);
void sel_text16(struct selection_ctx *ctx, int x, int y, const char *s);
void sel_centered8(struct selection_ctx *ctx, int y, const std::string &s);
/* One to three stars for a passed stage. */
void sel_stars(struct selection_ctx *ctx, int x, int y, unsigned count);
void sel_tile_background(struct selection_ctx *ctx, bool reverse);
void sel_reload(wrf_result_v2 *result, uint32_t next);

int post_race_enter(struct selection_ctx *ctx, const wrf_host_v2 *host, wrf_state_v2 *state);
int post_race_update(struct selection_ctx *ctx, const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result);

#endif
