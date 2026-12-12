/* Native INTRO2 and BOINK scenes, using the 219-byte RALLY race handoff. */
#include "module_abi.h"
#include "scene_ids.h"
#include "indexed_media.h"
#include "front_font.h"

#include <math.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

enum {
    WIDTH = 320, HEIGHT = 200, MAX_RAW = 800 + WIDTH * HEIGHT,
    NAME = 0xc0, CUP_LENGTH = 0xc3, COURSE = 0xc7, RESULT = 0xcb,
    MARKER = 0xd3, DRIVER_RECORD = 24, DRIVER_COUNT = 8,
};
struct art {
    uint8_t *data;
    struct indexed_raw raw;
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
static bool held[128], other_cup_notice, trace, final_frame_reported;
static uint8_t music_volume;
static bool effects_enabled;

static uint32_t read32(const uint8_t *p)
{
    return (uint32_t)p[0] | (uint32_t)p[1] << 8 | (uint32_t)p[2] << 16 | (uint32_t)p[3] << 24;
}

static void write32(uint8_t *p, uint32_t value)
{
    for (unsigned i = 0; i < 4; ++i)
        p[i] = (uint8_t)(value >> (i * 8));
}

static uint64_t clock_tick(void)
{
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (uint64_t)t.tv_sec * 70 + (uint64_t)t.tv_nsec * 70 / 1000000000;
}

static size_t read_file(const wrf_host_v1 *host, const char *path)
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

static bool load_art(const wrf_host_v1 *host, struct art *dest, const char *name)
{
    char path[64];
    snprintf(path, sizeof(path), "wrf/GO/%s.RAW", name);
    size_t size = read_file(host, path);
    if (!size)
        return false;
    dest->data = malloc(size);
    if (!dest->data)
        return false;
    memcpy(dest->data, staging, size);
    if (!indexed_raw_read(dest->data, size, &dest->raw)) {
        fprintf(stderr, "selection: invalid indexed image %s\n", path);
        return false;
    }
    return true;
}

static int play_effect(const wrf_host_v1 *host, unsigned instrument)
{
    return effects_enabled ? host->play_effect(host->context, instrument) : 0;
}

static bool load_font(const wrf_host_v1 *host, const char *path, unsigned edge,
                      unsigned count, uint8_t *raster)
{
    size_t size = read_file(host, path);
    if (size && front_font_decode(staging, size, raster, edge, edge, count))
        return true;
    fprintf(stderr, "selection: invalid game font %s\n", path);
    return false;
}

static void free_art(struct art *art)
{
    free(art->data);
    *art = (struct art){0};
}

static void leave(const wrf_host_v1 *host, wrf_state_v1 *state)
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
    sprite(a, left, top, (int)a->raw.width, (int)a->raw.height);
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

static int render(const wrf_host_v1 *host)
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

static int load_scene(const wrf_host_v1 *host, wrf_state_v1 *state)
{
    if (!load_font(host, "wrf/DATA/FON16X16.COD", 16, 43, large_font))
        return 1;
    if (scene == WRF_SCENE_PRERACE) {
        static const char *const art[] = {
            "INTCAR", "INTCAR2", "INTCAR3", "INTSMK", "INTSMK2", "INTSMK3", "INTSMK4",
        };
        if (read32(state->bytes + COURSE) != UINT32_MAX ||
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
        !load_font(host, "wrf/DATA/FONT8X82.COD", 8, 99, small_font))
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
    driver = read32(state->bytes + 7 * DRIVER_RECORD);
    if (driver >= DRIVER_COUNT)
        return 1;
    angle = target_angle = -(int)driver * 45;
    name_slot = letter = 0;
    memcpy(draft, "a--", 4);
    return 0;
}

static int32_t enter(const wrf_host_v1 *host, wrf_state_v1 *state, uint32_t id)
{
    if (host->abi_version != WRF_SCENE_ABI_V1 || host->struct_size < sizeof(*host) ||
        !host->set_track || !host->play_effect || id < WRF_SCENE_CUP || id > WRF_SCENE_PRERACE)
        return 1;
    scene = id;
    trace = getenv("WRF_TRACE") != NULL;
    final_frame_reported = false;
    memset(held, 0, sizeof(held));
    previous_tick = clock_tick();
    ticks = 0;
    if (read_file(host, "WorldRal/SETUP/SETUP.CFG") != 68 || staging[0] != 11)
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

static void reload(wrf_result_v1 *result, uint32_t next)
{
    *result = (wrf_result_v1){WRF_RELOAD, next};
}

/* Keep both reserved words in each 24-byte racer record from the caller. */
static void lineup(wrf_state_v1 *state)
{
    for (unsigned i = 0; i < 8; ++i) {
        uint8_t *racer = state->bytes + i * DRIVER_RECORD;
        unsigned id = (driver + i + 1) % DRIVER_COUNT;
        write32(racer, id);
        write32(racer + 4, id == driver ? 3 : 0);
        write32(racer + 8, 0);
        write32(racer + 16, 0);
    }
    write32(state->bytes + RESULT, 0);
    write32(state->bytes + MARKER, 0x12345678);
}

static int key(const wrf_host_v1 *host, wrf_state_v1 *state, wrf_result_v1 *result,
               uint8_t scan)
{
    if (scan == 0xe0)
        return 0;
    unsigned code = scan & 0x7f;
    bool down = !(scan & 0x80);
    bool pressed = down && !held[code];
    held[code] = down;
    if (!pressed || scene == WRF_SCENE_PRERACE)
        return 0;
    if (code == 1) {
        write32(state->bytes + RESULT, 1);
        reload(result, WRF_SCENE_START);
        return 0;
    }
    if (code == 0x4b || code == 0x4d) {
        int direction = code == 0x4d ? 1 : -1;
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
    if (code != 0x1c && code != 0x39)
        return 0;
    if (scene == WRF_SCENE_CUP) {
        if (cup != 0) {
            other_cup_notice = true;
            return 0;
        }
        write32(state->bytes + CUP_LENGTH, ~1u);
        write32(state->bytes + COURSE, UINT32_MAX);
        reload(result, WRF_SCENE_DRIVER);
    } else if (scene == WRF_SCENE_DRIVER) {
        if (angle != target_angle)
            return 0;
        lineup(state);
        reload(result, WRF_SCENE_NAME);
    } else if (++name_slot == 3) {
        memcpy(state->bytes + NAME, draft, 3);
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

static int animate(const wrf_host_v1 *host, wrf_result_v1 *result)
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

static int32_t update(const wrf_host_v1 *host, wrf_state_v1 *state, wrf_result_v1 *result)
{
    *result = (wrf_result_v1){WRF_CONTINUE, 0};
    for (;;) {
        uint32_t has_key;
        uint8_t scan;
        int status = host->poll_key(host->context, &scan, &has_key);
        if (status)
            return status;
        if (!has_key)
            break;
        status = key(host, state, result, scan);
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

const wrf_scene_v1 *wrf_get_scene(void)
{
    static const wrf_scene_v1 descriptor = {WRF_SCENE_ABI_V1, sizeof(wrf_scene_v1), enter, update, leave};
    return &descriptor;
}
