#include "dos_le.h"
#include "hiscore_scene.h"

enum {
    CARD = 0x39883, SONG_CHANNELS = 0x3989d, EFFECT_CHANNELS = 0x398a1,
    CHANNELS = 0x3a014, CHANNEL_BYTES = 0x4a,
    ARENA_CURSOR = 0x2e, ARENA_END = 0x855, SONG_PATH = 0x39660, EFFECT_PATH = 0x39772,
    TIMER_PHASE = 0x23533, JOYSTICK_PHASE = 0x2173b, FRAME_COUNTER = 0x32, FRAME_BUSY = 0x36,
};

extern void start_prepare_frame(void), start_poll_frame(void), start_calibrate(void);
extern void start_restore_state(void), start_play_wav(void), start_stop_wav(void), start_volume(void);
extern void start_mixer_close(void), start_mixer_stop(void), start_mod_start(void), start_mod_stop(void);
extern int start_mixer_open(void), start_mixer_start(void);
extern int start_decode_song(uint8_t *data), start_decode_effects(uint8_t *data);
extern int bigi_audio_fade(volatile uint8_t *volume);

void start_sound_setup(uint8_t *image, const uint8_t *setup)
{
    image[CARD] = setup[1];
    image[0x39885] = setup[2];
    image[0x39886] = setup[3];
    image[0x39889] = setup[4];
    image[0x3988b] = setup[5];
    image[0x39887] = setup[6];
    image[0x39888] = setup[7];
    unsigned songs = setup[8] ? 4 : 0;
    *word(image, SONG_CHANNELS) = songs;
    *word(image, EFFECT_CHANNELS) = setup[11];
    if (!songs && !setup[11])
        image[CARD] = 0;
    if (image[CARD]) {
        if (setup[9] <= 64)
            for (unsigned i = 0; i < songs; ++i)
                image[CHANNELS + CHANNEL_BYTES * i + 0x1a] = setup[9];
        *word(image, 0x39899) = setup[12];
    }
}

void start_play_menu_effect(uint8_t *image, unsigned id)
{
    /* Navigation uses instrument 21h, selection 22h. Both use period 154h,
       effect 0, and the first voice following the music channels. */
    unsigned slot = (uint8_t)*word(image, SONG_CHANNELS);
    uint8_t *voice = image + CHANNELS + slot * CHANNEL_BYTES;
    uint8_t *note = image + 0x39fcc + slot * 6;
    voice[0] = 1;
    note[0] = 0x54;
    note[1] = 1;
    voice[0x2a] = voice[0x2c];
    voice[0x2b] = voice[0x2d];
    voice[0x2c] = 0x54;
    voice[0x2d] = 1;
    *word(voice, 0x10) = *word(image, 0x3eb1c + 4 * 0x154);
    note[2] = id;
    voice[2] = id;
    voice[0x0e] = 1;
    *word(voice, 4) = 0;
    uint32_t end = *word(image, 0x39e4c + 4 * id);
    if (end == *word(image, 0x39d4c + 4 * id))
        end = *word(image, 0x39c4c + 4 * id);
    *word(voice, 8) = end;
    voice[0x14] = voice[0x18] = image[0x39f4c + id];
    voice[0x16] = image[0x39f8c + id];
    note[4] = note[5] = 0;
    voice[0x44] = voice[0x46] = voice[0x48] = 0;
}

static int load_module(uint8_t *image, unsigned path, int effects)
{
    const unsigned mask = in8(PIC_MASK);
    out8(PIC_MASK, 0xfb);
    int handle = dos_call(0x3d00, 0, 0, image + path);
    if (handle < 0)
        hiscore_asset_error(image, image + path);
    unsigned ax = 0x4202, dx = 0;
    unsigned success;
    __asm__ volatile ("int $0x21" : "+a"(ax), "+d"(dx), "=@ccnc"(success)
                      : "b"(handle), "c"(0u) : "memory");
    int size = success ? (int)((dx << 16) | (uint16_t)ax) : -1;
    dos_call(0x4200, handle, 0, 0);
    uint8_t *buffer = (void *)(uintptr_t)*word(image, ARENA_CURSOR);
    int available = *word(image, ARENA_END) - (uintptr_t)buffer - 0xf800;
    int valid = size >= 0 && size <= available;
    for (int received = 0; valid && received < size;) {
        unsigned remaining = size - received;
        unsigned block = remaining > 0xff00 ? 0xff00 : remaining;
        int got = dos_call(0x3f00, handle, block, buffer + received);
        valid = got == (int)block;
        received += block;
    }
    dos_call(0x3e00, handle, 0, 0);
    out8(PIC_MASK, mask);
    if (!valid)
        return 0;
    *word(image, ARENA_CURSOR) += size;
    int extra = effects ? start_decode_effects(buffer) : start_decode_song(buffer);
    if (extra < 0) {
        if (effects)
            *word(image, EXIT_STATUS) = 6;
        return 0;
    }
    *word(image, ARENA_CURSOR) += extra;
    return 1;
}

static int play_frames(uint8_t *image, uintptr_t irq0)
{
    *word(image, TIMER_PHASE) = 0;
    if (!hiscore_timer_start(image, irq0)) {
        *word(image, EXIT_STATUS) = TIMER_START_FAILED;
        start_restore_state();
        return 0;
    }
    if (image[CARD]) {
        *word(image, EXIT_STATUS) = 9;
        if (!start_mixer_start()) {
            hiscore_timer_stop(image);
            return 0;
        }
        start_mod_start();
    }
    if (image[JOYSTICK_ENABLED]) {
        hiscore_timer_wait(image);
        start_calibrate();
    }
    hiscore_configure_split(image);
    hiscore_timer_prime(image);
    *word(image, FRAME_COUNTER) = 0;
    volatile uint8_t *state = image;
    volatile Unaligned32 *busy = word(image, FRAME_BUSY);
    do {
        if (!*busy) {
            hiscore_timer_wait(image);
            start_poll_frame();
        }
    } while (state[SCENE_DONE] != 1 && state[SCENE_REPEAT] != 1);
    if (image[CARD]) {
        start_mod_stop();
        start_mixer_stop();
    }
    hiscore_timer_stop(image);
    return 1;
}

void start_run_scene(uint8_t *image, uintptr_t irq0)
{
    hiscore_load_fonts(image);
    Unaligned32 *status = word(image, EXIT_STATUS);
    unsigned mode = 0x0f00;
    __asm__ volatile ("push %%es; int $0x10; pop %%es" : "+a"(mode) : : "ebx", "cc", "memory");
    *status = 7;
    if ((uint8_t)mode != 0x13)
        return;
    *status = 2;
    const unsigned card = image[CARD];
    if (card && ((card != 0x10 && card != 0x20 && card != 0x21 && card != 0x22) || !start_mixer_open()))
        return;

    do {
        image[SCENE_REPEAT] = 0;
        const unsigned mask = in8(PIC_MASK);
        *word(image, SCENE_MUSIC_TRACK) = 0;
        start_prepare_frame();
        for (unsigned i = 0; i < 128; ++i)
            image[KEY_DOWN + i] = 0;
        out8(PIC_MASK, mask);
        if (card && *word(image, SONG_CHANNELS)) {
            *status = 3;
            if (!load_module(image, SONG_PATH, 0))
                break;
        }
        if (card && *word(image, EFFECT_CHANNELS)) {
            *status = 4;
            if (!load_module(image, EFFECT_PATH, 1))
                break;
        }
        image[JOYSTICK_PHASE] = 0xff;
        out8(PIC_MASK, in8(PIC_MASK) | 2);
        out8(0xa1, in8(0xa1) | 0x10);
        hiscore_measure_display(image);
        const int track = *word(image, SCENE_MUSIC_TRACK);
        if (track)
            start_play_wav();
        int played = play_frames(image, irq0);
        if (track && *status != 20) {
            bigi_audio_fade(image + MUSIC_VOLUME);
            start_stop_wav();
            start_volume();
        }
        if (!played && *status == TIMER_START_FAILED)
            break;
        if (image[SCENE_REPEAT] != 1) {
            if ((int32_t)*status < 20)
                *status = 0;
            break;
        }
    } while (1);
    if (card)
        start_mixer_close();
}
