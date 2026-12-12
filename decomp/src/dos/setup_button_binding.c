#include "setup_menu.h"

enum {
    GRIP_ENABLED = 0x13,
    ANALOG_ENABLED = 0x14,
    ANALOG_BUTTONS = 0x30fcd,
    GRIP_ATTACHED = 0x324d0,
    GRIP_BUTTONS = 0x324d8,
    GRIP_BUTTON_MASK = 0xfff,
    ANALOG_LABELS = 0x41d3,
    GRIP_LABELS = 0x421b,
    BLANK_LABEL = 0x2613,
    BINDING_BLINK = 0x3596b,
    BINDING_BLINK_PERIOD = 0x3596f,
    JOYSTICK_MENU = 0xcb8,
    FIRST_BINDING_ROW = 7,
    CFG_FIRST_BINDING = 0x2d,
};

enum binding_result { BINDING_DISABLED, BINDING_WAIT, BINDING_GRIP, BINDING_ANALOG };

typedef uint16_t LE16 __attribute__((aligned(1), may_alias));
typedef uint32_t LE32 __attribute__((aligned(1), may_alias));

extern void setup_wait_frame(void);

static int grip_connected(const uint8_t *image)
{
    return *(const volatile LE32 *)(image + GRIP_ATTACHED) == 1;
}

static enum binding_result sample_binding(uint8_t *image, unsigned field, uint32_t *sample)
{
    if (grip_connected(image) && image[GRIP_ENABLED] == 1) {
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

static void binding_frame(uint8_t *image, const MenuRow *menu)
{
    setup_wait_frame();
    setup_present_frame(image);
    setup_draw_background(image);
    setup_draw_menu(image, menu);
}

static void release_buttons(uint8_t *image, const MenuRow *menu, uint32_t grip_mask)
{
    do {
        binding_frame(image, menu);
    } while (grip_connected(image)
             ? (*(const volatile LE32 *)(image + GRIP_BUTTONS) & grip_mask)
             : (*(const volatile LE16 *)(image + ANALOG_BUTTONS) & UINT8_MAX));
}

static const char *button_label(const uint8_t *image, unsigned table, uint32_t sample)
{
    const uint8_t *entry = image + table;
    while (read32(entry, 0) != UINT32_MAX && read32(entry, 0) != sample)
        entry += 8;
    return (const char *)(uintptr_t)read32(entry, 4);
}

void setup_button_binding(uint8_t *image, MenuRow *row)
{
    const MenuRow *menu = (const MenuRow *)(image + JOYSTICK_MENU);
    unsigned field = CFG_FIRST_BINDING + 2 * (row - menu - FIRST_BINDING_ROW);
    release_buttons(image, menu, GRIP_BUTTON_MASK);

    write32(image, BINDING_BLINK_PERIOD, 10);
    write32(image, BINDING_BLINK, 0);
    do {
        setup_draw_cursor(image);
        binding_frame(image, menu);
    } while (!(scan_code(image) & 0x80));

    const char *blank = (const char *)(image + BLANK_LABEL);
    const char *label = row->label;
    const char *alternate = blank;
    for (;;) {
        setup_wait_frame();
        setup_present_frame(image);
        int32_t countdown = read32(image, BINDING_BLINK) - ticks(image);
        if (countdown <= 0) {
            countdown = read32(image, BINDING_BLINK_PERIOD);
            const char *previous = label;
            label = alternate;
            alternate = previous;
        }
        write32(image, BINDING_BLINK, countdown);
        row->label = label;
        setup_draw_background(image);
        setup_draw_menu(image, menu);

        uint32_t sample;
        enum binding_result result = sample_binding(image, field, &sample);
        if (result == BINDING_DISABLED)
            return;
        if (result == BINDING_WAIT)
            continue;
        const char *name = button_label(image, result == BINDING_GRIP ? GRIP_LABELS : ANALOG_LABELS, sample);
        if (result == BINDING_GRIP && name == blank)
            continue;
        row->label = name;
        break;
    }
    release_buttons(image, menu, UINT32_MAX);
}
