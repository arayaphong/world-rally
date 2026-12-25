#include "post_race.h"
#include "scene_ids.h"
#include "setup_config.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* What the result leads to. */
enum gov_next {
    NEXT_STAGE,
    NEXT_WINNER,
    NEXT_SELECT_CUP
};

enum {
    GOV_RANK_TICKS = 498,
    GOV_END_TICKS = 358,
    HISCORE_SIZE = 512,
    HISCORE_SLOTS_PER_COURSE = 4
};

struct hiscore_record {
    uint8_t driver;
    char name[3];
    uint32_t ticks;
};

struct post_race_ctx {
    bool winner; /* the winner page follows the rank page */
    enum gov_next next;
    unsigned timer;
    unsigned cup;
    unsigned stage;
    unsigned player_driver;
    int32_t player_rank;
    bool player_qualified;
    uint8_t rank_order[WRF_RACER_COUNT];
    struct indexed_png faces;
    uint8_t face_remap[256];
    struct art cup_art;
    struct art winner_driver;
    wrf_race_result_v2 snapshot;
};

static const char *const ai_short_names[WRF_RACER_COUNT] = {
    "dew", "kos", "ham", "amb", "mat", "chu", "ros", "ban"
};

static const char *const driver_art_names[WRF_RACER_COUNT] = {
    "DEWEYDEL", "KOSHIRO", "HAMADA", "AMBROISE",
    "MATHIAS", "CHUCKIE", "ROSEMARY", "BANNER"
};

static const char *const ordinals[8] = {
    "1st", "2nd", "3rd", "4th", "5th", "6th", "7th", "8th"
};

static uint32_t get_le32(const uint8_t *p)
{
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static void put_le32(uint8_t *p, uint32_t v)
{
    p[0] = (uint8_t)(v & 0xffu);
    p[1] = (uint8_t)((v >> 8) & 0xffu);
    p[2] = (uint8_t)((v >> 16) & 0xffu);
    p[3] = (uint8_t)((v >> 24) & 0xffu);
}

static void sanitize_name(char out[3], const char *src, uint32_t driver)
{
    bool valid = src && src[0] != '\0' && src[1] != '\0' && src[2] != '\0';
    if (!valid) {
        const char *fallback = ai_short_names[driver % WRF_RACER_COUNT];
        memcpy(out, fallback, 3);
        return;
    }
    for (unsigned i = 0; i < 3; ++i) {
        char ch = src[i];
        if (ch >= 'A' && ch <= 'Z')
            ch = (char)(ch - 'A' + 'a');
        if (!((ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') ||
              ch == ' ' || ch == '-' || ch == '.' || ch == '!' || ch == '?'))
            ch = '-';
        out[i] = ch;
    }
}

static void init_hiscore_defaults(uint8_t defaults[HISCORE_SIZE])
{
    static const char *const names[4] = {"gin", "lem", "pat", "wrf"};
    static const uint32_t times[4] = {21000, 25200, 29400, 8400};
    for (unsigned i = 0; i < 64; ++i) {
        unsigned slot = i % 4;
        defaults[8 * i] = (uint8_t)slot;
        memcpy(defaults + 8 * i + 1, names[slot], 3);
        put_le32(defaults + 8 * i + 4, times[slot]);
    }
}

static int run_hisort(struct selection_ctx *ctx, const wrf_host_v2 *host, const wrf_state_v2 *state)
{
    static const char *const path = "data/HISCORE/HISCORE.DAT";
    uint8_t scores[HISCORE_SIZE];
    uint8_t defaults[HISCORE_SIZE];
    init_hiscore_defaults(defaults);

    uint32_t count = 0;
    bool dirty = false;
    int status = host->read_resource(host->context, path, 0, scores, sizeof(scores), &count);
    if (status == -2) {
        memcpy(scores, defaults, sizeof(scores));
        dirty = true;
    } else if (status) {
        return status;
    } else {
        for (unsigned i = 0; i < 64; ++i) {
            if (i >= count / 8 || scores[8 * i] >= WRF_RACER_COUNT) {
                memcpy(scores + 8 * i, defaults + 8 * i, 8);
                dirty = true;
            }
        }
    }

    const wrf_race_result_v2 *rr = &state->race_result;
    if (rr->result_ready && rr->course >= WRF_COURSE_SCOTLAND && rr->course <= WRF_COURSE_COUNT) {
        unsigned course_idx = rr->course - WRF_COURSE_SCOTLAND;
        unsigned base = course_idx * 32;

        struct hiscore_record top[3];
        for (unsigned s = 0; s < 3; ++s) {
            const uint8_t *rec = scores + base + s * 8;
            top[s].driver = rec[0];
            memcpy(top[s].name, rec + 1, 3);
            top[s].ticks = get_le32(rec + 4);
        }

        struct hiscore_record best_lap;
        const uint8_t *lap_rec = scores + base + 3 * 8;
        best_lap.driver = lap_rec[0];
        memcpy(best_lap.name, lap_rec + 1, 3);
        best_lap.ticks = get_le32(lap_rec + 4);

        for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
            const wrf_race_entry_v2 *e = &rr->entries[i];
            if (e->driver >= WRF_RACER_COUNT)
                continue;
            char name[3];
            sanitize_name(name, e->is_player ? state->driver_name : ai_short_names[e->driver], e->driver);

            if (e->finish_rank >= 0 && e->total_ticks > 0) {
                for (unsigned pos = 0; pos < 3; ++pos) {
                    if (top[pos].ticks == 0 || e->total_ticks < top[pos].ticks) {
                        for (unsigned shift = 2; shift > pos; --shift)
                            top[shift] = top[shift - 1];
                        top[pos].driver = (uint8_t)e->driver;
                        memcpy(top[pos].name, name, 3);
                        top[pos].ticks = e->total_ticks;
                        dirty = true;
                        break;
                    }
                }
            }

            if (e->best_lap_ticks > 0 && (best_lap.ticks == 0 || e->best_lap_ticks < best_lap.ticks)) {
                best_lap.driver = (uint8_t)e->driver;
                memcpy(best_lap.name, name, 3);
                best_lap.ticks = e->best_lap_ticks;
                dirty = true;
            }
        }

        for (unsigned s = 0; s < 3; ++s) {
            uint8_t *rec = scores + base + s * 8;
            rec[0] = top[s].driver;
            memcpy(rec + 1, top[s].name, 3);
            put_le32(rec + 4, top[s].ticks);
        }
        uint8_t *lap_out = scores + base + 24;
        lap_out[0] = best_lap.driver;
        memcpy(lap_out + 1, best_lap.name, 3);
        put_le32(lap_out + 4, best_lap.ticks);

        if (ctx->trace) {
            fprintf(stderr, "hisort_done course=%u top1=%u best_lap=%u dirty=%d\n",
                    rr->course, get_le32(scores + base + 4), get_le32(scores + base + 28), dirty ? 1 : 0);
        }
    }

    if (dirty && host->write_resource) {
        int wstatus = host->write_resource(host->context, path, scores, sizeof(scores));
        if (wstatus)
            return wstatus;
    }
    return 0;
}

static void build_face_remap(struct post_race_ctx *pr, const uint8_t target_pal[768])
{
    pr->face_remap[0] = 0;
    for (unsigned idx = 1; idx < 256; ++idx) {
        int r = pr->faces.palette[idx * 3 + 0];
        int g = pr->faces.palette[idx * 3 + 1];
        int b = pr->faces.palette[idx * 3 + 2];
        unsigned best = 1;
        unsigned best_dist = 0xffffffffu;
        for (unsigned cand = 1; cand < 256; ++cand) {
            int dr = r - (int)target_pal[cand * 3 + 0];
            int dg = g - (int)target_pal[cand * 3 + 1];
            int db = b - (int)target_pal[cand * 3 + 2];
            unsigned dist = (unsigned)(dr * dr + dg * dg + db * db);
            if (dist < best_dist) {
                best_dist = dist;
                best = cand;
            }
        }
        pr->face_remap[idx] = (uint8_t)best;
    }
}

static void draw_face_tile(struct selection_ctx *ctx, const struct post_race_ctx *pr,
                           int x, int y, unsigned id)
{
    if (!pr->faces.pixels || id * 256 + 256 > pr->faces.pixel_count)
        return;
    const uint8_t *src = pr->faces.pixels + id * 256;
    for (int row = 0; row < 16; ++row) {
        int py = y + row;
        if (py < 0 || py >= SEL_HEIGHT)
            continue;
        for (int col = 0; col < 16; ++col) {
            int px = x + col;
            if (px < 0 || px >= SEL_WIDTH)
                continue;
            uint8_t c = src[row * 16 + col];
            ctx->frame[py * SEL_WIDTH + px] = pr->face_remap[c];
        }
    }
}

static void draw_rect(struct selection_ctx *ctx, int x, int y, int w, int h, uint8_t color)
{
    for (int row = y; row < y + h; ++row) {
        if (row < 0 || row >= SEL_HEIGHT)
            continue;
        for (int col = x; col < x + w; ++col) {
            if (col < 0 || col >= SEL_WIDTH)
                continue;
            ctx->frame[row * SEL_WIDTH + col] = color;
        }
    }
}

static void format_time(uint32_t ticks, char out[12])
{
    snprintf(out, 12, "%02u:%02u.%02u", (ticks / 4200) % 100, (ticks / 70) % 60, (ticks % 70) * 100 / 70);
}

static void draw_gov_rank(struct selection_ctx *ctx, const struct post_race_ctx *pr, const wrf_state_v2 *state)
{
    sel_tile_background(ctx, false);
    sel_text16(ctx, 128, 8, "rank");
    unsigned idx = pr->cup * 4 + pr->stage;
    const char *cap = course_info[idx].caption;
    sel_text8(ctx, (SEL_WIDTH - (int)strlen(cap) * 8) / 2, 28, cap);

    for (unsigned pos = 0; pos < WRF_RACER_COUNT; ++pos) {
        const wrf_race_entry_v2 *e = &pr->snapshot.entries[pr->rank_order[pos]];
        int col_x = (pos < 4) ? 12 : 168;
        int row_y = 44 + (int)(pos % 4) * 34;

        if (e->finish_rank >= 0 && e->finish_rank < 8)
            sel_text8(ctx, col_x, row_y + 4, ordinals[e->finish_rank]);
        else
            sel_text8(ctx, col_x, row_y + 4, "---");

        draw_face_tile(ctx, pr, col_x + 28, row_y, e->driver % WRF_RACER_COUNT);
        char name[4];
        sanitize_name(name, e->is_player ? state->driver_name : ai_short_names[e->driver % WRF_RACER_COUNT], e->driver);
        name[3] = '\0';
        sel_text8(ctx, col_x + 48, row_y, e->is_player ? ">" : " ");
        sel_text8(ctx, col_x + 56, row_y, name);

        if (e->finish_rank < 0)
            sel_text8(ctx, col_x + 48, row_y + 10, "out");
        else if (e->finish_rank < 3)
            sel_stars(ctx, col_x + 48, row_y + 10, 3 - (unsigned)e->finish_rank);
        if (e->finish_rank >= 0 && e->total_ticks > 0) {
            char tm[12];
            format_time(e->total_ticks, tm);
            sel_text8(ctx, col_x + 48, row_y + 20, tm);
        }
    }

    char msg[41];
    if (pr->next == NEXT_STAGE)
        snprintf(msg, sizeof(msg), "next stage %s", course_info[idx + 1].caption);
    else if (pr->next == NEXT_WINNER)
        snprintf(msg, sizeof(msg), "%s cup won", cup_names[pr->cup]);
    else if (pr->player_qualified)
        snprintf(msg, sizeof(msg), "more stars to win the cup");
    else
        snprintf(msg, sizeof(msg), "not ranked");
    sel_text8(ctx, (SEL_WIDTH - (int)strlen(msg) * 8) / 2, 184, msg);
}

static void draw_gov_winner(struct selection_ctx *ctx, const struct post_race_ctx *pr, const wrf_state_v2 *state)
{
    sel_tile_background(ctx, false);
    if (pr->winner_driver.raw.pixels)
        sel_blit(ctx, &pr->winner_driver, 40, 32);
    if (pr->cup_art.raw.pixels)
        sel_blit(ctx, &pr->cup_art, 210, 40);
    sel_text16(ctx, 112, 12, "winner");

    char line[40];
    char name[4];
    sanitize_name(name, state->driver_name, pr->player_driver);
    name[3] = '\0';
    snprintf(line, sizeof(line), "%s won %s cup", name, cup_names[pr->cup]);
    sel_text8(ctx, (SEL_WIDTH - (int)strlen(line) * 8) / 2, 174, line);

    /* Animated confetti particles in palette colors */
    for (unsigned p = 0; p < 18; ++p) {
        int px = (int)((p * 37 + pr->timer * (1 + (p % 3))) % SEL_WIDTH);
        int py = (int)((p * 29 + pr->timer * (2 + (p % 2))) % SEL_HEIGHT);
        draw_rect(ctx, px, py, 4, 2, (uint8_t)(4 + (p % 6)));
    }
}

static int render_gov(struct selection_ctx *ctx, const wrf_host_v2 *host, const wrf_state_v2 *state)
{
    const struct post_race_ctx *pr = ctx->post;
    if (pr->winner)
        draw_gov_winner(ctx, pr, state);
    else
        draw_gov_rank(ctx, pr, state);
    return host->present_frame(host->context, ctx->frame, ctx->palette);
}

static void exit_gov(const struct selection_ctx *ctx, wrf_result_v2 *result, uint32_t next_scene)
{
    if (ctx->trace) {
        fprintf(stderr, "gov_exit next_scene=%u\n", next_scene);
    }
    sel_reload(result, next_scene);
}

static void leave_rank(struct selection_ctx *ctx, const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result)
{
    struct post_race_ctx *pr = ctx->post;
    switch (pr->next) {
    case NEXT_STAGE:
        state->course += 1;
        state->lap_limit = course_info[state->course - WRF_COURSE_SCOTLAND].lap_limit;
        state->grid_ready = 1;
        memset(&state->race_result, 0, sizeof(state->race_result));
        exit_gov(ctx, result, WRF_SCENE_PRERACE);
        break;
    case NEXT_WINNER:
        pr->winner = true;
        pr->timer = 0;
        if (ctx->trace)
            fprintf(stderr, "gov_winner cup=%u\n", pr->cup);
        sel_play_effect(ctx, host, 3);
        break;
    case NEXT_SELECT_CUP:
        exit_gov(ctx, result, WRF_SCENE_CUP);
        break;
    }
}

static void leave_winner(const struct selection_ctx *ctx, wrf_state_v2 *state, wrf_result_v2 *result)
{
    if (ctx->post->cup == 3) {
        state->fade_in_menu = 0;
        exit_gov(ctx, result, WRF_SCENE_CREDITS);
        return;
    }
    state->course = WRF_COURSE_SCOTLAND + (ctx->post->cup + 1) * 4; /* SELECT CUP shows the cup this opened */
    exit_gov(ctx, result, WRF_SCENE_CUP);
}

/* Keep the best result of the stage and decide where to go. */
static int record_result(struct selection_ctx *ctx, struct post_race_ctx *pr, const wrf_host_v2 *host)
{
    struct profile *profile = &ctx->profile;
    uint8_t *best = &profile->stars[pr->cup][pr->stage];
    const bool was_won = cup_won(profile, ctx->old_wins, pr->cup);
    const uint8_t stars = pr->player_qualified ? (uint8_t)(3 - pr->player_rank) : 0;
    if (stars > *best) {
        *best = stars;
        int status = profile_save(profile, host);
        if (status)
            return status;
    }
    /* A better result on any stage can win the cup. Later wins show again after the last stage. */
    if (cup_won(profile, ctx->old_wins, pr->cup) && (!was_won || (pr->stage == 3 && pr->player_qualified)))
        pr->next = NEXT_WINNER;
    else if (pr->stage < 3 && earlier_stages_passed(profile, ctx->old_wins, pr->cup, pr->stage + 1))
        pr->next = NEXT_STAGE;
    else
        pr->next = NEXT_SELECT_CUP;
    return 0;
}

int post_race_enter(struct selection_ctx *ctx, const wrf_host_v2 *host, wrf_state_v2 *state)
{
    struct post_race_ctx *pr = calloc(1, sizeof(*pr));
    if (!pr)
        return 1;
    ctx->post = pr;

    if (ctx->scene == WRF_SCENE_HISORT)
        return run_hisort(ctx, host, state);

    if (state->course < WRF_COURSE_SCOTLAND || state->course > WRF_COURSE_COUNT)
        return 1;

    pr->cup = (state->course - WRF_COURSE_SCOTLAND) / 4;
    pr->stage = (state->course - WRF_COURSE_SCOTLAND) % 4;

    if (!sel_load_art(ctx, host, &ctx->map, "MAP") ||
        !sel_load_art(ctx, host, &ctx->bg, "DRVBCK"))
        return 1;

    /* Load large and small fonts cleanly onto ctx */
    size_t f16_size = sel_read_file(ctx, host, "assets/DATA/FON16X16.png");
    struct indexed_png f16 = {0};
    if (!f16_size || !indexed_png_decode(ctx->staging, f16_size, &f16) ||
        f16.width != 16 || f16.height != 16 * 43) {
        indexed_png_free(&f16);
        return 1;
    }
    memcpy(ctx->large_font, f16.pixels, sizeof(ctx->large_font));
    indexed_png_free(&f16);

    size_t f8_size = sel_read_file(ctx, host, "assets/DATA/FONT8X82.png");
    struct indexed_png f8 = {0};
    if (!f8_size || !indexed_png_decode(ctx->staging, f8_size, &f8) ||
        f8.width != 8 || f8.height != 8 * 99) {
        indexed_png_free(&f8);
        return 1;
    }
    memcpy(ctx->small_font, f8.pixels, sizeof(ctx->small_font));
    indexed_png_free(&f8);

    size_t face_size = sel_read_file(ctx, host, "assets/HISCORE/PORT16.png");
    if (!face_size || !indexed_png_decode(ctx->staging, face_size, &pr->faces) ||
        pr->faces.pixel_count < 8 * 256)
        return 1;

    sel_set_palette(ctx, ctx->map.raw.palette);
    memset(ctx->palette + 0x2f1, 255, 3);
    build_face_remap(pr, ctx->map.raw.palette);

    if (state->race_result.result_ready) {
        pr->snapshot = state->race_result;
    } else {
        for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
            pr->snapshot.entries[i].driver = state->grid[i].driver;
            pr->snapshot.entries[i].is_player = state->grid[i].is_player;
            pr->snapshot.entries[i].finish_rank = -1;
        }
        pr->snapshot.course = state->course;
        pr->snapshot.finish_status = 2;
    }

    pr->player_driver = state->grid[WRF_RACER_COUNT - 1].driver % WRF_RACER_COUNT;
    pr->player_rank = -1;
    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
        const wrf_race_entry_v2 *e = &pr->snapshot.entries[i];
        if (e->is_player) {
            pr->player_driver = e->driver % WRF_RACER_COUNT;
            pr->player_rank = e->finish_rank;
        }
    }

    pr->player_qualified = (pr->player_rank >= 0 && pr->player_rank <= 2 &&
                            pr->snapshot.finish_status != 2);
    int status = record_result(ctx, pr, host);
    if (status)
        return status;

    /* Order entries for GOV_RANK display: ranked 0..7 ascending, then unranked (player first). */
    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i)
        pr->rank_order[i] = (uint8_t)i;
    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
        for (unsigned j = i + 1; j < WRF_RACER_COUNT; ++j) {
            const wrf_race_entry_v2 *a = &pr->snapshot.entries[pr->rank_order[i]];
            const wrf_race_entry_v2 *b = &pr->snapshot.entries[pr->rank_order[j]];
            bool swap = false;
            if (a->finish_rank < 0 && b->finish_rank >= 0)
                swap = true;
            else if (a->finish_rank >= 0 && b->finish_rank >= 0 && b->finish_rank < a->finish_rank)
                swap = true;
            else if (a->finish_rank < 0 && b->finish_rank < 0 && b->is_player && !a->is_player)
                swap = true;
            if (swap) {
                uint8_t tmp = pr->rank_order[i];
                pr->rank_order[i] = pr->rank_order[j];
                pr->rank_order[j] = tmp;
            }
        }
    }

    char cup_name[16];
    snprintf(cup_name, sizeof(cup_name), "CUP%u", pr->cup + 1);
    sel_load_art(ctx, host, &pr->cup_art, cup_name);
    sel_load_art(ctx, host, &pr->winner_driver, driver_art_names[pr->player_driver]);

    if (ctx->trace) {
        fprintf(stderr, "gov_enter course=%u player_rank=%d stars=%u next=%d\n",
                state->course, pr->player_rank, ctx->profile.stars[pr->cup][pr->stage], (int)pr->next);
    }
    status = host->set_track(host->context, 12, ctx->music_volume);
    if (status)
        return status;
    return render_gov(ctx, host, state);
}

int post_race_update(struct selection_ctx *ctx, const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result)
{
    struct post_race_ctx *pr = ctx->post;
    if (!pr)
        return 1;
    if (ctx->scene == WRF_SCENE_HISORT) {
        sel_reload(result, WRF_SCENE_GOV);
        return 0;
    }

    for (;;) {
        wrf_key_event event;
        int status = host->poll_key(host->context, &event);
        if (status)
            return status;
        if (event.key == WRF_KEY_NONE)
            break;
        wrf_key code = event.key;
        if (code >= WRF_KEY_COUNT)
            continue;
        bool pressed = event.pressed && !ctx->held[code];
        ctx->held[code] = event.pressed;
        if (!pressed)
            continue;

        const bool confirm = code == WRF_KEY_ENTER || code == WRF_KEY_SPACE;
        if (!confirm && !(pr->winner && code == WRF_KEY_ESCAPE))
            continue;
        sel_play_effect(ctx, host, 6);
        if (pr->winner)
            leave_winner(ctx, state, result);
        else
            leave_rank(ctx, host, state, result);
        if (result->action == WRF_RELOAD)
            return 0;
    }

    ++ctx->ticks;
    ++pr->timer;

    if (pr->winner && pr->timer >= GOV_END_TICKS)
        leave_winner(ctx, state, result);
    else if (!pr->winner && pr->timer >= GOV_RANK_TICKS)
        leave_rank(ctx, host, state, result);
    if (result->action == WRF_RELOAD)
        return 0;

    return render_gov(ctx, host, state);
}

void post_race_leave(struct selection_ctx *ctx)
{
    if (!ctx || !ctx->post)
        return;
    indexed_png_free(&ctx->post->faces);
    indexed_png_free(&ctx->post->cup_art.raw);
    indexed_png_free(&ctx->post->winner_driver.raw);
    free(ctx->post);
    ctx->post = NULL;
}
