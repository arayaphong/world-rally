#ifndef WRF_HISCORE_SCENE_H
#define WRF_HISCORE_SCENE_H

#include <stdint.h>
#include "dos_scene_layout.h"

enum {
    RETRACE_SPLIT = SCENE_OFFSET(0x22, 0x22, 0x1f),
#ifdef WRF_INTRO2_KEYBOARD
    KEY_DOWN = 0xc03,
#else
    KEY_DOWN = SCENE_OFFSET(0x902, 0x8fd, 0xcc2),
#endif
    SCENE_MUSIC_TRACK = SCENE_OFFSET(0x22103, 0x220ff, 0x22503),
    SCENE_REPEAT = SCENE_OFFSET(0x22cef, 0x22ceb, 0x23208),
    SCENE_DONE = SCENE_OFFSET(0x22cf1, 0x22ced, 0x2320a),
    JOYSTICK_ENABLED = SCENE_OFFSET(0x21361, 0x2135d, 0x21721),
    INPUT_DRIVER = SCENE_OFFSET(0x21ccc, 0x21cc8, 0x220cc),
    INPUT_DEVICE = SCENE_OFFSET(0x21cf8, 0x21cf4, 0x220f8),
    MUSIC_VOLUME = SCENE_OFFSET(0x223b6, 0x223b2, 0x227b6),
    PROGRAM_ROOT = SCENE_OFFSET(0x23337, 0x23333, 0x2388f), ASSET_ROOT = SCENE_OFFSET(0x2333b, 0x23337, 0x23893),
    PIC_MASK = 0x21,
    EXIT_STATUS = SCENE_OFFSET(0x22b75, 0x22b71, 0x22f75),
    ARENA_START = SCENE_OFFSET(0x491, 0x48c, 0x851),
    VGA_BASE_ADJUSTMENT = SCENE_OFFSET(0x49d, 0x498, 0x85d),
    TIMER_START_FAILED = 10,
};

typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));

static inline Unaligned32 *word(uint8_t *image, unsigned offset)
{
    return (Unaligned32 *)(image + offset);
}

static inline void out8(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(value), "Nd"(port) : "memory");
}

static inline uint8_t in8(uint16_t port)
{
    uint8_t value;
    __asm__ volatile ("inb %w1, %b0" : "=a"(value) : "Nd"(port) : "memory");
    return value;
}

void hiscore_load_fonts(uint8_t *image);
void hiscore_asset_error(uint8_t *image, const uint8_t *path) __attribute__((noreturn));
int hiscore_directory(const uint8_t *path, int32_t setup_status);
void hiscore_grip_start(uint8_t *image, uint8_t *joystick_setting);
void hiscore_grip_stop(uint8_t *image);
void hiscore_begin_scene(uint8_t *image);
void hiscore_restore_shared(uint8_t *image);
void hiscore_initial_palette(uint8_t *image);
void hiscore_load_background(uint8_t *image);
void hiscore_load_scores(uint8_t *image);
void hiscore_load_portraits(uint8_t *image);
void hiscore_compose(uint8_t *image);
void hiscore_index_rows(uint8_t *image);
void hiscore_palette_seed(uint8_t *image);
void hiscore_palette_start(uint8_t *image);
void hiscore_palette_tick(uint8_t *image);
void hiscore_present(uint8_t *image);
void hiscore_clear_frame(uint8_t *image);
void hiscore_background(uint8_t *image);
int hiscore_update(uint8_t *image);
void hiscore_end_scene(uint8_t *image);
void hiscore_music_start(uint8_t *image);
void hiscore_music_fade(uint8_t *image);
void hiscore_music_stop(uint8_t *image);
void hiscore_measure_display(uint8_t *image);
void hiscore_configure_split(uint8_t *image);
int hiscore_timer_start(uint8_t *image, uint32_t entry);
void hiscore_timer_wait(uint8_t *image);
void hiscore_timer_prime(uint8_t *image);
void hiscore_timer_stop(uint8_t *image);

#endif
