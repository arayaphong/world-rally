#define _POSIX_C_SOURCE 200809L
#include "front.h"
#include "front_font.h"
#include "scene_ids.h"
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

const wrf_host_v1 *front_host;
uint8_t front_frame[64000], front_palette[768], front_cfg[68];
uint8_t front_small[99 * 8 * 8], front_large[43 * 16 * 16];
static unsigned scene, tick, selection, skip_tick, record_tick;
static int boot_setup, previous_selection, trace;
static size_t record;
static uint8_t held[128], logos[63304], raw_file[64800];
static struct indexed_raw raw;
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

int front_read(const char *path, void *out, unsigned size)
{
    uint32_t count = 0;
    int s = front_host->read_resource(front_host->context, path, 0, out, size, &count);
    if (s)
        return s;
    if (count == size) {
        uint8_t tail;
        s = front_host->read_resource(front_host->context, path, size, &tail, 1, &count);
        if (s || count == 0)
            return s;
    }
    fprintf(stderr, "front: wrong resource size for %s, expected %u\n", path, size);
    return 2;
}

int front_raw(const char *path, uint8_t *storage, unsigned size, struct indexed_raw *image)
{
    int s = front_read(path, storage, size);
    if (s)
        return s;
    return indexed_raw_read(storage, size, image) ? 0 : 2;
}

static int fonts(void)
{
    uint8_t cod[13748];
    if (front_read("wrf/DATA/FONT8X82.COD", cod, 9711) ||
        !front_font_decode(cod, 9711, front_small, 8, 8, 99) ||
        front_read("wrf/DATA/FON16X16.COD", cod, sizeof(cod)) ||
        !front_font_decode(cod, sizeof(cod), front_large, 16, 16, 43))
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
    int status = front_host->read_resource(front_host->context, "WorldRal/SETUP/SETUP.CFG",
                                           0, front_cfg, 68, &count);
    if (status == -2)
        return front_host->write_resource(front_host->context, "WorldRal/SETUP/SETUP.CFG", front_cfg, 68);
    if (status)
        return status;
    return front_cfg[0] == 11 ? 0 : 2;
}

static int enter(const wrf_host_v1 *host, wrf_state_v1 *state, uint32_t id)
{
    if (host->abi_version != WRF_SCENE_ABI_V1 || host->struct_size < sizeof(*host))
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
        boot_setup = state->bytes[0xcb] == 1;
        if (boot_setup)
            return 0;
        return fonts() || front_setup_open();
    case WRF_SCENE_FADE:
        return front_read("WorldRal/LOGO/LOGO.DAT", logos, sizeof(logos));
    case WRF_SCENE_SPLIT:
        return front_raw("wrf/LOGO/SPLIT.RAW", raw_file, sizeof(raw_file), &raw);
    case WRF_SCENE_BIGI:
        status = front_bigi_open();
        if (status)
            front_bigi_close();
        return status;
    case WRF_SCENE_START:
        return host->set_track(host->context, 0, 0) || fonts() ||
               front_raw("wrf/START/BG_LOGO.RAW", raw_file, sizeof(raw_file), &raw);
    case WRF_SCENE_HISCORE:
        return fonts() || front_scores_open();
    default:
        return 2;
    }
}

static int input(int *key)
{
    *key = -1;
    for (;;) {
        uint8_t scan = 0;
        uint32_t available = 0;
        int s = front_host->poll_key(front_host->context, &scan, &available);
        if (s || !available)
            return s;
        if (scan == 0xe0 || scan == 0xe1)
            continue;
        unsigned code = scan & 127;
        if (scan & 128) {
            held[code] = 0;
        } else if (!held[code]) {
            held[code] = 1;
            *key = (int)code;
            return 0;
        }
    }
}

static void reload(wrf_result_v1 *result, unsigned next)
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

static int fade_record(wrf_state_v1 *state, wrf_result_v1 *result, int key)
{
    if (sizeof(logos) - record < 772 || logos[record] != 64 || logos[record + 1] != 1)
        return 2;
    unsigned h = logos[record + 2] | (unsigned)logos[record + 3] << 8;
    size_t size = 772 + 320 * h;
    if (!h || h > 200 || sizeof(logos) - record < size)
        return 2;
    const uint8_t *p = logos + record;
    memset(front_frame, p[772], sizeof(front_frame));
    memcpy(front_frame + ((200 - h) / 2) * 320, p + 772, h * 320);
    unsigned age = tick - record_tick;
    unsigned intensity = age < 100 ? age : age < 170 ? 100 : age < 270 ? 270 - age : 0;
    for (unsigned i = 0; i < 768; ++i)
        front_palette[i] = p[4 + i] * intensity / 100;
    if (key == 1 || key == 28 || key == 57 || age >= 270) {
        record += size;
        record_tick = tick + 1;
        if (record == sizeof(logos)) {
            front_put32(state->bytes + 0xcb, 0);
            reload(result, WRF_SCENE_SPLIT);
        }
    }
    return 0;
}

static int menu(int key, wrf_state_v1 *state, wrf_result_v1 *result, unsigned *shade)
{
    static const char *const labels[] = {"start", "setup", "high scores", "quit"};
    static const int x[] = {140,140,116,144}, y[] = {120,130,140,160};
    static const unsigned dest[] = {WRF_SCENE_CUP, WRF_SCENE_SETUP, WRF_SCENE_HISCORE};
    static const uint32_t stages[] = {3,2,12,UINT32_MAX};
    if (!skip_tick && (key == 72 || key == 80)) {
        selection = (selection + (key == 72 ? 3 : 1)) % 4;
        if (front_cfg[1] && front_cfg[11] && front_host->play_effect(front_host->context, 33))
            return 2;
    }
    if (!skip_tick && (key == 28 || key == 57 || key == 1)) {
        if (key == 1)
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
    if (front_get32(state->bytes + 0xcb) && tick < 16)
        *shade = 63 - tick * 4;
    if (skip_tick && tick + 1 >= skip_tick + 10) {
        *shade = (tick + 1 - skip_tick - 10) * 4;
        if (*shade >= 63) {
            front_put32(state->bytes + 0xcf, UINT32_MAX - 1);
            front_put32(state->bytes + 0xcb, stages[selection]);
            if (selection == 3)
                result->action = WRF_FINISH;
            else
                reload(result, dest[selection]);
        }
    }
    return 0;
}

static int32_t update(const wrf_host_v1 *host, wrf_state_v1 *state, wrf_result_v1 *result)
{
    (void)host;
    int key, done = 0;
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
            front_put32(state->bytes + 0xcb, 1);
            reload(result, WRF_SCENE_START);
        }
        break;
    case WRF_SCENE_FADE:
        status = fade_record(state, result, key);
        break;
    case WRF_SCENE_SPLIT:
        memcpy(front_frame, raw.pixels, 64000);
        memcpy(front_palette, raw.palette, 768);
        shade = tick < 63 ? 63 - tick : 0;
        if (!skip_tick && (tick >= 210 || key > 0))
            skip_tick = tick + 1;
        if (skip_tick) {
            shade += tick + 1 - skip_tick;
            if (shade >= 63)
                reload(result, WRF_SCENE_BIGI);
        }
        break;
    case WRF_SCENE_BIGI:
        front_bigi_frame(tick, &shade, &done);
        if (key > 0 || done) {
            front_put32(state->bytes + 0xcb, key > 0);
            reload(result, WRF_SCENE_START);
        }
        break;
    case WRF_SCENE_START:
        status = menu(key, state, result, &shade);
        break;
    case WRF_SCENE_HISCORE:
        status = front_scores_tick(tick, key, &done, &shade);
        if (done)
            reload(result, WRF_SCENE_START);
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

static void leave(const wrf_host_v1 *host, wrf_state_v1 *state)
{
    (void)state;
    if (scene == WRF_SCENE_BIGI || scene == WRF_SCENE_HISCORE)
        host->set_track(host->context, 0, 0);
    if (scene == WRF_SCENE_BIGI)
        front_bigi_close();
    front_host = NULL;
}

const wrf_scene_v1 *wrf_get_scene(void)
{
    static const wrf_scene_v1 api = {WRF_SCENE_ABI_V1, sizeof(wrf_scene_v1), enter, update, leave};
    return &api;
}
