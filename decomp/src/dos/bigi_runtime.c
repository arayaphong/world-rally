#include "hiscore_scene.h"

enum {
    FRAME_COUNTER = 0x35, FRAME_BUSY = 0x39, JOYSTICK_PHASE = 0x21377,
    TIMER_PHASE = 0x22fd7, SLAVE_PIC_MASK = 0xa1, STATUS_LIMIT = 20,
};

extern void bigi_prepare_frame_abi(void);
extern void bigi_poll_frame_abi(void);
extern void bigi_calibrate_abi(void);
extern void bigi_restore_state_abi(void);
extern void bigi_play_wav(void);
extern void bigi_stop_wav(void);
extern void bigi_audio_fade_abi(void);
extern void bigi_audio_set_volume(void);

static int video_mode_13(void)
{
    unsigned mode = 0x0f00;
    __asm__ volatile ("push %%es; int $0x10; pop %%es"
                      : "+a"(mode) : : "ebx", "cc", "memory");
    return (uint8_t)mode == 0x13;
}

static int run_frames(uint8_t *image, uintptr_t irq0)
{
    *word(image, TIMER_PHASE) = 0;
    if (!hiscore_timer_start(image, irq0))
        return 0;
    if (image[JOYSTICK_ENABLED]) {
        hiscore_timer_wait(image);
        bigi_calibrate_abi();
    }
    hiscore_configure_split(image);
    hiscore_timer_prime(image);
    *word(image, FRAME_COUNTER) = 0;
    volatile uint8_t *state = image;
    volatile Unaligned32 *busy = word(image, FRAME_BUSY);
    do {
        if (!*busy) {
            hiscore_timer_wait(image);
            bigi_poll_frame_abi();
        }
    } while (state[SCENE_DONE] != 1 && state[SCENE_REPEAT] != 1);
    hiscore_timer_stop(image);
    return 1;
}

void bigi_run_scene(uint8_t *image, uintptr_t irq0)
{
    hiscore_load_fonts(image);
    *word(image, EXIT_STATUS) = 7;
    if (!video_mode_13())
        return;

    Unaligned32 *track = word(image, SCENE_MUSIC_TRACK);
    Unaligned32 *status = word(image, EXIT_STATUS);
    do {
        __asm__ volatile ("sti" ::: "memory");
        image[SCENE_REPEAT] = 0;
        const uint8_t mask = in8(PIC_MASK);
        *track = 0;
        bigi_prepare_frame_abi();
        for (unsigned key = 0; key < 128; ++key)
            image[KEY_DOWN + key] = 0;
        out8(PIC_MASK, mask);
        image[JOYSTICK_PHASE] = 0xff;
        out8(PIC_MASK, in8(PIC_MASK) | 2);
        out8(SLAVE_PIC_MASK, in8(SLAVE_PIC_MASK) | 0x10);
        hiscore_measure_display(image);

        if (*track && (int32_t)*status >= STATUS_LIMIT) {
            image[SCENE_DONE] = 1;
        } else {
            if (*track)
                bigi_play_wav();
            if (!run_frames(image, irq0)) {
                if (*track)
                    bigi_stop_wav();
                bigi_restore_state_abi();
                *status = TIMER_START_FAILED;
                return;
            }
        }
        if (*track && *status != STATUS_LIMIT) {
            bigi_audio_fade_abi();
            bigi_stop_wav();
            bigi_audio_set_volume();
        }
    } while (image[SCENE_REPEAT] == 1);

    if ((int32_t)*status < STATUS_LIMIT)
        *status = 0;
}
