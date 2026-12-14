#define _POSIX_C_SOURCE 200809L
#include "front.h"
#include "front_font.h"
#include "scene_ids.h"
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

const wrf_host_v2 *front_host;
uint8_t front_frame[64000], front_palette[768], front_cfg[68];
uint8_t front_small[99 * 8 * 8], front_large[43 * 16 * 16];
static unsigned scene, tick, selection, skip_tick, record_tick;
static int boot_setup, menu_fade, previous_selection, trace;
static size_t record;
static uint8_t held[WRF_KEY_COUNT];
static struct indexed_png raw, logos[2];
static struct timespec start_clock;

uint32_t front_get32(const uint8_t *at)
{
    return (uint32_t)at[0] | (uint32_t)at[1] << 8 | (uint32_t)at[2] << 16 | (uint32_t)at[3] << 24;
}
void front_put32(uint8_t *at, uint32_t value)
{
    for (unsigned i = 0; i < 4; ++i)
        at[i] = (uint8_t)(value >> (i * 8));
}

int front_png(const char *path, struct indexed_png *image)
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
        int s = front_host->read_resource(front_host->context, path, used,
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

static int load_strip(const char *path, unsigned width, unsigned height, unsigned count, uint8_t *out)
{
    struct indexed_png strip = {0};
    int s = front_png(path, &strip);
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

static int fonts(void)
{
    if (load_strip("assets/DATA/FONT8X82.png", 8, 8, 99, front_small) ||
        load_strip("assets/DATA/FON16X16.png", 16, 16, 43, front_large))
        return 2;
    return 0;
}

void front_label(const char *text, int x, int y, int large)
{
    if (large)
        front_text(front_frame, front_large, 16, 16, 43, x, y, text);
    else
        front_text(front_frame, front_small, 8, 8, 99, x, y, text);
}

static int load_config(void)
{
    static const uint8_t defaults[68] = {
        11,0,32,2,7,1,34,86,0,64,255,4,100,72,80,75,77,28,54,
        [45]=4,[47]=8,[49]=1,[51]=2,[53]=16,[55]=32,[60]=2,
        [61]=3,[62]=1,[63]=1,[64]=1,[65]=1
    };
    memcpy(front_cfg, defaults, 68);
    uint32_t count = 0;
    int status = front_host->read_resource(front_host->context, "data/SETUP/SETUP.CFG",
                                           0, front_cfg, 68, &count);
    if (status == -2)
        return front_host->write_resource(front_host->context, "data/SETUP/SETUP.CFG", front_cfg, 68);
    if (status)
        return status;
    return front_cfg[0] == 11 ? 0 : 2;
}

static int enter(const wrf_host_v2 *host, wrf_state_v2 *state, uint32_t id)
{
    if (host->abi_version != WRF_SCENE_ABI_V2 || host->struct_size < sizeof(*host))
        return 2;
    front_host = host;
    scene = id;
    tick = selection = skip_tick = record_tick = 0;
    record = 0;
    previous_selection = -1;
    memset(held, 0, sizeof(held));
    trace = getenv("WRF_TRACE") != NULL;
    int status = load_config();
    if (status)
        return status;
    clock_gettime(CLOCK_MONOTONIC, &start_clock);
    switch (id) {
    case WRF_SCENE_SETUP:
        boot_setup = state->skip_setup;
        state->skip_setup = 0;
        if (boot_setup)
            return 0;
        status = fonts() || front_setup_open();
        if (status)
            front_setup_close();
        return status;
    case WRF_SCENE_FADE:
        status = front_png("assets/LOGO/LOGO0.png", &logos[0]) ||
                 front_png("assets/LOGO/LOGO1.png", &logos[1]);
        for (unsigned i = 0; !status && i < 2; ++i)
            if (logos[i].width != 320 || logos[i].height == 0 || logos[i].height > 200)
                status = 2;
        if (status) {
            indexed_png_free(&logos[0]);
            indexed_png_free(&logos[1]);
        }
        return status;
    case WRF_SCENE_SPLIT:
        status = front_png("assets/LOGO/SPLIT.png", &raw);
        if (!status && (raw.width != 320 || raw.height != 200))
            status = 2;
        if (status)
            indexed_png_free(&raw);
        return status;
    case WRF_SCENE_BIGI:
        status = front_bigi_open();
        if (status)
            front_bigi_close();
        return status;
    case WRF_SCENE_START:
        menu_fade = state->fade_in_menu;
        state->fade_in_menu = 0;
        status = host->set_track(host->context, 0, 0) || fonts() ||
                 front_png("assets/START/BG_LOGO.png", &raw);
        if (!status && (raw.width != 320 || raw.height != 200))
            status = 2;
        if (status)
            indexed_png_free(&raw);
        return status;
    case WRF_SCENE_HISCORE:
        status = fonts() || front_scores_open();
        if (status)
            front_scores_close();
        return status;
    default:
        return 2;
    }
}

static int input(wrf_key *key)
{
    *key = WRF_KEY_NONE;
    for (;;) {
        wrf_key_event event;
        int s = front_host->poll_key(front_host->context, &event);
        if (s || event.key == WRF_KEY_NONE)
            return s;
        int pressed = event.pressed && !held[event.key];
        held[event.key] = event.pressed;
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

static int show(unsigned shade)
{
    uint8_t rgb[768];
    for (unsigned i = 0; i < sizeof(rgb); ++i) {
        unsigned dac = front_palette[i] >> 2;
        dac = dac > shade ? dac - shade : 0;
        rgb[i] = (uint8_t)((dac << 2) | (dac >> 4));
    }
    return front_host->present_frame(front_host->context, front_frame, rgb);
}

static int fade_record(wrf_result_v2 *result, wrf_key key)
{
    if (record >= 2)
        return 2;
    const struct indexed_png *p = &logos[record];
    unsigned h = p->height;
    memset(front_frame, p->pixels[0], sizeof(front_frame));
    memcpy(front_frame + ((200 - h) / 2) * 320, p->pixels, (size_t)h * 320);
    unsigned age = tick - record_tick;
    unsigned intensity = age < 100 ? age : age < 170 ? 100 : age < 270 ? 270 - age : 0;
    for (unsigned i = 0; i < 768; ++i)
        front_palette[i] = p->palette[i] * intensity / 100;
    if (key == WRF_KEY_ESCAPE || key == WRF_KEY_ENTER || key == WRF_KEY_SPACE || age >= 270) {
        ++record;
        record_tick = tick + 1;
        if (record == 2)
            reload(result, WRF_SCENE_SPLIT);
    }
    return 0;
}

static int menu(wrf_key key, wrf_result_v2 *result, unsigned *shade)
{
    static const char *const labels[] = {"start", "setup", "high scores", "quit"};
    static const int x[] = {140,140,116,144}, y[] = {120,130,140,160};
    static const unsigned dest[] = {WRF_SCENE_CUP, WRF_SCENE_SETUP, WRF_SCENE_HISCORE};
    if (!skip_tick && (key == WRF_KEY_UP || key == WRF_KEY_DOWN)) {
        selection = (selection + (key == WRF_KEY_UP ? 3 : 1)) % 4;
        if (front_cfg[1] && front_cfg[11] && front_host->play_effect(front_host->context, 33))
            return 2;
    }
    if (!skip_tick && (key == WRF_KEY_ENTER || key == WRF_KEY_SPACE || key == WRF_KEY_ESCAPE)) {
        if (key == WRF_KEY_ESCAPE)
            selection = 3;
        else if (front_cfg[1] && front_cfg[11] && front_host->play_effect(front_host->context, 34))
            return 2;
        skip_tick = tick + 1;
    }
    memcpy(front_frame, raw.pixels, 64000);
    memcpy(front_palette, raw.palette, 768);
    for (unsigned i = 0; i < 4; ++i) {
        front_label(labels[i], x[i], y[i], 0);
        if (i == selection) {
            uint8_t *pixels = front_frame + 320 * y[i] + x[i];
            for (unsigned n = 0; n < 8 * 320; ++n)
                if (pixels[n] == 0xfb)
                    pixels[n] = 0xeb;
        }
    }
    front_label("(c) team17 software ltd 1996", 48, 190, 0);
    if (menu_fade && tick < 16)
        *shade = 63 - tick * 4;
    if (skip_tick && tick + 1 >= skip_tick + 10) {
        *shade = (tick + 1 - skip_tick - 10) * 4;
        if (*shade >= 63) {
            if (selection == 3)
                result->action = WRF_FINISH;
            else
                reload(result, dest[selection]);
        }
    }
    return 0;
}

static int32_t update(const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result)
{
    (void)host;
    wrf_key key;
    int done = 0;
    int status = input(&key);
    unsigned shade = 0;
    result->action = WRF_CONTINUE;
    if (status)
        return status;
    switch (scene) {
    case WRF_SCENE_SETUP:
        if (boot_setup) {
            reload(result, WRF_SCENE_FADE);
            return 0;
        }
        status = front_setup_tick(key, tick, &done);
        if (done) {
            state->fade_in_menu = 1;
            reload(result, WRF_SCENE_START);
        }
        break;
    case WRF_SCENE_FADE:
        status = fade_record(result, key);
        break;
    case WRF_SCENE_SPLIT:
        memcpy(front_frame, raw.pixels, 64000);
        memcpy(front_palette, raw.palette, 768);
        shade = tick < 63 ? 63 - tick : 0;
        if (!skip_tick && (tick >= 210 || key != WRF_KEY_NONE))
            skip_tick = tick + 1;
        if (skip_tick) {
            shade += tick + 1 - skip_tick;
            if (shade >= 63)
                reload(result, WRF_SCENE_BIGI);
        }
        break;
    case WRF_SCENE_BIGI:
        front_bigi_frame(tick, &shade, &done);
        if (key != WRF_KEY_NONE || done) {
            state->fade_in_menu = key != WRF_KEY_NONE;
            reload(result, WRF_SCENE_START);
        }
        break;
    case WRF_SCENE_START:
        status = menu(key, result, &shade);
        break;
    case WRF_SCENE_HISCORE:
        status = front_scores_tick(tick, key, &done, &shade);
        if (done) {
            state->fade_in_menu = 1;
            reload(result, WRF_SCENE_START);
        }
        break;
    }
    if (!status)
        status = show(shade);
    if (status)
        return status;
    if (trace && scene == WRF_SCENE_START && !shade && (int)selection != previous_selection) {
        printf("native_start_selection=%u\n", selection);
        fflush(stdout);
        previous_selection = (int)selection;
    }
    if (trace && scene == WRF_SCENE_HISCORE && tick == 16) {
        puts("native_scores_table=1");
        fflush(stdout);
    }
    ++tick;
    struct timespec next = start_clock;
    next.tv_sec += tick / 70;
    next.tv_nsec += (long)(tick % 70) * 1000000000L / 70;
    if (next.tv_nsec >= 1000000000L) {
        ++next.tv_sec;
        next.tv_nsec -= 1000000000L;
    }
    while (clock_nanosleep(CLOCK_MONOTONIC, TIMER_ABSTIME, &next, NULL) == EINTR) {}
    return 0;
}

static void leave(const wrf_host_v2 *host, wrf_state_v2 *state)
{
    (void)state;
    if (scene == WRF_SCENE_BIGI || scene == WRF_SCENE_HISCORE)
        host->set_track(host->context, 0, 0);
    if (scene == WRF_SCENE_BIGI)
        front_bigi_close();
    if (scene == WRF_SCENE_HISCORE)
        front_scores_close();
    if (scene == WRF_SCENE_SETUP)
        front_setup_close();
    indexed_png_free(&logos[0]);
    indexed_png_free(&logos[1]);
    indexed_png_free(&raw);
    front_host = NULL;
}

const wrf_scene_v2 *wrf_get_scene(void)
{
    static const wrf_scene_v2 api = {WRF_SCENE_ABI_V2, sizeof(wrf_scene_v2), enter, update, leave};
    return &api;
}
