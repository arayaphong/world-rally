#define _POSIX_C_SOURCE 199309L
#include "module_abi.h"
#include <time.h>

static const wrf_key_event keys[] = {
    {WRF_KEY_DOWN, 1}, {WRF_KEY_DOWN, 0},
    {WRF_KEY_UP, 1}, {WRF_KEY_UP, 0},
    {WRF_KEY_ESCAPE, 1}, {WRF_KEY_ESCAPE, 0},
};
static unsigned received;

static int32_t enter(const wrf_host_v2 *host, wrf_state_v2 *state, uint32_t scene)
{
    static uint8_t pixels[WRF_FRAME_HEIGHT][WRF_FRAME_WIDTH];
    uint8_t palette[256][3];
    (void)state;
    if (scene != 0)
        return 1;
    for (unsigned i = 0; i < 256; ++i) {
        palette[i][0] = i;
        palette[i][1] = 255 - i;
        palette[i][2] = i * 3u;
    }
    for (unsigned y = 0; y < WRF_FRAME_HEIGHT; ++y)
        for (unsigned x = 0; x < WRF_FRAME_WIDTH; ++x)
            pixels[y][x] = (y / 25u) * 32u + x / 10u;
    return host->present_frame(host->context, &pixels[0][0], &palette[0][0]);
}

static int32_t update(const wrf_host_v2 *host, wrf_state_v2 *state, wrf_result_v2 *result)
{
    wrf_key_event event;
    (void)state;
    result->action = WRF_CONTINUE;
    int32_t status = host->poll_key(host->context, &event);
    if (status)
        return status;
    if (event.key == WRF_KEY_NONE) {
        const struct timespec pause = {0, 1000000};
        nanosleep(&pause, 0);
        return 0;
    }
    wrf_key_event expected = keys[received++];
    if (event.key != expected.key || event.pressed != expected.pressed)
        return 2;
    if (received == sizeof(keys) / sizeof(*keys)) {
        uint8_t pcm[2048];
        for (unsigned i = 0; i < sizeof(pcm); ++i)
            pcm[i] = i * 37u + 19u;
        result->action = WRF_FINISH;
        return host->submit_pcm(host->context, 22222, pcm, sizeof(pcm));
    }
    return 0;
}

static void leave(const wrf_host_v2 *host, wrf_state_v2 *state)
{
    (void)host;
    (void)state;
}

const wrf_scene_v2 *wrf_get_scene(void)
{
    static const wrf_scene_v2 api = {WRF_SCENE_ABI_V2, sizeof(wrf_scene_v2), enter, update, leave};
    return &api;
}
