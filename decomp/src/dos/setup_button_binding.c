#include <stdint.h>

enum {
    GRIP_ENABLED = 0x13,
    ANALOG_ENABLED = 0x14,
    ANALOG_BUTTONS = 0x30fcd,
    GRIP_ATTACHED = 0x324d0,
    GRIP_BUTTONS = 0x324d8,
    GRIP_BUTTON_MASK = 0xfff
};

enum binding_result { BINDING_DISABLED, BINDING_WAIT, BINDING_GRIP, BINDING_ANALOG };

typedef uint16_t LE16 __attribute__((aligned(1), may_alias));
typedef uint32_t LE32 __attribute__((aligned(1), may_alias));

enum binding_result setup_button_binding(uint8_t *image, unsigned field, uint32_t *sample)
{
    if (*(volatile LE32 *)(image + GRIP_ATTACHED) == 1 && image[GRIP_ENABLED] == 1) {
        const volatile LE32 *buttons = (const volatile LE32 *)(image + GRIP_BUTTONS);
        if (!(*buttons & GRIP_BUTTON_MASK))
            return BINDING_WAIT;
        *sample = *buttons;
        *(LE16 *)(image + field) = (uint16_t)*sample;
        return BINDING_GRIP;
    }

    if (!image[ANALOG_ENABLED])
        return BINDING_DISABLED;
    const volatile LE16 *buttons = (const volatile LE16 *)(image + ANALOG_BUTTONS);
    if (!*buttons)
        return BINDING_WAIT;
    *sample = *buttons;
    *(LE16 *)(image + field) = (uint16_t)*sample;
    return BINDING_ANALOG;
}
