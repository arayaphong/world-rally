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
    CONFIG_CARD = 1,
    CONFIG_TRACKER = 8,
    CONFIG_EFFECT_CHANNELS = 11,
    CONFIG_MINIMUM_TICKS = 65,
    VGA_HANDOFF = 0xafa00,
    CIRCUIT_OFFSET = 0xc7
};

/* BOINK overlays short reads on its built-in defaults. It clears the magic
   byte separately so an empty or missing SETUP.CFG still fails. */
static uint8_t settings[DOS_CONFIG_BYTES] = {
    [2] = 0x20, [3] = 0x02, [4] = 7, [5] = 1, [6] = 0x22, [7] = 0x56,
    [9] = 64, [10] = 255, [11] = 4, [12] = 100,
    [13] = 0x48, [14] = 0x50, [15] = 0x4b, [16] = 0x4d, [17] = 0x1c, [18] = 0x36,
    [45] = 4, [47] = 8, [49] = 1, [51] = 2, [53] = 16, [55] = 32,
    [60] = 2, [61] = 3, [62] = 1, [63] = 1, [64] = 1, [65] = 1
};
static uint8_t handoff[RALLY_SHARED_SIZE];
static char roots[513];

static void text_mode(void)
{
    unsigned ax = 3;
    __asm__ volatile ("push %%es; int $0x10; pop %%es" : "+a"(ax) : : "ebx", "cc", "memory");
}

static int fail_file(const char *path)
{
    char line[64];
    char *out = line;
    const char *prefix = "Could not open file \"";
    while (*prefix)
        *out++ = *prefix++;
    while (*path && out < line + sizeof(line) - 4)
        *out++ = *path++;
    *out++ = '"';
    *out++ = '\r';
    *out++ = '\n';
    *out = '$';
    text_mode();
    dos_call(0x0900, 0, 0, line);
    return 2;
}

static int fail_setup(int code, const char *message)
{
    text_mode();
    dos_call(0x0900, 0, 0, message);
    return code;
}

static int read_file(const char *path, unsigned mode, void *destination, unsigned count)
{
    int file = dos_call(0x3d00 | mode, 0, 0, path);
    if (file < 0)
        return file;
    int size = dos_call(0x3f00, file, count, destination);
    dos_call(0x3e00, file, 0, 0);
    return size;
}

static const char *resource_directory(int size)
{
    roots[size] = 0;
    char *line = roots;
    while (*line && *line != '\r')
        ++line;
    if (*line != '\r' || line + 2 >= roots + size || line[1] != '\n')
        return 0;
    char *path = line + 2;
    line = path;
    while (*line && *line != '\r')
        ++line;
    *line = 0;
    return *path ? path : 0;
}

static bool select_resource_directory(const char *path)
{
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
    int roots_size = read_file("roots.dir", 0, roots, sizeof(roots) - 1);
    if (roots_size < 0)
        return fail_file("roots.dir");
    read_file("setup\\setup.cfg", 2, settings, sizeof(settings));
    /* The original branches to its common exit before assigning an error
       code when DOS cannot change to the configured resource directory. */
    const char *path = resource_directory(roots_size);
    if (!path || !select_resource_directory(path))
        return 0;
    if (settings[0] != CONFIG_MAGIC)
        return fail_setup(1, "init32_r error #1 : bad setup version\r\n$");
    static const char *const fonts[] = {
        "data\\font8x82.cod", "data\\font8x16.cod", "data\\fon16x16.cod",
        "data\\spd16x16.cod", "data\\fnt32x32.cod",
    };
    for (unsigned i = 0; i < sizeof(fonts) / sizeof(fonts[0]); ++i) {
        int handle = dos_call(0x3d00, 0, 0, fonts[i]);
        if (handle < 0)
            return fail_file(fonts[i]);
        dos_call(0x3e00, handle, 0, 0);
    }
    if (!vga_mode_13())
        return fail_setup(7, "init32_r error #7 : run \"rally.exe\" to execute this program.\r\n$");
    uint32_t selected = circuit();
    boink_video_clear();
    if (!boink_video_load(selected))
        return fail_file(boink_video_error_asset());
    boink_video_begin();
    const unsigned card = settings[CONFIG_CARD];
    const bool early_audio = card == 0 || card == 0x10 ||
                             !(settings[CONFIG_EFFECT_CHANNELS] || settings[CONFIG_TRACKER]);
    int audio_status = early_audio ? boink_audio_start(settings) : 0;
    if (audio_status)
        return audio_status;
    if (!boink_timer_start(early_audio && boink_audio_ticks_needed())) {
        if (early_audio)
            boink_audio_stop();
        return fail_setup(9, "Could not initialize BOINK timer.\r\n$");
    }
    if (!early_audio)
        audio_status = boink_audio_start(settings);
    if (audio_status) {
        boink_timer_stop();
        /* The reference's normal cleanup clears status 9 after a failed
           DPMI DMA allocation before it can be reported to RALLY. */
        if (audio_status == BOINK_DMA_ALLOCATION_FAILED)
            return 0;
        return audio_status;
    }
    const bool standalone = boink_audio_standalone();
    if (!boink_audio_play()) {
        boink_audio_stop();
        boink_timer_stop();
        return fail_setup(9, "Could not start BOINK audio.\r\n$");
    }
    boink_timer_wait_next(1);
    boink_timer_wait_next(1);
    for (;;) {
        unsigned elapsed = boink_timer_wait_next(settings[CONFIG_MINIMUM_TICKS]);
        boink_audio_poll();
        if (boink_video_step(elapsed))
            break;
    }

    copy_handoff(VGA_HANDOFF, (uintptr_t)handoff);
    if (standalone) {
        boink_timer_stop();
        boink_audio_fade();
        boink_audio_stop();
    } else {
        boink_audio_stop();
        boink_timer_stop();
    }
    dos_call(0x0cff, 0, 0, 0);
    return 0;
}
