/* BOINK DOS entry, scene dispatch and the shared state returned to RALLY. */
#include <stdbool.h>
#include <stdint.h>

#include "boink_audio.h"
#include "boink_timer.h"
#include "boink_video.h"
#include "dos_le.h"
#include "rally_runtime.h"

enum {
    DOS_CONFIG_BYTES = 68,
    CONFIG_MAGIC = 0x0b,
    CONFIG_MINIMUM_TICKS = 65,
    VGA_HANDOFF = 0xafa00,
    CIRCUIT_OFFSET = 0xc7
};

static uint8_t settings[DOS_CONFIG_BYTES];
static uint8_t handoff[RALLY_SHARED_SIZE];
static char roots[513];

static int read_file(const char *path, void *destination, unsigned count)
{
    int file = dos_call(0x3d00, 0, 0, path);
    if (file < 0)
        return file;
    int size = dos_call(0x3f00, file, count, destination);
    dos_call(0x3e00, file, 0, 0);
    return size;
}

static bool use_resource_directory(void)
{
    int size = read_file("roots.dir", roots, sizeof(roots) - 1);
    if (size <= 0)
        return false;
    roots[size] = 0;
    char *line = roots;
    while (*line && *line != '\r')
        ++line;
    if (*line != '\r' || line + 2 >= roots + size || line[1] != '\n')
        return false;
    char *path = line + 2;
    line = path;
    while (*line && *line != '\r')
        ++line;
    *line = 0;
    if (!*path)
        return false;
    if (path[1] == ':') {
        unsigned drive = ((uint8_t)path[0] & ~0x20u) - 'A';
        if (drive >= 26)
            return false;
        dos_call(0x0e00, 0, 0, (const void *)(uintptr_t)drive);
    }
    return dos_call(0x3b00, 0, 0, path) >= 0;
}

static void copy_handoff(uintptr_t destination, uintptr_t source)
{
    unsigned bytes = sizeof(handoff);
    __asm__ volatile ("push %%es; push %%ds; pop %%es; rep movsb; pop %%es"
                      : "+D"(destination), "+S"(source), "+c"(bytes) : : "memory");
}

static uint32_t circuit(void)
{
    copy_handoff((uintptr_t)handoff, VGA_HANDOFF);
    return (uint32_t)handoff[CIRCUIT_OFFSET] |
           (uint32_t)handoff[CIRCUIT_OFFSET + 1] << 8 |
           (uint32_t)handoff[CIRCUIT_OFFSET + 2] << 16 |
           (uint32_t)handoff[CIRCUIT_OFFSET + 3] << 24;
}

static bool vga_mode_13(void)
{
    unsigned ax = 0x0f00;
    __asm__ volatile ("push %%es; int $0x10; pop %%es" : "+a"(ax) : : "ebx", "cc", "memory");
    return (uint8_t)ax == 0x13;
}

int boink_main(void)
{
    /* C string operations need the same flat selector in DS and ES. */
    __asm__ volatile ("push %%ds; pop %%es" : : : "memory");
    if (read_file("setup\\setup.cfg", settings, sizeof(settings)) != sizeof(settings) ||
        settings[0] != CONFIG_MAGIC)
        return 1;
    if (!vga_mode_13())
        return 7;
    uint32_t selected = circuit();
    boink_video_clear();
    if (!use_resource_directory() || !boink_video_load(selected))
        return 1;
    boink_video_begin();
    if (!boink_timer_start())
        return 9;
    if (!boink_audio_start(settings)) {
        boink_timer_stop();
        return 9;
    }
    boink_timer_align_audio();
    if (!boink_audio_play()) {
        boink_audio_stop();
        boink_timer_stop();
        return 9;
    }
    boink_timer_wait(1);
    boink_timer_wait(1);
    unsigned next_ticks = settings[CONFIG_MINIMUM_TICKS];
    for (;;) {
        unsigned elapsed = boink_timer_wait(next_ticks);
        boink_audio_poll();
        if (boink_video_step(elapsed))
            break;
        next_ticks = boink_timer_draw_ticks(boink_video_frame_cost());
        if (next_ticks < settings[CONFIG_MINIMUM_TICKS])
            next_ticks = settings[CONFIG_MINIMUM_TICKS];
    }

    copy_handoff(VGA_HANDOFF, (uintptr_t)handoff);
    boink_timer_finish_frame(boink_video_frame_cost());
    boink_audio_stop();
    boink_timer_stop();
    dos_call(0x0cff, 0, 0, 0);
    return 0;
}
