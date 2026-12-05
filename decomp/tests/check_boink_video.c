/* Compare the C draw routine with each completed reference BOINK blit. */
#include <ctype.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>

#define WRF_DOS_LE_H
static int dos_call(unsigned ax, unsigned bx, unsigned cx, const void *dx);
#include "boink_video.c"

enum { RETRACE_TICKS = 17045, RETRACE_MARGIN = 192 };

static const char *asset_root;
static FILE *asset;
static unsigned bounces;

static int dos_call(unsigned ax, unsigned bx, unsigned cx, const void *dx)
{
    (void)bx;
    if (ax == 0x3d00) {
        char path[512];
        char relative[128];
        unsigned i;
        const char *dos_path = dx;
        for (i = 0; *dos_path && i < sizeof(relative) - 1; ++i, ++dos_path)
            relative[i] = *dos_path == '\\' ? '/' : (char)toupper((unsigned char)*dos_path);
        relative[i] = 0;
        if (snprintf(path, sizeof(path), "%s/%s", asset_root, relative) >= (int)sizeof(path))
            return -1;
        asset = fopen(path, "rb");
        return asset ? 1 : -1;
    }
    if (ax == 0x3f00)
        return (int)fread((void *)dx, 1, cx, asset);
    return fclose(asset);
}

void boink_audio_bounce(void)
{
    ++bounces;
}

static uint32_t fnv(const uint8_t *data, unsigned count)
{
    uint32_t hash = 2166136261u;
    for (unsigned i = 0; i < count; ++i) {
        hash ^= data[i];
        hash *= 16777619u;
    }
    return hash;
}

int main(int argc, char **argv)
{
    if (argc != 3) {
        fprintf(stderr, "Usage: %s WRF_ASSETS ORIGINAL_FRAME_TRACE\n", argv[0]);
        return 2;
    }
    asset_root = argv[1];
    for (unsigned cup = 0; cup < 4; ++cup)
        for (unsigned track = 0; track < 4; ++track)
            if (!boink_video_load(~(cup << 8 | track))) {
                fprintf(stderr, "Could not load cup %u track %u\n", cup, track);
                return 1;
            }
    if (boink_video_load(~4u) || boink_video_load(0) || !boink_video_load(0xffffffff))
        return 1;
    begin_motion();

    uint8_t dac[INDEXED_PALETTE_BYTES];
    for (unsigned i = 0; i < sizeof(dac); ++i)
        dac[i] = palette_component(i);
    const uint32_t palette_hash = fnv(dac, sizeof(dac));

    FILE *trace = fopen(argv[2], "r");
    if (!trace) {
        perror(argv[2]);
        return 1;
    }
    char line[1024];
    unsigned frames = 0, matched = 0, actors_matched = 0, palettes_matched = 0, timing_matched = 0;
    unsigned elapsed = 1;
    bool finished = false;
    while (fgets(line, sizeof(line), trace)) {
        unsigned tick, ticks, hash, palette;
        int x, y, smoke_x, smoke_y, title_x;
        if (sscanf(line, "boink_lab_frame=site=3dbcf tick=%u samples=%*u timer_irqs=%*u dt=%u min_dt=%*u "
                         "car_x=%d car_y=%d smoke_x=%d smoke_y=%d title_x=%d pixels=%x palette=%x",
                         &tick, &ticks, &x, &y, &smoke_x, &smoke_y, &title_x, &hash, &palette) != 9)
            continue;
        uint32_t candidate = fnv(frame, sizeof(frame));
        int expected_smoke_y = motion.old_dust_x == -1 ? -1 : TRACK_Y;
        bool actors = x == motion.car_x && y == motion.car_y && smoke_x == motion.old_dust_x
            && title_x == motion.caption_x && smoke_y == expected_smoke_y;
        matched += candidate == hash;
        actors_matched += actors;
        palettes_matched += palette_hash == palette;
        timing_matched += elapsed == ticks;
        if (!actors || candidate != hash || palette_hash != palette || elapsed != ticks) {
            fprintf(stderr, "Frame %u tick=%u delta=%u/%u pixels=%08x/%08x DAC=%08x/%08x "
                            "car=(%d,%d)/(%d,%d) smoke=%d/%d title=%d/%d\n",
                    frames, tick, elapsed, ticks, candidate, hash, palette_hash, palette, motion.car_x,
                    motion.car_y, x, y, motion.old_dust_x, smoke_x, motion.caption_x, title_x);
        }
        if (finished)
            return 1;
        finished = draw_next_frame(elapsed);
        elapsed = (boink_video_frame_cost() + RETRACE_MARGIN + RETRACE_TICKS - 1) / RETRACE_TICKS;
        ++frames;
    }
    fclose(trace);
    printf("frames=%u pixel_matches=%u motion_matches=%u palette_matches=%u delta_matches=%u "
           "end_car=%d,%d bounces=%u\n", frames, matched, actors_matched, palettes_matched,
           timing_matched, motion.car_x, motion.car_y, bounces);
    return matched == frames && actors_matched == frames && palettes_matched == frames
        && timing_matched == frames && finished && bounces == 4 ? 0 : 1;
}
