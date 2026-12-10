#include "hiscore_scene.h"
#include "wav_playback.h"

enum {
    SCENE_COUNTER = 0x35, SCENE_BUSY = 0x39,
    JOYSTICK_PHASE = 0x2137b, IRQ_PHASE = 0x22fdb, SLAVE_PIC_MASK = 0xa1,
    BAD_VIDEO_MODE = 7, SOUND_STATUS_LIMIT = 20,
};

extern void hiscore_start_legacy_timer(void);
extern void hiscore_le_calibrate_joystick(void);
extern void hiscore_le_measure_display(void);
extern void hiscore_le_configure_split(void);

static int vga_mode_13(void)
{
    unsigned ax = 0x0f00;
    __asm__ volatile ("push %%es; int $0x10; pop %%es"
                      : "+a"(ax) : : "ebx", "cc", "memory");
    return (uint8_t)ax == 0x13;
}

void __attribute__((noinline)) hiscore_prepare_scene(uint8_t *image)
{
    hiscore_begin_scene(image);
    hiscore_initial_palette(image);
    hiscore_load_background(image);
    hiscore_load_scores(image);
    hiscore_load_portraits(image);
    hiscore_compose(image);
    hiscore_index_rows(image);
    hiscore_palette_seed(image);
    hiscore_palette_start(image);
}

static void frame(uint8_t *image)
{
    wav_poll();
    hiscore_palette_tick(image);
    hiscore_present(image);
    hiscore_clear_frame(image);
    hiscore_background(image);
    if (hiscore_update(image))
        hiscore_end_scene(image);
}

static void run_frames(uint8_t *image, uint32_t irq_entry)
{
    *word(image, IRQ_PHASE) = 0;
    if (!hiscore_timer_start(image, irq_entry))
        hiscore_start_legacy_timer();
    if (image[JOYSTICK_ENABLED]) {
        hiscore_timer_wait(image);
        hiscore_le_calibrate_joystick();
    }
    if (image[RETRACE_SPLIT])
        hiscore_le_configure_split();
    hiscore_timer_prime(image);
    *word(image, SCENE_COUNTER) = 0;

    const volatile Unaligned32 *busy = word(image, SCENE_BUSY);
    const volatile uint8_t *state = image;
    do {
        if (!*busy) {
            hiscore_timer_wait(image);
            frame(image);
        }
    } while (state[SCENE_DONE] != 1 && state[SCENE_REPEAT] != 1);
    hiscore_timer_stop(image);
}

void hiscore_run_scene(uint8_t *image, uint32_t irq_entry)
{
    hiscore_load_fonts(image);
    const int mode_ok = vga_mode_13();
    Unaligned32 *status = word(image, EXIT_STATUS);
    *status = BAD_VIDEO_MODE;
    if (!mode_ok)
        return;

    Unaligned32 *track = word(image, SCENE_MUSIC_TRACK);
    for (;;) {
        __asm__ volatile ("sti" ::: "memory");
        const uint8_t saved_pic_mask = in8(PIC_MASK);
        *track = 0;
        hiscore_prepare_scene(image);
        for (unsigned key = 0; key < 128; ++key)
            image[KEY_DOWN + key] = 0;
        out8(PIC_MASK, saved_pic_mask);
        image[JOYSTICK_PHASE] = 0xff;
        out8(PIC_MASK, in8(PIC_MASK) | 2);
        out8(SLAVE_PIC_MASK, in8(SLAVE_PIC_MASK) | 0x10);
        if (image[RETRACE_SPLIT])
            hiscore_le_measure_display();

        if (*track && (int32_t)*status < SOUND_STATUS_LIMIT)
            hiscore_music_start(image);
        if (*track && (int32_t)*status >= SOUND_STATUS_LIMIT) {
            image[SCENE_DONE] = 1;
            image[SCENE_REPEAT] = 0;
        } else {
            run_frames(image, irq_entry);
        }
        if (*track && *status != SOUND_STATUS_LIMIT) {
            hiscore_music_fade(image);
            hiscore_music_stop(image);
        }
        if (image[SCENE_REPEAT] != 1)
            break;
        image[SCENE_REPEAT] = 0;
    }
    if ((int32_t)*status < SOUND_STATUS_LIMIT)
        *status = 0;
}
