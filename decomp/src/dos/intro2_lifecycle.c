#include <stdint.h>

enum {
    CUP_STAGE = 0, DRIVER_STAGE = 1,
    SCENE_STAGE = 0x0, ESCAPE_DOWN = 0xc04,
    VGA_LINEAR = 0xa0000, VGA_ADJUSTMENT = 0x79e, BLACK_PALETTE = 0x349,
    TIMER_SPLIT = 0x27, MUSIC_TRACK = 0x22447, FRAME_BUFFER = 0xc85, FRAME_STORAGE = 0x190c,
    MODULE_VOICES = 0x4399d, MODULE_PATH = 0x43872, MUSIC_PATH = 0x15, MUSIC_PATH_SIZE = 0x23,
    STATE_RESULT = 0x2ed2b, SCENE_BUSY = 0x2314c, SCENE_DONE = 0x2314e,
    JOYSTICK_ACTIONS = 0x21667, GRIP_ACTIONS = 0x22040,
};

typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));

extern void intro2_clear_frame(uint8_t *target);
extern uint8_t intro2_upload_dac(unsigned first, unsigned count, const uint8_t *data, unsigned shift);
extern void intro2_scene_load_state(void);
extern void intro2_scene_save_state(void);
extern void intro2_scene_load_background(void);
extern void intro2_scene_load_drivers(void);
extern void intro2_scene_load_cups(void);
extern void intro2_scene_prepare_driver(void);
extern void intro2_scene_prepare_cup(void);
extern unsigned intro2_scene_cup_step(void);
extern int intro2_scene_driver_step(void);
extern void intro2_scene_set_lineup(unsigned driver);

static Unaligned32 *word(uint8_t *image, unsigned offset)
{
    return (Unaligned32 *)(image + offset);
}

static void clear_display(uint8_t *image)
{
    intro2_clear_frame((uint8_t *)(uintptr_t)(VGA_LINEAR - *word(image, VGA_ADJUSTMENT)));
    intro2_upload_dac(0, 256, image + BLACK_PALETTE, 2);
}

void intro2_setup_scene(uint8_t *image)
{
    clear_display(image);
    intro2_scene_load_state();
    image[TIMER_SPLIT] = 0;
    *word(image, MUSIC_TRACK) = 12;
    *word(image, FRAME_BUFFER) = (uintptr_t)(image + FRAME_STORAGE);
    *word(image, MODULE_VOICES) = 0;
    for (unsigned i = 0; i < *word(image, MUSIC_PATH_SIZE); ++i)
        image[MODULE_PATH + i] = image[MUSIC_PATH + i];

    /* The shipped loaders use an overlapping arena, with a display clear
       between the driver and cup setup passes. */
    intro2_scene_load_background();
    intro2_scene_load_drivers();
    clear_display(image);
    intro2_scene_prepare_driver();
    intro2_scene_load_cups();
    clear_display(image);
    intro2_scene_prepare_cup();

    *word(image, SCENE_STAGE) = CUP_STAGE;
    for (unsigned i = 0; i < 12; ++i)
        image[GRIP_ACTIONS + i] = 0;
    for (unsigned i = 0; i < 8; ++i)
        image[JOYSTICK_ACTIONS + 2 * i] = 0;
}

static void finish_scene(uint8_t *image)
{
    intro2_scene_save_state();
    image[SCENE_DONE] = 1;
    image[SCENE_BUSY] = 0;
}

int intro2_cancel_scene(uint8_t *image)
{
    if (!*(volatile uint8_t *)(image + ESCAPE_DOWN))
        return 0;
    *word(image, STATE_RESULT) = 1;
    clear_display(image);
    finish_scene(image);
    return 1;
}

void intro2_run_stage(uint8_t *image, unsigned driver)
{
    switch (*word(image, SCENE_STAGE)) {
    case CUP_STAGE:
        if (intro2_scene_cup_step()) {
            *word(image, SCENE_STAGE) = DRIVER_STAGE;
            intro2_scene_prepare_driver();
        }
        return;
    case DRIVER_STAGE: {
        const int chosen = intro2_scene_driver_step();
        if (chosen < 0)
            return;
        driver = chosen;
        break;
    }
    }
    intro2_scene_set_lineup(driver);
    finish_scene(image);
}
