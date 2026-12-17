#include "front.h"
#include "front_font.h"
#include "scene_ids.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

uint32_t front_get32(const uint8_t *at)
{
    return (uint32_t)at[0] | (uint32_t)at[1] << 8 | (uint32_t)at[2] << 16 | (uint32_t)at[3] << 24;
}
void front_put32(uint8_t *at, uint32_t value)
{
    for (unsigned i = 0; i < 4; ++i)
        at[i] = (uint8_t)(value >> (i * 8));
}

int front_png(struct front_ctx *ctx, const char *path, struct indexed_png *image)
{
    indexed_png_free(image);
    enum { MAX_PNG = 1024 * 1024 };
    size_t cap = 4096, used = 0;
    uint8_t *buf = malloc(cap);
    if (!buf)
        return 2;
    for (;;) {
        if (used == cap) {
            if (cap >= MAX_PNG) {
                free(buf);
                fprintf(stderr, "front: oversized PNG %s\n", path);
                return 2;
            }
            size_t next = cap * 2;
            if (next > MAX_PNG)
                next = MAX_PNG;
            uint8_t *grown = realloc(buf, next);
            if (!grown) {
                free(buf);
                return 2;
            }
            buf = grown;
            cap = next;
        }
        uint32_t count = 0;
        int s = ctx->host->read_resource(ctx->host->context, path, used,
                                          buf + used, (uint32_t)(cap - used), &count);
        if (s) {
            free(buf);
            return s;
        }
        if (count == 0)
            break;
        used += count;
    }
    int ok = indexed_png_decode(buf, used, image);
    free(buf);
    if (!ok) {
        fprintf(stderr, "front: invalid indexed PNG %s\n", path);
        return 2;
    }
    return 0;
}

static int load_strip(struct front_ctx *ctx, const char *path, unsigned width, unsigned height,
                      unsigned count, uint8_t *out)
{
    struct indexed_png strip = {0};
    int s = front_png(ctx, path, &strip);
    if (s)
        return s;
    if (strip.width != width || strip.height != height * count) {
        fprintf(stderr, "front: unexpected strip dimensions for %s\n", path);
        indexed_png_free(&strip);
        return 2;
    }
    memcpy(out, strip.pixels, (size_t)width * height * count);
    indexed_png_free(&strip);
    return 0;
}

static int fonts(struct front_ctx *ctx)
{
    if (load_strip(ctx, "assets/DATA/FONT8X82.png", 8, 8, 99, ctx->small_font) ||
        load_strip(ctx, "assets/DATA/FON16X16.png", 16, 16, 43, ctx->large_font))
        return 2;
    return 0;
}

void front_label(struct front_ctx *ctx, const char *text, int x, int y, int large)
{
    if (large)
        front_text(ctx->frame, ctx->large_font, 16, 16, 43, x, y, text);
    else
        front_text(ctx->frame, ctx->small_font, 8, 8, 99, x, y, text);
}

static int load_config(struct front_ctx *ctx)
{
    static const uint8_t defaults[68] = {
        11,0,32,2,7,1,34,86,0,64,255,4,100,72,80,75,77,28,54,
        [21]=72,[22]=80,[23]=75,[24]=77,[25]=28,[26]=54,
        [45]=4,[47]=8,[49]=1,[51]=2,[53]=16,[55]=32,[60]=2,
        [61]=3,[62]=1,[63]=1,[64]=1,[65]=1
    };
    memcpy(ctx->cfg, defaults, 68);
    uint32_t count = 0;
    int status = ctx->host->read_resource(ctx->host->context, "data/SETUP/SETUP.CFG",
                                          0, ctx->cfg, 68, &count);
    if (status == -2)
        return ctx->host->write_resource(ctx->host->context, "data/SETUP/SETUP.CFG", ctx->cfg, 68);
    if (status)
        return status;
    return ctx->cfg[0] == 11 ? 0 : 2;
}

static void front_destroy(struct front_ctx *ctx)
{
    if (!ctx)
        return;
    front_bigi_close(ctx);
    front_credits_close(ctx);
    front_scores_close(ctx);
    front_setup_close(ctx);
    indexed_png_free(&ctx->logos[0]);
    indexed_png_free(&ctx->logos[1]);
    indexed_png_free(&ctx->raw);
    free(ctx);
}

static int32_t enter(const wrf_host_v2 *host, wrf_state_v2 *state, uint32_t id, void **instance)
{
    if (!instance || host->abi_version != WRF_SCENE_ABI_V3 || host->struct_size < sizeof(*host))
        return 2;
    *instance = NULL;
    struct front_ctx *ctx = calloc(1, sizeof(*ctx));
    if (!ctx)
        return 2;
    ctx->host = host;
    ctx->scene = id;
    ctx->previous_selection = -1;
    ctx->trace = getenv("WRF_TRACE") != NULL;
    int status = load_config(ctx);
    if (status) {
        front_destroy(ctx);
        return status;
    }
    switch (id) {
    case WRF_SCENE_SETUP:
        ctx->boot_setup = state->skip_setup;
        state->skip_setup = 0;
        if (!ctx->boot_setup)
            status = fonts(ctx) || front_setup_open(ctx);
        break;
    case WRF_SCENE_FADE:
        status = front_png(ctx, "assets/LOGO/LOGO0.png", &ctx->logos[0]) ||
                 front_png(ctx, "assets/LOGO/LOGO1.png", &ctx->logos[1]);
        for (unsigned i = 0; !status && i < 2; ++i)
            if (ctx->logos[i].width != 320 || ctx->logos[i].height == 0 || ctx->logos[i].height > 200)
                status = 2;
        break;
    case WRF_SCENE_SPLIT:
        status = front_png(ctx, "assets/LOGO/SPLIT.png", &ctx->raw);
        if (!status && (ctx->raw.width != 320 || ctx->raw.height != 200))
            status = 2;
        break;
    case WRF_SCENE_BIGI:
        status = front_bigi_open(ctx);
        break;
    case WRF_SCENE_START:
        ctx->menu_fade = state->fade_in_menu;
        state->fade_in_menu = 0;
        status = host->set_track(host->context, 0, 0) || fonts(ctx) ||
                 front_png(ctx, "assets/START/BG_LOGO.png", &ctx->raw);
        if (!status && (ctx->raw.width != 320 || ctx->raw.height != 200))
            status = 2;
        break;
    case WRF_SCENE_HISCORE:
        status = fonts(ctx) || front_scores_open(ctx);
        break;
    case WRF_SCENE_CREDITS:
        status = fonts(ctx) || front_credits_open(ctx);
        break;
    default:
        status = 2;
        break;
    }
    if (status) {
        front_destroy(ctx);
        return status;
    }
    *instance = ctx;
    return 0;
}

static int input(struct front_ctx *ctx, wrf_key *key)
{
    *key = WRF_KEY_NONE;
    for (;;) {
        wrf_key_event event;
        int s = ctx->host->poll_key(ctx->host->context, &event);
        if (s || event.key == WRF_KEY_NONE)
            return s;
        if (event.key >= WRF_KEY_COUNT)
            continue;
        int pressed = event.pressed && !ctx->held[event.key];
        ctx->held[event.key] = event.pressed;
        if (pressed) {
            *key = event.key;
            return 0;
        }
    }
}

static void reload(wrf_result_v2 *result, unsigned next)
{
    result->action = WRF_RELOAD;
    result->next_scene = next;
}

static int show(struct front_ctx *ctx, unsigned shade)
{
    uint8_t rgb[768];
    for (unsigned i = 0; i < sizeof(rgb); ++i) {
        unsigned dac = ctx->palette[i] >> 2;
        dac = dac > shade ? dac - shade : 0;
        rgb[i] = (uint8_t)((dac << 2) | (dac >> 4));
    }
    return ctx->host->present_frame(ctx->host->context, ctx->frame, rgb);
}

static int fade_record(struct front_ctx *ctx, wrf_result_v2 *result, wrf_key key)
{
    if (ctx->record >= 2)
        return 2;
    const struct indexed_png *p = &ctx->logos[ctx->record];
    unsigned h = p->height;
    memset(ctx->frame, p->pixels[0], sizeof(ctx->frame));
    memcpy(ctx->frame + ((200 - h) / 2) * 320, p->pixels, (size_t)h * 320);
    unsigned age = ctx->tick - ctx->record_tick;
    unsigned intensity = age < 100 ? age : age < 170 ? 100 : age < 270 ? 270 - age : 0;
    for (unsigned i = 0; i < 768; ++i)
        ctx->palette[i] = p->palette[i] * intensity / 100;
    if (key == WRF_KEY_ESCAPE || key == WRF_KEY_ENTER || key == WRF_KEY_SPACE || age >= 270) {
        ++ctx->record;
        ctx->record_tick = ctx->tick + 1;
        if (ctx->record == 2)
            reload(result, WRF_SCENE_SPLIT);
    }
    return 0;
}

static int menu(struct front_ctx *ctx, wrf_key key, wrf_state_v2 *state, wrf_result_v2 *result, unsigned *shade)
{
    static const char *const labels[] = {"start", "setup", "high scores", "quit"};
    static const int x[] = {140,140,116,144}, y[] = {120,130,140,160};
    static const unsigned dest[] = {WRF_SCENE_CUP, WRF_SCENE_SETUP, WRF_SCENE_HISCORE};
    static const uint32_t rolling_courses[3] = {
        WRF_COURSE_FRANCE, WRF_COURSE_NEW_YORK, WRF_COURSE_HAWAII
    };
    if (!ctx->skip_tick && (key == WRF_KEY_UP || key == WRF_KEY_DOWN)) {
        ctx->selection = (ctx->selection + (key == WRF_KEY_UP ? 3 : 1)) % 4;
        ctx->idle_ticks = 0;
        if (ctx->cfg[1] && ctx->cfg[11] && ctx->host->play_effect(ctx->host->context, 33))
            return 2;
    }
    if (!ctx->skip_tick && (key == WRF_KEY_ENTER || key == WRF_KEY_SPACE || key == WRF_KEY_ESCAPE)) {
        if (key == WRF_KEY_ESCAPE)
            ctx->selection = 3;
        else if (ctx->cfg[1] && ctx->cfg[11] && ctx->host->play_effect(ctx->host->context, 34))
            return 2;
        ctx->skip_tick = ctx->tick + 1;
    }
    if (!ctx->skip_tick) {
        ++ctx->idle_ticks;
        if (ctx->idle_ticks >= 700) {
            ctx->attract_trigger = 1;
            ctx->skip_tick = ctx->tick + 1;
        }
    }
    memcpy(ctx->frame, ctx->raw.pixels, 64000);
    memcpy(ctx->palette, ctx->raw.palette, 768);
    for (unsigned i = 0; i < 4; ++i) {
        front_label(ctx, labels[i], x[i], y[i], 0);
        if (i == ctx->selection) {
            uint8_t *pixels = ctx->frame + 320 * y[i] + x[i];
            for (unsigned n = 0; n < 8 * 320; ++n)
                if (pixels[n] == 0xfb)
                    pixels[n] = 0xeb;
        }
    }
    front_label(ctx, "(c) team17 software ltd 1996", 48, 190, 0);
    if (ctx->menu_fade && ctx->tick < 16)
        *shade = 63 - ctx->tick * 4;
    if (ctx->skip_tick && ctx->tick + 1 >= ctx->skip_tick + 10) {
        *shade = (ctx->tick + 1 - ctx->skip_tick - 10) * 4;
        if (*shade >= 63) {
            if (ctx->attract_trigger) {
                unsigned slot = state->attract_index % 3u;
                state->attract_index = (uint8_t)((slot + 1u) % 3u);
                if (slot == 0) {
                    uint32_t course = rolling_courses[state->rolling_index % 3u];
                    state->rolling_index = (uint8_t)((state->rolling_index + 1u) % 3u);
                    state->course = course;
                    state->lap_limit = 5;
                    state->credits = 1;
                    memcpy(state->driver_name, "wrf", 3);
                    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
                        state->grid[i].driver = i;
                        state->grid[i].is_player = (uint8_t)(i == WRF_RACER_COUNT - 1);
                        state->grid[i].alternate_color = 0;
                    }
                    state->grid_ready = 1;
                    reload(result, WRF_SCENE_ROLLING);
                } else if (slot == 1) {
                    reload(result, WRF_SCENE_HISCORE);
                } else {
                    reload(result, WRF_SCENE_BIGI);
                }
                if (ctx->trace) {
                    fprintf(stderr, "native_start_attract next_scene=%u attract_index=%u rolling_course=%u\n",
                            result->next_scene, (unsigned)state->attract_index,
                            result->next_scene == WRF_SCENE_ROLLING ? state->course : 0u);
                    fflush(stderr);
                }
            } else if (ctx->selection == 3) {
                result->action = WRF_FINISH;
            } else {
                reload(result, dest[ctx->selection]);
            }
        }
    }
    return 0;
}

static int32_t update(void *instance, const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result)
{
    (void)host;
    struct front_ctx *ctx = instance;
    if (!ctx)
        return 2;
    wrf_key key;
    int done = 0;
    int status = input(ctx, &key);
    unsigned shade = 0;
    result->action = WRF_CONTINUE;
    if (status)
        return status;
    switch (ctx->scene) {
    case WRF_SCENE_SETUP:
        if (ctx->boot_setup) {
            reload(result, WRF_SCENE_FADE);
            return 0;
        }
        status = front_setup_tick(ctx, key, ctx->tick, &done);
        if (done) {
            state->fade_in_menu = 1;
            reload(result, WRF_SCENE_START);
        }
        break;
    case WRF_SCENE_FADE:
        status = fade_record(ctx, result, key);
        break;
    case WRF_SCENE_SPLIT:
        memcpy(ctx->frame, ctx->raw.pixels, 64000);
        memcpy(ctx->palette, ctx->raw.palette, 768);
        shade = ctx->tick < 63 ? 63 - ctx->tick : 0;
        if (!ctx->skip_tick && (ctx->tick >= 210 || key != WRF_KEY_NONE))
            ctx->skip_tick = ctx->tick + 1;
        if (ctx->skip_tick) {
            shade += ctx->tick + 1 - ctx->skip_tick;
            if (shade >= 63)
                reload(result, WRF_SCENE_BIGI);
        }
        break;
    case WRF_SCENE_BIGI:
        front_bigi_frame(ctx, ctx->tick, &shade, &done);
        if (key != WRF_KEY_NONE || done) {
            state->fade_in_menu = key != WRF_KEY_NONE;
            reload(result, WRF_SCENE_START);
        }
        break;
    case WRF_SCENE_START:
        status = menu(ctx, key, state, result, &shade);
        break;
    case WRF_SCENE_HISCORE:
        status = front_scores_tick(ctx, ctx->tick, key, &done, &shade);
        if (done) {
            state->fade_in_menu = 1;
            reload(result, WRF_SCENE_START);
        }
        break;
    case WRF_SCENE_CREDITS:
        status = front_credits_tick(ctx, key, &done, &shade);
        if (done) {
            state->fade_in_menu = 1;
            reload(result, WRF_SCENE_START);
        }
        break;
    }
    if (!status)
        status = show(ctx, shade);
    if (status)
        return status;
    if (ctx->trace && ctx->scene == WRF_SCENE_START && !shade && (int)ctx->selection != ctx->previous_selection) {
        printf("native_start_selection=%u\n", ctx->selection);
        fflush(stdout);
        ctx->previous_selection = (int)ctx->selection;
    }
    if (ctx->trace && ctx->scene == WRF_SCENE_HISCORE && ctx->tick == 16) {
        puts("native_scores_table=1");
        fflush(stdout);
    }
    ++ctx->tick;
    return 0;
}

static void leave(void *instance, const wrf_host_v2 *host, wrf_state_v2 *state)
{
    (void)state;
    struct front_ctx *ctx = instance;
    if (!ctx)
        return;
    if (ctx->scene == WRF_SCENE_BIGI || ctx->scene == WRF_SCENE_HISCORE || ctx->scene == WRF_SCENE_CREDITS)
        host->set_track(host->context, 0, 0);
    front_destroy(ctx);
}

const wrf_scene_v3 *wrf_get_scene(void)
{
    static const wrf_scene_v3 api = {WRF_SCENE_ABI_V3, sizeof(wrf_scene_v3), enter, update, leave};
    return &api;
}
