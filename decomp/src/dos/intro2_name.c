#include <stdbool.h>
#include <stdint.h>

enum {
    NAME_ACTIVE = 0x2cc53,
    NAME_DRAFT = 0x2cc63,
    NAME_POSITION = 0x2cc67,
    CHARACTER_CURSOR = 0x2ccdb,
    CHARACTER_TABLE = 0x2ccdf,
    CHARACTER_END = 0x2cd08,
    RIGHT_LATCH = 0x2cd08,
    LEFT_LATCH = 0x2cd0c,
    CONFIRM_LATCH = 0x2cd10,
    SHARED_INITIALS = 0x2ec60 + 0xc0,
    HELD_KEYS = 0x0c03,
    KEY_ENTER = 0x1c,
    KEY_SPACE = 0x39,
    KEY_LEFT = 0x4b,
    KEY_RIGHT = 0x4d,
    JOYSTICK_INPUT = 0x21681,
    GRIP_ENABLED = 0x22010,
    GRIP_INPUT = 0x22018,
    NAME_LENGTH = 3,
    MOVE_EFFECT = 0x25,
    CONFIRM_EFFECT = 0x26,
};

typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));
typedef uint16_t Unaligned16 __attribute__((aligned(1), may_alias));

extern void intro2_draw_name(void);
extern void intro2_name_sound(const uint8_t *image, unsigned effect);

static uint32_t read32(const uint8_t *image, unsigned offset)
{
    return *(const volatile Unaligned32 *)(image + offset);
}

static void write32(uint8_t *image, unsigned offset, uint32_t value)
{
    *(Unaligned32 *)(image + offset) = value;
}

static bool key_held(const uint8_t *image, unsigned scan_code)
{
    return ((const volatile uint8_t *)image)[HELD_KEYS + scan_code] != 0;
}

static bool device_held(const uint8_t *image, unsigned grip_mask, unsigned joystick_mask)
{
    return (read32(image, GRIP_ENABLED) == 1 && (read32(image, GRIP_INPUT) & grip_mask))
        || (*(const volatile Unaligned16 *)(image + JOYSTICK_INPUT) & joystick_mask);
}

static bool move_character(uint8_t *image, bool right)
{
    const unsigned latch = right ? RIGHT_LATCH : LEFT_LATCH;
    const unsigned opposite = right ? LEFT_LATCH : RIGHT_LATCH;
    if (!key_held(image, right ? KEY_RIGHT : KEY_LEFT)
        && !device_held(image, right ? 1u << 9 : 1u << 8, right ? 2 : 1)) {
        write32(image, latch, 0);
        return false;
    }
    if (read32(image, latch) == 1 || read32(image, opposite) == 1)
        return false;

    write32(image, latch, 1);
    intro2_name_sound(image, MOVE_EFFECT);
    const uintptr_t start = (uintptr_t)image + CHARACTER_TABLE;
    const uintptr_t end = (uintptr_t)image + CHARACTER_END;
    uintptr_t cursor = read32(image, CHARACTER_CURSOR);
    if (right) {
        ++cursor;
        if (cursor >= end)
            cursor = start;
    } else {
        --cursor;
        /* The shipped cursor wraps on reaching the first entry from the right. */
        if (cursor <= start)
            cursor = end - 1;
    }
    write32(image, CHARACTER_CURSOR, cursor);
    image[NAME_DRAFT + read32(image, NAME_POSITION)] = *(const uint8_t *)cursor;
    return true;
}

static void confirm_character(uint8_t *image)
{
    if (!key_held(image, KEY_ENTER) && !key_held(image, KEY_SPACE)
        && !device_held(image, 0xff, 0xf0)) {
        write32(image, CONFIRM_LATCH, 0);
        return;
    }
    if (read32(image, CONFIRM_LATCH) == 1)
        return;

    write32(image, CONFIRM_LATCH, 1);
    intro2_name_sound(image, CONFIRM_EFFECT);
    write32(image, CHARACTER_CURSOR, (uintptr_t)image + CHARACTER_TABLE);
    unsigned position = read32(image, NAME_POSITION) + 1;
    write32(image, NAME_POSITION, position);
    if (position < NAME_LENGTH)
        image[NAME_DRAFT + position] = image[CHARACTER_TABLE];
}

bool intro2_update_name(uint8_t *image)
{
    write32(image, NAME_ACTIVE, 1);
    intro2_draw_name();

    if (!move_character(image, true) && !move_character(image, false))
        confirm_character(image);
    if (read32(image, NAME_POSITION) < NAME_LENGTH)
        return false;

    for (unsigned i = 0; i < NAME_LENGTH; ++i)
        image[SHARED_INITIALS + i] = image[NAME_DRAFT + i];
    return true;
}
