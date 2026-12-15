/* Cup, driver, name and prerace scenes. */
#include "module_abi.h"
#include "scene_ids.h"
#include "indexed_png.h"
#include "front_font.h"
#include "simd_blit.h"

#include <math.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

enum {
    WIDTH = 320, HEIGHT = 200, MAX_RAW = 800 + WIDTH * HEIGHT,
};
struct art {
    struct indexed_png raw;
};
struct flag_site {
    int x, y, label_dx, label_dy;
    const char *name;
};

/* INTRO2 object 1 tables at 0x2cebd, 0x2d074 and 0x2d0f4. */
static const struct flag_site sites[4][4] = {
    {{129,65,36,26,"scotland"}, {99,131,-4,34,"rio"}, {136,74,16,30,"france"}, {74,78,-12,34,"new-york"}},
    {{247,83,-12,34,"tokyo"}, {45,83,-4,34,"utah"}, {129,65,-16,34,"scotland"}, {2,102,0,34,"hawaii"}},
    {{45,83,-4,34,"utah"}, {239,85,0,34,"kyoto"}, {2,102,0,34,"hawaii"}, {145,80,16,26,"italy"}},
    {{136,74,-12,34,"france"}, {239,85,12,34,"kyoto"}, {74,78,-32,34,"new-york"}, {200,86,-32,34,"himalayas"}},
};
static const char *const drivers[] = {
    "DEWEYDEL","KOSHIRO","HAMADA","AMBROISE","MATHIAS","CHUCKIE","ROSEMARY","BANNER",
};
static const char alphabet[] = "abcdefghijklmnopqrstuvwxyz 0123456789-.!?";
static struct art bg, map, sprites[8], flags[8];
static uint8_t frame[WIDTH * HEIGHT], palette[768], staging[MAX_RAW + 1];
static uint8_t small_font[99 * 8 * 8], large_font[43 * 16 * 16];
static uint32_t scene;
static unsigned cup, driver, name_slot, letter, ticks;
static char draft[4];
static int angle, target_angle, car_x, car_y, dust_x, dust_tick, caption_x;
static int32_t bounce_peak, bounce_position;
static uint64_t previous_tick;
static bool held[WRF_KEY_COUNT], other_cup_notice, trace, final_frame_reported;
static uint8_t music_volume;
static bool effects_enabled;

static uint64_t clock_tick(void)
{
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (uint64_t)t.tv_sec * 70 + (uint64_t)t.tv_nsec * 70 / 1000000000;
}

static size_t read_file(const wrf_host_v2 *host, const char *path)
{
    uint32_t used = 0;
    while (used < sizeof(staging)) {
        uint32_t count;
        if (host->read_resource(host->context, path, used, staging + used, sizeof(staging) - used, &count))
            return 0;
        if (count == 0)
            return used;
        used += count;
    }
    fprintf(stderr, "selection: oversized resource %s\n", path);
    return 0;
}

static bool load_art(const wrf_host_v2 *host, struct art *dest, const char *name)
{
    char path[64];
    snprintf(path, sizeof(path), "assets/GO/%s.png", name);
    size_t size = read_file(host, path);
    if (!size)
        return false;
    indexed_png_free(&dest->raw);
    if (!indexed_png_decode(staging, size, &dest->raw)) {
        fprintf(stderr, "selection: invalid indexed PNG %s\n", path);
        return false;
    }
    return true;
}

static int play_effect(const wrf_host_v2 *host, unsigned instrument)
{
    return effects_enabled ? host->play_effect(host->context, instrument) : 0;
}

static bool load_font(const wrf_host_v2 *host, const char *path, unsigned edge,
                      unsigned count, uint8_t *raster)
{
    size_t size = read_file(host, path);
    struct indexed_png png = {0};
    if (size && indexed_png_decode(staging, size, &png)) {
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

static void leave(const wrf_host_v2 *host, wrf_state_v2 *state)
{
    (void)host;
    (void)state;
    free_art(&bg);
    free_art(&map);
    for (unsigned i = 0; i < 8; ++i) {
        free_art(&sprites[i]);
        free_art(&flags[i]);
    }
}

static void set_palette(const uint8_t *source)
{
    for (unsigned i = 0; i < sizeof(palette); ++i)
        palette[i] = (source[i] & 0xfc) | (source[i] >> 6);
}

static void sprite(const struct art *a, int left, int top, int width, int height)
{
    for (int y = top < 0 ? -top : 0; y < height && top + y < HEIGHT; ++y) {
        const uint8_t *row = a->raw.pixels + (y * (int)a->raw.height / height) * a->raw.width;
        for (int x = left < 0 ? -left : 0; x < width && left + x < WIDTH; ++x) {
            uint8_t index = row[x * (int)a->raw.width / width];
            if (index)
                frame[(top + y) * WIDTH + left + x] = index;
        }
    }
}

static void blit(const struct art *a, int left, int top)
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
        uint8_t *dst = frame + (size_t)y * WIDTH + (size_t)x0;
        wrf_simd_blit_masked_u8(dst, src, span);
    }
}

static void text8(int x, int y, const char *s)
{
    front_text(frame, small_font, 8, 8, 99, x, y, s);
}

static void text16(int x, int y, const char *s)
{
    front_text(frame, large_font, 16, 16, 43, x, y, s);
}

static void tile_background(bool reverse)
{
    unsigned w = bg.raw.width, h = bg.raw.height;
    unsigned dx = ticks % w, dy = (ticks / 2) % h;
    if (reverse) {
        dx = w - dx;
        dy = h - dy;
    }
    for (unsigned y = 0; y < HEIGHT; ++y) {
        const uint8_t *row = bg.raw.pixels + ((dy + y) % h) * w;
        for (unsigned x = 0; x < WIDTH; ++x)
            frame[y * WIDTH + x] = row[(dx + x) % w];
    }
}

static void draw_cup(void)
{
    tile_background(false);
    blit(&map, 0, 0);
    blit(&sprites[cup], 222, 1);
    for (unsigned i = 0; i < 4; ++i) {
        const struct flag_site *p = &sites[cup][i];
        blit(&flags[(ticks / 8 % 2) * 4 + i], p->x, p->y);
        text8(p->x + p->label_dx, p->y + p->label_dy, p->name);
    }
    text16(40, 14, "select cup");
    if (other_cup_notice)
        text8(44, 184, "select rookie for scotland");
}

/* INTRO2 projects a carousel with radius 200, camera depth -200 and a
   1024-unit projection plane. Nearest sprite is the active driver. */
static void draw_drivers(void)
{
    struct projected { int x, depth; unsigned id; } projected[8];
    tile_background(true);
    for (unsigned i = 0; i < 8; ++i) {
        double a = (int)(i * 45) * (3.14159265358979323846 / 180);
        double turn = angle * (3.14159265358979323846 / 180);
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
        const struct art *a = &sprites[p.id];
        int divisor = 64 + ((-p.depth) >> 10) / 4;
        int w = (int)a->raw.width * 64 / divisor, h = (int)a->raw.height * 64 / divisor;
        sprite(a, p.x - w / 2, 125 - h / 2, w, h);
    }
    if (scene == WRF_SCENE_NAME) {
        text16(40, 14, "enter your name");
        char visible[4];
        memcpy(visible, draft, sizeof(visible));
        if (ticks / 10 % 2)
            visible[name_slot] = ' ';
        text8(148, 36, visible);
    } else {
        text16(56, 14, "select driver");
    }
}

static void draw_prerace(void)
{
    memcpy(frame, bg.raw.pixels, sizeof(frame));
    text16(caption_x, 40, "1.1 scotland");
    unsigned car = 1;
    if (bounce_position < 0 && -bounce_position >= bounce_peak / 5)
        car = 0;
    else if (bounce_position >= 0 && bounce_position >= bounce_peak / 6)
        car = 2;
    blit(&sprites[car], car_x - 45, car_y - 35);
    if (dust_tick < 16)
        blit(&sprites[3 + dust_tick / 4], dust_x - 10, 150);
}

static int render(const wrf_host_v2 *host)
{
    if (scene == WRF_SCENE_CUP)
        draw_cup();
    else if (scene == WRF_SCENE_PRERACE)
        draw_prerace();
    else
        draw_drivers();
    int status = host->present_frame(host->context, frame, palette);
    if (!status && trace && scene == WRF_SCENE_PRERACE && !final_frame_reported &&
        car_x - 45 >= WIDTH && (dust_tick >= 16 || dust_x - 10 >= WIDTH)) {
        puts("native_prerace_final=1");
        fflush(stdout);
        final_frame_reported = true;
    }
    return status;
}

static int load_scene(const wrf_host_v2 *host, wrf_state_v2 *state)
{
    if (!load_font(host, "assets/DATA/FON16X16.png", 16, 43, large_font))
        return 1;
    if (scene == WRF_SCENE_PRERACE) {
        static const char *const art[] = {
            "INTCAR", "INTCAR2", "INTCAR3", "INTSMK", "INTSMK2", "INTSMK3", "INTSMK4",
        };
        if (state->course != WRF_COURSE_SCOTLAND || !state->grid_ready ||
            !load_art(host, &bg, "INTENGL") || bg.raw.width != WIDTH || bg.raw.height != HEIGHT)
            return 1;
        for (unsigned i = 0; i < 7; ++i)
            if (!load_art(host, &sprites[i], art[i]))
                return 1;
        uint8_t colors[768];
        memcpy(colors, sprites[0].raw.palette, sizeof(colors));
        memcpy(colors + 192 * 3, bg.raw.palette + 192 * 3, 32 * 3);
        set_palette(colors);
        car_x = -100;
        car_y = 100;
        bounce_peak = 0x90000;
        bounce_position = -bounce_peak;
        dust_tick = 16;
        caption_x = WIDTH;
        return host->set_track(host->context, 15, music_volume);
    }
    if (!load_art(host, &map, "MAP") ||
        !load_font(host, "assets/DATA/FONT8X82.png", 8, 99, small_font))
        return 1;
    set_palette(map.raw.palette);
    memset(palette + 0x2f1, 255, 3);
    if (scene == WRF_SCENE_CUP) {
        if (!load_art(host, &bg, "CUPBCK"))
            return 1;
        for (unsigned i = 0; i < 4; ++i) {
            char name[16];
            snprintf(name, sizeof(name), "CUP%u", i + 1);
            if (!load_art(host, &sprites[i], name))
                return 1;
            for (unsigned phase = 0; phase < 2; ++phase) {
                snprintf(name, sizeof(name), "FLAG%u%c", i + 1, phase ? 'B' : 'A');
                if (!load_art(host, &flags[phase * 4 + i], name))
                    return 1;
            }
        }
        cup = 0;
        other_cup_notice = false;
        int status = host->set_track(host->context, 12, music_volume);
        return status ? status : play_effect(host, 3);
    }
    if (!load_art(host, &bg, "DRVBCK"))
        return 1;
    for (unsigned i = 0; i < 8; ++i)
        if (!load_art(host, &sprites[i], drivers[i]))
            return 1;
    if (scene == WRF_SCENE_DRIVER) {
        driver = 0;
        target_angle = angle = 0;
        return play_effect(host, 4);
    }
    driver = state->grid[WRF_RACER_COUNT - 1].driver;
    if (driver >= WRF_RACER_COUNT)
        return 1;
    angle = target_angle = -(int)driver * 45;
    name_slot = letter = 0;
    memcpy(draft, "a--", 4);
    return 0;
}

static int32_t enter(const wrf_host_v2 *host, wrf_state_v2 *state, uint32_t id)
{
    if (host->abi_version != WRF_SCENE_ABI_V2 || host->struct_size < sizeof(*host) ||
        !host->set_track || !host->play_effect || id < WRF_SCENE_CUP || id > WRF_SCENE_PRERACE)
        return 1;
    scene = id;
    trace = getenv("WRF_TRACE") != NULL;
    final_frame_reported = false;
    memset(held, 0, sizeof(held));
    previous_tick = clock_tick();
    ticks = 0;
    if (read_file(host, "data/SETUP/SETUP.CFG") != 68 || staging[0] != 11)
        return 1;
    music_volume = staging[10];
    effects_enabled = staging[1] && staging[11] && staging[12];
    int status = load_scene(host, state);
    if (!status)
        status = render(host);
    if (status)
        leave(host, state);
    return status;
}

static void reload(wrf_result_v2 *result, uint32_t next)
{
    *result = (wrf_result_v2){WRF_RELOAD, next};
}

static void lineup(wrf_state_v2 *state)
{
    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
        unsigned id = (driver + i + 1) % WRF_RACER_COUNT;
        state->grid[i] = (wrf_grid_entry_v2){id, id == driver, id == driver};
    }
}

static int key(const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result,
               wrf_key_event event)
{
    wrf_key code = event.key;
    bool pressed = event.pressed && !held[code];
    held[code] = event.pressed;
    if (!pressed || scene == WRF_SCENE_PRERACE)
        return 0;
    if (code == WRF_KEY_ESCAPE) {
        state->fade_in_menu = 1;
        reload(result, WRF_SCENE_START);
        return 0;
    }
    if (code == WRF_KEY_LEFT || code == WRF_KEY_RIGHT) {
        int direction = code == WRF_KEY_RIGHT ? 1 : -1;
        if (scene == WRF_SCENE_CUP) {
            cup = (cup + direction + 4) % 4;
            other_cup_notice = false;
        } else if (scene == WRF_SCENE_DRIVER) {
            if (angle != target_angle)
                return 0;
            target_angle = angle + direction * 45;
            driver = (driver - direction + 8) % 8;
        } else {
            unsigned last = sizeof(alphabet) - 2;
            if (direction > 0)
                letter = letter == last ? 0 : letter + 1;
            else
                letter = letter <= 1 ? last : letter - 1;
            draft[name_slot] = alphabet[letter];
        }
        return play_effect(host, 5);
    }
    if (code != WRF_KEY_ENTER && code != WRF_KEY_SPACE)
        return 0;
    if (scene == WRF_SCENE_CUP) {
        if (cup != 0) {
            other_cup_notice = true;
            return 0;
        }
        state->course = WRF_COURSE_SCOTLAND;
        state->credits = 1;
        state->lap_limit = 4;
        state->grid_ready = 0;
        reload(result, WRF_SCENE_DRIVER);
    } else if (scene == WRF_SCENE_DRIVER) {
        if (angle != target_angle)
            return 0;
        lineup(state);
        reload(result, WRF_SCENE_NAME);
    } else if (++name_slot == 3) {
        memcpy(state->driver_name, draft, sizeof(state->driver_name));
        state->grid_ready = 1;
        reload(result, WRF_SCENE_PRERACE);
    } else {
        letter = 0;
        draft[name_slot] = alphabet[0];
    }
    return play_effect(host, 6);
}

static int bounce_height(int32_t pos)
{
    return (int)(((int64_t)pos * pos) >> 32);
}

static int animate(const wrf_host_v2 *host, wrf_result_v2 *result)
{
    if (scene == WRF_SCENE_DRIVER) {
        int remaining = target_angle - angle;
        angle += remaining > 2 ? 2 : remaining < -2 ? -2 : remaining;
        if (target_angle == angle) {
            angle %= 360;
            target_angle = angle;
        }
    }
    if (scene != WRF_SCENE_PRERACE)
        return 0;
    int speed = (500 - car_x) / 48;
    car_x += speed > 4 ? 4 : speed;
    if (car_x >= 400) {
        reload(result, WRF_SCENE_ROAD);
        return 0;
    }
    bounce_position += 0x88b8;
    if (dust_tick < 16)
        ++dust_tick;
    if (bounce_position >= bounce_peak) {
        bounce_peak -= bounce_peak / 8;
        bounce_position = -bounce_peak;
        dust_x = car_x + 10;
        dust_tick = 0;
        if (bounce_peak >= 0x50000) {
            int status = play_effect(host, 7);
            if (status)
                return status;
        }
    }
    car_y = 160 - bounce_height(bounce_peak) + bounce_height(bounce_position);
    caption_x = caption_x > 12 ? caption_x - 4 : 8;
    return 0;
}

static int32_t update(const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result)
{
    *result = (wrf_result_v2){WRF_CONTINUE, 0};
    for (;;) {
        wrf_key_event event;
        int status = host->poll_key(host->context, &event);
        if (status)
            return status;
        if (event.key == WRF_KEY_NONE)
            break;
        status = key(host, state, result, event);
        if (status || result->action == WRF_RELOAD)
            return status;
    }
    uint64_t now = clock_tick();
    if (now == previous_tick) {
        const struct timespec delay = {.tv_nsec = 2000000};
        nanosleep(&delay, NULL);
        return 0;
    }
    /* Rejoin the foreground after a paused desktop without skipping the race intro. */
    unsigned delta = now - previous_tick < 8 ? (unsigned)(now - previous_tick) : 8;
    previous_tick = now;
    for (unsigned i = 0; i < delta; ++i) {
        ++ticks;
        int status = animate(host, result);
        if (status || result->action == WRF_RELOAD)
            return status;
    }
    return render(host);
}

const wrf_scene_v2 *wrf_get_scene(void)
{
    static const wrf_scene_v2 descriptor = {WRF_SCENE_ABI_V2, sizeof(wrf_scene_v2), enter, update, leave};
    return &descriptor;
}
