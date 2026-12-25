/* Cup, driver, name and prerace scenes. */
#include "post_race.h"
#include "scene_ids.h"
#include "front_font.h"
#include "simd_blit.h"
#include "setup_config.h"

#include <math.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define WIDTH SEL_WIDTH
#define HEIGHT SEL_HEIGHT
#define MAX_RAW SEL_MAX_RAW
#define MARKER 48 /* a palette entry that no picture of SELECT CUP uses */

struct flag_site {
    int x, y, label_dx, label_dy;
};

/* INTRO2 object 1 tables at 0x2cebd, 0x2d074 and 0x2d0f4. */
static const struct flag_site sites[4][4] = {
    {{129,65,36,26}, {99,131,-4,34}, {136,74,16,30}, {74,78,-12,34}},
    {{247,83,-12,34}, {45,83,-4,34}, {129,65,-16,34}, {2,102,0,34}},
    {{45,83,-4,34}, {239,85,0,34}, {2,102,0,34}, {145,80,16,26}},
    {{136,74,-12,34}, {239,85,12,34}, {74,78,-32,34}, {200,86,-32,34}},
};
static const char *const drivers[] = {
    "DEWEYDEL","KOSHIRO","HAMADA","AMBROISE","MATHIAS","CHUCKIE","ROSEMARY","BANNER",
};

static size_t read_file(struct selection_ctx *ctx, const wrf_host_v2 *host, const char *path)
{
    uint32_t used = 0;
    while (used < sizeof(ctx->staging)) {
        uint32_t count;
        if (host->read_resource(host->context, path, used, ctx->staging + used,
                                sizeof(ctx->staging) - used, &count))
            return 0;
        if (count == 0)
            return used;
        used += count;
    }
    fprintf(stderr, "selection: oversized resource %s\n", path);
    return 0;
}

static bool load_art(struct selection_ctx *ctx, const wrf_host_v2 *host, struct art *dest, const char *name)
{
    char path[64];
    snprintf(path, sizeof(path), "assets/GO/%s.png", name);
    size_t size = read_file(ctx, host, path);
    if (!size)
        return false;
    indexed_png_free(&dest->raw);
    if (!indexed_png_decode(ctx->staging, size, &dest->raw)) {
        fprintf(stderr, "selection: invalid indexed PNG %s\n", path);
        return false;
    }
    return true;
}

static int play_effect(const struct selection_ctx *ctx, const wrf_host_v2 *host, unsigned instrument)
{
    return ctx->effects_enabled ? host->play_effect(host->context, instrument) : 0;
}

static bool load_font(struct selection_ctx *ctx, const wrf_host_v2 *host, const char *path,
                      unsigned edge, unsigned count, uint8_t *raster)
{
    size_t size = read_file(ctx, host, path);
    struct indexed_png png = {0};
    if (size && indexed_png_decode(ctx->staging, size, &png)) {
        if (png.width == edge && png.height == edge * count) {
            memcpy(raster, png.pixels, (size_t)edge * edge * count);
            indexed_png_free(&png);
            return true;
        }
        indexed_png_free(&png);
    }
    fprintf(stderr, "selection: invalid game font %s\n", path);
    return false;
}

static void free_art(struct art *art)
{
    indexed_png_free(&art->raw);
}

static void leave(void *instance, const wrf_host_v2 *host, wrf_state_v2 *state)
{
    (void)host;
    (void)state;
    struct selection_ctx *ctx = instance;
    if (!ctx)
        return;
    free_art(&ctx->bg);
    free_art(&ctx->map);
    for (unsigned i = 0; i < 8; ++i) {
        free_art(&ctx->sprites[i]);
        free_art(&ctx->flags[i]);
    }
    post_race_leave(ctx);
    free(ctx);
}

static void set_palette(struct selection_ctx *ctx, const uint8_t *source)
{
    for (unsigned i = 0; i < sizeof(ctx->palette); ++i)
        ctx->palette[i] = (source[i] & 0xfc) | (source[i] >> 6);
}

static void sprite(struct selection_ctx *ctx, const struct art *a, int left, int top, int width, int height)
{
    for (int y = top < 0 ? -top : 0; y < height && top + y < HEIGHT; ++y) {
        const uint8_t *row = a->raw.pixels + (y * (int)a->raw.height / height) * a->raw.width;
        for (int x = left < 0 ? -left : 0; x < width && left + x < WIDTH; ++x) {
            uint8_t index = row[x * (int)a->raw.width / width];
            if (index)
                ctx->frame[(top + y) * WIDTH + left + x] = index;
        }
    }
}

static void blit(struct selection_ctx *ctx, const struct art *a, int left, int top)
{
    int y0 = top < 0 ? 0 : top;
    int y1 = top + (int)a->raw.height;
    if (y1 > HEIGHT)
        y1 = HEIGHT;
    int x0 = left < 0 ? 0 : left;
    int x1 = left + (int)a->raw.width;
    if (x1 > WIDTH)
        x1 = WIDTH;
    if (x0 >= x1)
        return;
    const size_t span = (size_t)(x1 - x0);
    for (int y = y0; y < y1; ++y) {
        const uint8_t *src = a->raw.pixels + (size_t)(y - top) * a->raw.width + (size_t)(x0 - left);
        uint8_t *dst = ctx->frame + (size_t)y * WIDTH + (size_t)x0;
        wrf_simd_blit_masked_u8(dst, src, span);
    }
}

static void text8(struct selection_ctx *ctx, int x, int y, const char *s)
{
    front_text(ctx->frame, ctx->small_font, 8, 8, 99, x, y, s);
}

static void text16(struct selection_ctx *ctx, int x, int y, const char *s)
{
    front_text(ctx->frame, ctx->large_font, 16, 16, 43, x, y, s);
}

static void tile_background(struct selection_ctx *ctx, bool reverse)
{
    unsigned w = ctx->bg.raw.width, h = ctx->bg.raw.height;
    unsigned dx = ctx->ticks % w, dy = (ctx->ticks / 2) % h;
    if (reverse) {
        dx = w - dx;
        dy = h - dy;
    }
    for (unsigned y = 0; y < HEIGHT; ++y) {
        const uint8_t *row = ctx->bg.raw.pixels + ((dy + y) % h) * w;
        for (unsigned x = 0; x < WIDTH; ++x)
            ctx->frame[y * WIDTH + x] = row[(dx + x) % w];
    }
}

static bool can_play(const struct selection_ctx *ctx, unsigned cup, unsigned stage)
{
    return (cup_open(&ctx->profile, ctx->old_wins, cup) || (cup == 3 && ctx->pro_cheat)) &&
           earlier_stages_passed(&ctx->profile, ctx->old_wins, cup, stage);
}

/* The palette of the map has greys for the stages that cannot be played yet. */
static void find_greys(struct selection_ctx *ctx)
{
    const uint8_t *palette = ctx->palette;
    int light[256];
    for (unsigned i = 0; i < 256; ++i)
        light[i] = palette[i * 3] * 30 + palette[i * 3 + 1] * 59 + palette[i * 3 + 2] * 11;
    for (unsigned i = 1; i < 256; ++i) {
        int nearest = 25600;
        for (unsigned grey = 1; grey < 256; ++grey) {
            const uint8_t *c = palette + grey * 3;
            const int high = c[0] > c[1] ? (c[0] > c[2] ? c[0] : c[2]) : (c[1] > c[2] ? c[1] : c[2]);
            const int low = c[0] < c[1] ? (c[0] < c[2] ? c[0] : c[2]) : (c[1] < c[2] ? c[1] : c[2]);
            const int distance = abs(light[grey] - light[i] / 2);
            if (high - low < 28 && distance < nearest) {
                nearest = distance;
                ctx->locked[i] = (uint8_t)grey;
            }
        }
    }
}

static void stars(struct selection_ctx *ctx, int x, int y, unsigned count)
{
    static const char shape[8][9] = {
        "...#....", "..#o#...", "###o###.", "#ooooo#.", ".#ooo#..", "#oo+oo#.", "#o###o#.", "##...##.",
    };
    for (; count > 0; --count, x += 8)
        for (int row = 0; row < 8; ++row)
            for (int col = 0; col < 8; ++col)
                if (shape[row][col] != '.') /* colors of the MAP palette */
                    ctx->frame[(y + row) * WIDTH + x + col] =
                        shape[row][col] == 'o' ? 247 : shape[row][col] == '+' ? 246 : 151;
}

/* A ring around the red dot of the map where the flag of the chosen stage stands. */
static void draw_marker(struct selection_ctx *ctx)
{
    static const char shape[9][16] = {
        "....#######....", "..##ooooooo##..", ".#ooo#####ooo#.", "#oo##.....##oo#", "#oo#.......#oo#",
        "#oo##.....##oo#", ".#ooo#####ooo#.", "..##ooooooo##..", "....#######....",
    };
    const struct flag_site *p = &sites[ctx->cup][ctx->stage];
    for (int row = 0; row < 9; ++row)
        for (int col = 0; col < 15; ++col)
            if (shape[row][col] != '.')
                ctx->frame[(p->y + 26 + row) * WIDTH + p->x + 1 + col] = shape[row][col] == 'o' ? MARKER : 151;
}

/* Draw a flag and its label, then turn what they changed grey if the stage is locked. */
static void draw_stage(struct selection_ctx *ctx, unsigned stage)
{
    const struct flag_site *p = &sites[ctx->cup][stage];
    const struct art *flag = &ctx->flags[(ctx->ticks / 8 % 2) * 4 + stage];
    const char *label = course_info[ctx->cup * 4 + stage].label;
    const int x = p->x + p->label_dx, y = p->y + p->label_dy;
    if (can_play(ctx, ctx->cup, stage)) {
        blit(ctx, flag, p->x, p->y);
        text8(ctx, x, y, label);
        /* Two labels of the last cup have another label beside them. */
        const bool below = ctx->cup == 3 && stage >= 2;
        stars(ctx, below ? x : x + (int)strlen(label) * 8 + 1, below ? y + 9 : y,
              ctx->profile.stars[ctx->cup][stage]);
        return;
    }
    static uint8_t map[WIDTH * HEIGHT];
    memcpy(map, ctx->frame, sizeof(map));
    memset(ctx->frame, 0, sizeof(ctx->frame));
    blit(ctx, flag, p->x, p->y);
    text8(ctx, x, y, label);
    for (unsigned i = 0; i < sizeof(map); ++i)
        ctx->frame[i] = ctx->frame[i] ? ctx->locked[ctx->frame[i]] : map[i];
}

static void draw_cup(struct selection_ctx *ctx)
{
    tile_background(ctx, false);
    blit(ctx, &ctx->map, 0, 0);
    blit(ctx, &ctx->sprites[ctx->cup], 222, 1);
    draw_marker(ctx);
    for (unsigned i = 0; i < 4; ++i)
        draw_stage(ctx, i);
    text16(ctx, 40, 14, "select cup");
    if (ctx->pro_cheat)
        text8(ctx, (WIDTH - 15 * 8) / 2, 146, "pro cup enabled");
    const unsigned course = ctx->cup * 4 + ctx->stage;
    char label[48] = "";
    if (!can_play(ctx, ctx->cup, 0)) {
        unsigned next = ctx->cup - 1; /* the last cup before this one that can be played */
        while (!cup_open(&ctx->profile, ctx->old_wins, next))
            --next;
        snprintf(label, sizeof(label), "win %s cup to unlock", cup_names[next]);
    } else if (!can_play(ctx, ctx->cup, ctx->stage)) {
        unsigned next = course - 1; /* the last stage before this one that can be played */
        while (!can_play(ctx, ctx->cup, next % 4))
            --next;
        snprintf(label, sizeof(label), "finish %s to unlock", course_info[next].caption);
    } else if (cup_won(&ctx->profile, ctx->old_wins, ctx->cup))
        snprintf(label, sizeof(label), "winner");
    text8(ctx, (WIDTH - (int)strlen(label) * 8) / 2, 176, label);
    snprintf(label, sizeof(label), "stage %s  up/down", course_info[course].caption);
    text8(ctx, (WIDTH - (int)strlen(label) * 8) / 2, 188, label);
}

/* INTRO2 projects a carousel with radius 200, camera depth -200 and a
   1024-unit projection plane. Nearest sprite is the active driver. */
static void draw_drivers(struct selection_ctx *ctx)
{
    struct projected { int x, depth; unsigned id; } projected[8];
    tile_background(ctx, true);
    for (unsigned i = 0; i < 8; ++i) {
        double a = (int)(i * 45) * (3.14159265358979323846 / 180);
        double turn = ctx->angle * (3.14159265358979323846 / 180);
        int x0 = (int)floor(round(sin(a) * 1024) * 200 / 1024);
        int z0 = (int)floor(round(cos(a) * 1024) * 200 / 1024);
        int rot_sin = (int)round(sin(turn) * 1024);
        int rot_cos = (int)round(cos(turn) * 1024);
        int x = x0 * rot_cos + z0 * rot_sin;
        int z = -200 * 1024 - x0 * rot_sin + z0 * rot_cos;
        int sx = 160 + x / (1024 - (z >> 8));
        struct projected item = {sx, z, i};
        unsigned j = i;
        while (j > 0 && projected[j - 1].depth > z) {
            projected[j] = projected[j - 1];
            --j;
        }
        projected[j] = item;
    }
    for (unsigned i = 0; i < 8; ++i) {
        struct projected p = projected[i];
        const struct art *a = &ctx->sprites[p.id];
        int divisor = 64 + ((-p.depth) >> 10) / 4;
        int w = (int)a->raw.width * 64 / divisor, h = (int)a->raw.height * 64 / divisor;
        sprite(ctx, a, p.x - w / 2, 125 - h / 2, w, h);
    }
    if (ctx->scene == WRF_SCENE_NAME) {
        text16(ctx, 40, 14, "enter your name");
        char visible[4];
        memcpy(visible, ctx->draft, sizeof(visible));
        if (ctx->ticks / 10 % 2)
            visible[ctx->name_slot] = ' ';
        text8(ctx, 148, 36, visible);
    } else {
        text16(ctx, 56, 14, "select driver");
    }
}

static void draw_prerace(struct selection_ctx *ctx)
{
    memcpy(ctx->frame, ctx->bg.raw.pixels, sizeof(ctx->frame));
    text16(ctx, ctx->caption_x, 40, course_info[ctx->course_index].caption);
    unsigned car = 1;
    if (ctx->bounce_position < 0 && -ctx->bounce_position >= ctx->bounce_peak / 5)
        car = 0;
    else if (ctx->bounce_position >= 0 && ctx->bounce_position >= ctx->bounce_peak / 6)
        car = 2;
    blit(ctx, &ctx->sprites[car], ctx->car_x - 45, ctx->car_y - 35);
    if (ctx->dust_tick < 16)
        blit(ctx, &ctx->sprites[3 + ctx->dust_tick / 4], ctx->dust_x - 10, 150);
}

static int render(struct selection_ctx *ctx, const wrf_host_v2 *host)
{
    if (ctx->scene == WRF_SCENE_CUP)
        draw_cup(ctx);
    else if (ctx->scene == WRF_SCENE_PRERACE)
        draw_prerace(ctx);
    else
        draw_drivers(ctx);
    int status = host->present_frame(host->context, ctx->frame, ctx->palette);
    if (!status && ctx->trace && ctx->scene == WRF_SCENE_PRERACE && !ctx->final_frame_reported &&
        ctx->car_x - 45 >= WIDTH && (ctx->dust_tick >= 16 || ctx->dust_x - 10 >= WIDTH)) {
        puts("native_prerace_final=1");
        fflush(stdout);
        ctx->final_frame_reported = true;
    }
    return status;
}

static int load_scene(struct selection_ctx *ctx, const wrf_host_v2 *host, wrf_state_v2 *state)
{
    if (!load_font(ctx, host, "assets/DATA/FON16X16.png", 16, 43, ctx->large_font))
        return 1;
    if (ctx->scene == WRF_SCENE_PRERACE) {
        static const char *const art[] = {
            "INTCAR", "INTCAR2", "INTCAR3", "INTSMK", "INTSMK2", "INTSMK3", "INTSMK4",
        };
        if (state->course < WRF_COURSE_SCOTLAND || state->course > WRF_COURSE_COUNT || !state->grid_ready)
            return 1;
        ctx->course_index = state->course - WRF_COURSE_SCOTLAND;
        if (!load_art(ctx, host, &ctx->bg, course_info[ctx->course_index].bg) ||
            ctx->bg.raw.width != WIDTH || ctx->bg.raw.height != HEIGHT)
            return 1;
        for (unsigned i = 0; i < 7; ++i)
            if (!load_art(ctx, host, &ctx->sprites[i], art[i]))
                return 1;
        uint8_t colors[768];
        memcpy(colors, ctx->sprites[0].raw.palette, sizeof(colors));
        memcpy(colors + 192 * 3, ctx->bg.raw.palette + 192 * 3, 32 * 3);
        set_palette(ctx, colors);
        ctx->car_x = -100;
        ctx->car_y = 100;
        ctx->bounce_peak = 0x90000;
        ctx->bounce_position = -ctx->bounce_peak;
        ctx->dust_tick = 16;
        ctx->caption_x = WIDTH;
        return host->set_track(host->context, 15, ctx->music_volume);
    }
    if (!load_art(ctx, host, &ctx->map, "MAP") ||
        !load_font(ctx, host, "assets/DATA/FONT8X82.png", 8, 99, ctx->small_font))
        return 1;
    set_palette(ctx, ctx->map.raw.palette);
    memset(ctx->palette + 0x2f1, 255, 3);
    if (ctx->scene == WRF_SCENE_CUP) {
        find_greys(ctx);
        static const uint8_t cyan[3] = {40, 235, 255};
        memcpy(ctx->palette + MARKER * 3, cyan, sizeof(cyan));
        if (!load_art(ctx, host, &ctx->bg, "CUPBCK"))
            return 1;
        for (unsigned i = 0; i < 4; ++i) {
            char name[16];
            snprintf(name, sizeof(name), "CUP%u", i + 1);
            if (!load_art(ctx, host, &ctx->sprites[i], name))
                return 1;
            for (unsigned phase = 0; phase < 2; ++phase) {
                snprintf(name, sizeof(name), "FLAG%u%c", i + 1, phase ? 'B' : 'A');
                if (!load_art(ctx, host, &ctx->flags[phase * 4 + i], name))
                    return 1;
            }
        }
        /* What was chosen before going back from the driver, or the stage to repeat after a race. */
        const unsigned chosen = state->course >= WRF_COURSE_SCOTLAND && state->course <= WRF_COURSE_COUNT
                                    ? state->course - WRF_COURSE_SCOTLAND : 0;
        ctx->cup = chosen / 4;
        ctx->stage = chosen % 4;
        ctx->pro_cheat = false;
        ctx->cheat_pos = 0;
        int status = host->set_track(host->context, 12, ctx->music_volume);
        return status ? status : play_effect(ctx, host, 3);
    }
    if (!load_art(ctx, host, &ctx->bg, "DRVBCK"))
        return 1;
    for (unsigned i = 0; i < 8; ++i)
        if (!load_art(ctx, host, &ctx->sprites[i], drivers[i]))
            return 1;
    if (ctx->scene == WRF_SCENE_DRIVER) {
        /* START clears the grid, so a player in it has raced or comes back from the name. */
        const wrf_grid_entry_v2 *player = &state->grid[WRF_RACER_COUNT - 1];
        ctx->driver = player->is_player ? player->driver % WRF_RACER_COUNT : 0;
        ctx->target_angle = ctx->angle = -(int)ctx->driver * 45;
        return play_effect(ctx, host, 4);
    }
    ctx->driver = state->grid[WRF_RACER_COUNT - 1].driver;
    if (ctx->driver >= WRF_RACER_COUNT)
        return 1;
    ctx->angle = ctx->target_angle = -(int)ctx->driver * 45;
    ctx->name_slot = ctx->letter = 0;
    memcpy(ctx->draft, "a--", 4);
    return 0;
}

static int32_t enter(const wrf_host_v2 *host, wrf_state_v2 *state, uint32_t id, void **instance)
{
    if (!instance || host->abi_version != WRF_SCENE_ABI_V3 || host->struct_size < sizeof(*host) ||
        !host->set_track || !host->play_effect || id < WRF_SCENE_CUP ||
        (id > WRF_SCENE_PRERACE && id != WRF_SCENE_HISORT && id != WRF_SCENE_GOV))
        return 1;
    *instance = NULL;
    struct selection_ctx *ctx = calloc(1, sizeof(*ctx));
    if (!ctx)
        return 1;
    ctx->scene = id;
    ctx->trace = getenv("WRF_TRACE") != NULL;
    uint8_t cfg[SETUP_SIZE];
    int status = setup_load(host, cfg);
    if (!status)
        status = setup_apply_effect_volume(host, cfg);
    if (status) {
        leave(ctx, host, state);
        return status;
    }
    ctx->music_volume = setup_music_volume(cfg);
    ctx->effects_enabled = setup_effects_enabled(cfg);
    ctx->old_wins = cfg[SETUP_CUP_UNLOCK];
    size_t size = read_file(ctx, host, WRF_PROFILE_PATH);
    ctx->staging[size < sizeof(ctx->staging) ? size : 0] = 0;
    profile_parse(&ctx->profile, (const char *)ctx->staging);
    status = (id == WRF_SCENE_HISORT || id == WRF_SCENE_GOV)
                 ? post_race_enter(ctx, host, state)
                 : load_scene(ctx, host, state);
    if (!status && id != WRF_SCENE_HISORT && id != WRF_SCENE_GOV)
        status = render(ctx, host);
    if (status) {
        leave(ctx, host, state);
        return status;
    }
    *instance = ctx;
    return 0;
}

size_t sel_read_file(struct selection_ctx *ctx, const wrf_host_v2 *host, const char *path)
{
    return read_file(ctx, host, path);
}
bool sel_load_art(struct selection_ctx *ctx, const wrf_host_v2 *host, struct art *dest, const char *name)
{
    return load_art(ctx, host, dest, name);
}
int sel_play_effect(const struct selection_ctx *ctx, const wrf_host_v2 *host, unsigned instrument)
{
    return play_effect(ctx, host, instrument);
}
void sel_set_palette(struct selection_ctx *ctx, const uint8_t *source)
{
    set_palette(ctx, source);
}
void sel_blit(struct selection_ctx *ctx, const struct art *a, int left, int top)
{
    blit(ctx, a, left, top);
}
void sel_text8(struct selection_ctx *ctx, int x, int y, const char *s)
{
    text8(ctx, x, y, s);
}
void sel_text16(struct selection_ctx *ctx, int x, int y, const char *s)
{
    text16(ctx, x, y, s);
}
void sel_stars(struct selection_ctx *ctx, int x, int y, unsigned count)
{
    stars(ctx, x, y, count);
}
void sel_tile_background(struct selection_ctx *ctx, bool reverse)
{
    tile_background(ctx, reverse);
}
void sel_reload(wrf_result_v2 *result, uint32_t next)
{
    result->action = WRF_RELOAD;
    result->next_scene = next;
}

static void reload(wrf_result_v2 *result, uint32_t next)
{
    *result = (wrf_result_v2){WRF_RELOAD, next};
}

static void lineup(const struct selection_ctx *ctx, wrf_state_v2 *state)
{
    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
        unsigned id = (ctx->driver + i + 1) % WRF_RACER_COUNT;
        state->grid[i] = (wrf_grid_entry_v2){id, id == ctx->driver, id == ctx->driver};
    }
}

static int key(struct selection_ctx *ctx, const wrf_host_v2 *host, wrf_state_v2 *state,
               wrf_result_v2 *result, wrf_key_event event)
{
    wrf_key code = event.key;
    if (code >= WRF_KEY_COUNT)
        return 0;
    bool pressed = event.pressed && !ctx->held[code];
    ctx->held[code] = event.pressed;
    if (!pressed || ctx->scene == WRF_SCENE_PRERACE)
        return 0;
    if (code == WRF_KEY_ESCAPE) {
        state->fade_in_menu = ctx->scene == WRF_SCENE_CUP;
        reload(result, ctx->scene == WRF_SCENE_CUP ? WRF_SCENE_START : ctx->scene - 1);
        return 0;
    }
    if (ctx->scene == WRF_SCENE_CUP) {
        static const wrf_key cheat_seq[9] = {
            WRF_KEY_R, WRF_KEY_F, WRF_KEY_T, WRF_KEY_O, WRF_KEY_S,
            WRF_KEY_C, WRF_KEY_A, WRF_KEY_N, WRF_KEY_A
        };
        if (code == cheat_seq[ctx->cheat_pos]) {
            if (++ctx->cheat_pos == 9) {
                ctx->pro_cheat = true;
                ctx->cheat_pos = 0;
                if (ctx->trace)
                    fprintf(stderr, "cup_pro_cheat=1\n");
                return play_effect(ctx, host, 6);
            }
            return 0;
        }
        ctx->cheat_pos = (code == cheat_seq[0]) ? 1 : 0;
    }
    if (ctx->scene == WRF_SCENE_CUP && (code == WRF_KEY_UP || code == WRF_KEY_DOWN)) {
        int direction = code == WRF_KEY_DOWN ? 1 : -1;
        ctx->stage = (unsigned)(((int)ctx->stage + direction + 4) % 4);
        return play_effect(ctx, host, 5);
    }
    if (code == WRF_KEY_LEFT || code == WRF_KEY_RIGHT) {
        int direction = code == WRF_KEY_RIGHT ? 1 : -1;
        if (ctx->scene == WRF_SCENE_CUP) {
            ctx->cup = (unsigned)(((int)ctx->cup + direction + 4) % 4);
            ctx->stage = 0;
        } else if (ctx->scene == WRF_SCENE_DRIVER) {
            if (ctx->angle != ctx->target_angle)
                return 0;
            ctx->target_angle = ctx->angle + direction * 45;
            ctx->driver = (ctx->driver - direction + 8) % 8;
        } else {
            unsigned last = (unsigned)strlen(profile_alphabet) - 1;
            if (direction > 0)
                ctx->letter = ctx->letter == last ? 0 : ctx->letter + 1;
            else
                ctx->letter = ctx->letter <= 1 ? last : ctx->letter - 1;
            ctx->draft[ctx->name_slot] = profile_alphabet[ctx->letter];
        }
        return play_effect(ctx, host, 5);
    }
    if (code != WRF_KEY_ENTER && code != WRF_KEY_SPACE)
        return 0;
    if (ctx->scene == WRF_SCENE_CUP) {
        unsigned idx = ctx->cup * 4 + ctx->stage;
        if (!can_play(ctx, ctx->cup, ctx->stage)) {
            if (ctx->trace)
                fprintf(stderr, "cup_locked course=%u\n", idx + 1);
            return play_effect(ctx, host, 7);
        }
        state->course = WRF_COURSE_SCOTLAND + idx;
        state->lap_limit = course_info[idx].lap_limit;
        state->grid_ready = 0;
        memset(&state->race_result, 0, sizeof(state->race_result));
        reload(result, WRF_SCENE_DRIVER);
    } else if (ctx->scene == WRF_SCENE_DRIVER) {
        if (ctx->angle != ctx->target_angle)
            return 0;
        lineup(ctx, state);
        if (ctx->profile.named) {
            memcpy(state->driver_name, ctx->profile.name, sizeof(state->driver_name));
            state->grid_ready = 1;
            reload(result, WRF_SCENE_PRERACE);
        } else {
            reload(result, WRF_SCENE_NAME);
        }
    } else if (++ctx->name_slot == 3) {
        memcpy(state->driver_name, ctx->draft, sizeof(state->driver_name));
        state->grid_ready = 1;
        ctx->profile.named = true;
        memcpy(ctx->profile.name, ctx->draft, sizeof(ctx->profile.name));
        int status = profile_save(&ctx->profile, host);
        if (status)
            return status;
        reload(result, WRF_SCENE_PRERACE);
    } else {
        ctx->letter = 0;
        ctx->draft[ctx->name_slot] = profile_alphabet[0];
    }
    return play_effect(ctx, host, 6);
}

static int bounce_height(int32_t pos)
{
    return (int)(((int64_t)pos * pos) >> 32);
}

static int animate(struct selection_ctx *ctx, const wrf_host_v2 *host, wrf_result_v2 *result)
{
    if (ctx->scene == WRF_SCENE_DRIVER) {
        int remaining = ctx->target_angle - ctx->angle;
        ctx->angle += remaining > 2 ? 2 : remaining < -2 ? -2 : remaining;
        if (ctx->target_angle == ctx->angle) {
            ctx->angle %= 360;
            ctx->target_angle = ctx->angle;
        }
    }
    if (ctx->scene != WRF_SCENE_PRERACE)
        return 0;
    int speed = (500 - ctx->car_x) / 48;
    ctx->car_x += speed > 4 ? 4 : speed;
    if (ctx->car_x >= 400) {
        reload(result, WRF_SCENE_ROAD);
        return 0;
    }
    ctx->bounce_position += 0x88b8;
    if (ctx->dust_tick < 16)
        ++ctx->dust_tick;
    if (ctx->bounce_position >= ctx->bounce_peak) {
        ctx->bounce_peak -= ctx->bounce_peak / 8;
        ctx->bounce_position = -ctx->bounce_peak;
        ctx->dust_x = ctx->car_x + 10;
        ctx->dust_tick = 0;
        if (ctx->bounce_peak >= 0x50000) {
            int status = play_effect(ctx, host, 7);
            if (status)
                return status;
        }
    }
    ctx->car_y = 160 - bounce_height(ctx->bounce_peak) + bounce_height(ctx->bounce_position);
    ctx->caption_x = ctx->caption_x > 12 ? ctx->caption_x - 4 : 8;
    return 0;
}

static int32_t update(void *instance, const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result)
{
    struct selection_ctx *ctx = instance;
    if (!ctx)
        return 1;
    *result = (wrf_result_v2){WRF_CONTINUE, 0};
    if (ctx->scene == WRF_SCENE_HISORT || ctx->scene == WRF_SCENE_GOV)
        return post_race_update(ctx, host, state, result);
    for (;;) {
        wrf_key_event event;
        int status = host->poll_key(host->context, &event);
        if (status)
            return status;
        if (event.key == WRF_KEY_NONE)
            break;
        status = key(ctx, host, state, result, event);
        if (status || result->action == WRF_RELOAD)
            return status;
    }
    ++ctx->ticks;
    int status = animate(ctx, host, result);
    if (status || result->action == WRF_RELOAD)
        return status;
    return render(ctx, host);
}

const wrf_scene_v3 *wrf_get_scene(void)
{
    static const wrf_scene_v3 descriptor = {WRF_SCENE_ABI_V3, sizeof(wrf_scene_v3), enter, update, leave};
    return &descriptor;
}
