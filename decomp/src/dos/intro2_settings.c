#include "dos_le.h"
#include "hiscore_scene.h"

enum {
    CONFIG = 0x23575, CONFIG_PATH = 0x235b9, CONFIG_BYTES = 68,
    FILE_HANDLE = 0x7e9, MEDIA_ROOT = 0x237d7, GRIP_DRIVER = 0x22010,
    CARD = 0x43983, SONG_CHANNELS = 0x4399d, EFFECT_CHANNELS = 0x439a1,
    VOICE_BASE = 0x44114, VOICE_STRIDE = 0x4a, VOICE_VOLUME = 0x1a,
    JOYSTICK = 0x21665, JOYSTICK_AXES = 0x2169b,
};

extern void intro2_read_roots(void);
extern void intro2_open_config(const void *path);
extern void intro2_start_grip(void);
extern int intro2_select_media_root(const void *path);

static void read_config(uint8_t *image, uint8_t *setup)
{
    const uint8_t *path = image + CONFIG_PATH;
    int handle = dos_call(0x3d02, 0, 0, path);
    if (handle < 0)
        return;
    *word(image, FILE_HANDLE) = handle;
    if (dos_call(0x3e00, handle, 0, 0) < 0)
        return;

    intro2_open_config(path);
    handle = *word(image, FILE_HANDLE);
    dos_call(0x3f00, handle, CONFIG_BYTES, setup);
    dos_call(0x3e00, handle, 0, 0);
}

static void configure_mixer(uint8_t *image, const uint8_t *setup)
{
    const unsigned song_channels = setup[8] ? 4 : 0;
    image[0x226fa] = setup[10];
    image[CARD] = song_channels || setup[11] ? setup[1] : 0;
    image[0x43985] = setup[2];
    image[0x43986] = setup[3];
    image[0x43989] = setup[4];
    image[0x4398b] = setup[5];
    image[0x43987] = setup[6];
    image[0x43988] = setup[7];
    *word(image, SONG_CHANNELS) = song_channels;
    *word(image, EFFECT_CHANNELS) = setup[11];
    if (image[CARD]) {
        if (setup[9] <= 64)
            for (unsigned i = 0; i < song_channels; ++i)
                image[VOICE_BASE + VOICE_STRIDE * i + VOICE_VOLUME] = setup[9];
        *word(image, 0x43999) = setup[12];
    }
}

static void configure_controls(uint8_t *image, const uint8_t *setup)
{
    for (unsigned i = 0; i < 6; ++i)
        image[0x42 + i] = setup[0x0d + i];
    if (*word(image, GRIP_DRIVER) == 1) {
        image[JOYSTICK] = 0;
        for (unsigned i = 0; i < 12; ++i)
            image[0x22040 + i] = setup[0x15 + i];
        return;
    }

    for (unsigned i = 0; i < 9; ++i)
        image[JOYSTICK + 2 * i] = setup[0x14 + i];
    for (unsigned axis = 0; axis < 2; ++axis) {
        for (unsigned i = 0; i < 3; ++i) {
            const unsigned field = 0x21 + 4 * i + 2 * axis;
            const unsigned slot = JOYSTICK_AXES + 6 * axis + 2 * i;
            image[slot] = setup[field];
            image[slot + 1] = setup[field + 1];
        }
    }
}

int intro2_read_settings(uint8_t *image)
{
    intro2_read_roots();
    uint8_t *setup = image + CONFIG;
    read_config(image, setup);

    *word(image, GRIP_DRIVER) = 0;
    if (setup[0x13] == 1) {
        const uint8_t mask = in8(PIC_MASK);
        intro2_start_grip();
        out8(PIC_MASK, mask);
    }
    if (!intro2_select_media_root((const void *)(uintptr_t)*word(image, MEDIA_ROOT)))
        return 0;

    configure_mixer(image, setup);
    configure_controls(image, setup);
    image[0x27] = setup[0x3b];
    image[0x28] = setup[0x3c];
    *word(image, 0x29) = setup[0x3d];
    image[0x2d] = setup[0x3e];
    *word(image, 0x2e) = setup[0x3f];
    *word(image, 0x32) = setup[0x40];
    *word(image, 0x14824) = setup[0x41];
    return 1;
}
