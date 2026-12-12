#include "indexed_media.h"
#include "module_abi.h"

#include <stdio.h>
#include <time.h>

static const char background_path[] = "wrf/START/BG_LOGO.RAW";

static int32_t enter(const wrf_host_v1 *host, wrf_state_v1 *state, uint32_t scene_id)
{
    (void)state;
    (void)scene_id;
    if (host->abi_version != WRF_SCENE_ABI_V1 || host->struct_size < sizeof(*host))
        return 1;

    /* One extra byte distinguishes a complete frame from an oversized RAW. */
    uint8_t raw[32 + WRF_PALETTE_BYTES + WRF_FRAME_WIDTH * WRF_FRAME_HEIGHT + 1];
    uint32_t used = 0;
    while (used < sizeof(raw)) {
        uint32_t count = 0;
        int32_t status = host->read_resource(host->context, background_path, used,
                                             raw + used, sizeof(raw) - used, &count);
        if (status != 0)
            return status;
        if (count == 0)
            break;
        used += count;
    }
    struct indexed_raw image;
    if (!indexed_raw_read(raw, used, &image) || image.width != WRF_FRAME_WIDTH ||
        image.height != WRF_FRAME_HEIGHT) {
        fprintf(stderr, "opening: %s must be a complete 320x200 indexed RAW\n", background_path);
        return 2;
    }

    /* START writes the upper six channel bits to the VGA DAC. Expand the same
       levels to the display host's full-range RGB palette. */
    uint8_t palette[WRF_PALETTE_BYTES];
    for (size_t i = 0; i < sizeof(palette); ++i) {
        uint8_t channel = image.palette[i];
        palette[i] = (channel & 0xfc) | (channel >> 6);
    }
    return host->present_frame(host->context, image.pixels, palette);
}

static int32_t update(const wrf_host_v1 *host, wrf_state_v1 *state, wrf_result_v1 *result)
{
    (void)state;
    for (;;) {
        uint8_t scan = 0;
        uint32_t has_key = 0;
        int32_t status = host->poll_key(host->context, &scan, &has_key);
        if (status != 0)
            return status;
        if (has_key == 0)
            break;
        if (scan == 1) { /* Set 1 Escape make. */
            result->action = WRF_FINISH;
            return 0;
        }
    }

    const struct timespec delay = { .tv_nsec = 10000000 };
    nanosleep(&delay, NULL);
    result->action = WRF_CONTINUE;
    return 0;
}

static void leave(const wrf_host_v1 *host, wrf_state_v1 *state)
{
    (void)host;
    (void)state;
}

const wrf_scene_v1 *wrf_get_scene(void)
{
    static const wrf_scene_v1 scene = {
        WRF_SCENE_ABI_V1, sizeof(wrf_scene_v1), enter, update, leave
    };
    return &scene;
}
