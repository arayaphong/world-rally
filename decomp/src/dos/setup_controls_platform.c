#include <stdbool.h>
#include "setup_menu.h"

enum {
    KEY_CONFIG = 0x0d, KEY_SAVED = 0x51,
    GRIP_ENABLED = 0x13, JOYSTICK_ENABLED = 0x14, DEVICE_SAVED = 0x57,
    AXIS_CONFIG = 0x21, AXIS_SAVED = 0x65,
    BINDING_CONFIG = 0x2d, BINDING_SAVED = 0x71, BINDINGS = 6,
    CONTROLS_MENU = 0x9f0, JOYSTICK_NAMES = 0x41d3, GRIP_NAMES = 0x421b,
    FIRST_BINDING_ROW = 7, JOYSTICK_ON_LABEL = 0x30f9, JOYSTICK_OFF_LABEL = 0x30d0,
    THRESHOLD_SCALE = 0x30fc3, SAMPLE_BUDGET = 0x30fc7, SAMPLE_PHASE = 0x30fcb,
    AXIS_RUNTIME = 0x30fe7, LOW_THRESHOLDS = 0x30ff3, HIGH_THRESHOLDS = 0x30ff7,
    LOW_TARGETS = 0x31001, HIGH_TARGETS = 0x31009, GRIP_PRESENT = 0x324d0,
};

typedef struct {
    uint16_t x, y;
} AxisTicks;

extern void setup_wait_frame(void);
extern void setup_redraw_controls(void);
extern void setup_gameport_thresholds_abi(void);
extern uint32_t setup_sample_gameport(uint32_t budget, AxisTicks *ticks);

static uint16_t read_word(const uint8_t *base, unsigned offset)
{
    return *(const Word *)(base + offset);
}

static void write_word(uint8_t *base, unsigned offset, uint16_t value)
{
    *(Word *)(base + offset) = value;
}

static void copy_bytes(uint8_t *base, unsigned to, unsigned from, unsigned count)
{
    for (unsigned i = 0; i < count; ++i)
        base[to + i] = base[from + i];
}

static bool grip_present(const uint8_t *base)
{
    return read32(base, GRIP_PRESENT) == 1;
}

static void set_controls_rows(uint8_t *base, bool enabled)
{
    MenuRow *menu = (MenuRow *)(base + CONTROLS_MENU);
    menu[2].flags = enabled ? SELECTABLE | VISIBLE : 0;
    menu[3].label = (const char *)base + (enabled ? JOYSTICK_ON_LABEL : JOYSTICK_OFF_LABEL);
    menu[4].flags = 0;
}

static void cancel_menu(uint8_t *base)
{
    write32(base, MENU_EXIT, 1);
    write32(base, MENU_SELECTION, 1);
}

static void restore_axis_config(uint8_t *base)
{
    for (unsigned i = 0; i < 3; ++i) {
        write_word(base, AXIS_RUNTIME + i * 2, read_word(base, AXIS_CONFIG + i * 4));
        write_word(base, AXIS_RUNTIME + 6 + i * 2, read_word(base, AXIS_CONFIG + i * 4 + 2));
    }
    setup_gameport_thresholds_abi();
}

void setup_controls_open(uint8_t *base)
{
    copy_bytes(base, KEY_SAVED, KEY_CONFIG, BINDINGS);
    copy_bytes(base, BINDING_SAVED, BINDING_CONFIG, BINDINGS * 2);
    setup_wait_frame();
    if (grip_present(base)) {
        base[SAMPLE_PHASE] = 0xff;
        set_controls_rows(base, base[GRIP_ENABLED] == 1);
    } else {
        AxisTicks sample;
        if (!setup_sample_gameport(read32(base, SAMPLE_BUDGET), &sample))
            base[JOYSTICK_ENABLED] = 0;
        bool enabled = base[JOYSTICK_ENABLED] != 0;
        set_controls_rows(base, enabled);
        if (enabled)
            restore_axis_config(base);
    }
    copy_bytes(base, DEVICE_SAVED, GRIP_ENABLED, 2);
    copy_bytes(base, AXIS_SAVED, AXIS_CONFIG, 12);
    write32(base, MENU_SELECTION, 1);
}

void setup_controls_cancel(uint8_t *base)
{
    copy_bytes(base, KEY_CONFIG, KEY_SAVED, BINDINGS);
    copy_bytes(base, GRIP_ENABLED, DEVICE_SAVED, 2);
    copy_bytes(base, AXIS_CONFIG, AXIS_SAVED, 12);
    copy_bytes(base, BINDING_CONFIG, BINDING_SAVED, BINDINGS * 2);
    cancel_menu(base);
}

void setup_joystick_open(uint8_t *base, MenuRow *menu)
{
    const uint8_t *names = base + (grip_present(base) ? GRIP_NAMES : JOYSTICK_NAMES);
    for (unsigned i = 0; i < BINDINGS; ++i) {
        uint16_t binding = read_word(base, BINDING_CONFIG + i * 2);
        write_word(base, BINDING_SAVED + i * 2, binding);
        const uint8_t *entry = names;
        while (read32(entry, 0) != UINT32_MAX && read32(entry, 0) != binding)
            entry += 8;
        menu[FIRST_BINDING_ROW + i].label = (const char *)(uintptr_t)read32(entry, 4);
    }
    write32(base, MENU_SELECTION, FIRST_BINDING_ROW);
}

void setup_joystick_cancel(uint8_t *base)
{
    copy_bytes(base, BINDING_CONFIG, BINDING_SAVED, BINDINGS * 2);
    cancel_menu(base);
}

static void set_default_bindings(uint8_t *base, bool grip)
{
    write_word(base, BINDING_CONFIG, grip ? 0x20 : 4);
    write_word(base, BINDING_CONFIG + 2, grip ? 4 : 8);
    write_word(base, BINDING_CONFIG + 4, grip ? 0x100 : 1);
    write_word(base, BINDING_CONFIG + 6, grip ? 0x200 : 2);
    write_word(base, BINDING_CONFIG + 8, grip ? 0x40 : 0x10);
    write_word(base, BINDING_CONFIG + 10, grip ? 8 : 0x20);
}

void setup_joystick_enable(uint8_t *base)
{
    bool enabled;
    if (grip_present(base)) {
        enabled = base[GRIP_ENABLED] != 1;
        base[GRIP_ENABLED] = enabled;
        base[JOYSTICK_ENABLED] = 0;
        if (enabled)
            set_default_bindings(base, true);
    } else {
        AxisTicks sample;
        setup_wait_frame();
        enabled = setup_sample_gameport(read32(base, SAMPLE_BUDGET), &sample)
                  && base[JOYSTICK_ENABLED] != 1;
        if (enabled) {
            write_word(base, AXIS_CONFIG, 0);
            write_word(base, AXIS_CONFIG + 2, 0);
            write_word(base, AXIS_CONFIG + 4, sample.x);
            write_word(base, AXIS_CONFIG + 6, sample.y);
            write_word(base, AXIS_CONFIG + 8, sample.x * 2);
            write_word(base, AXIS_CONFIG + 10, sample.y * 2);
            restore_axis_config(base);
            base[JOYSTICK_ENABLED] = 1;
            set_default_bindings(base, false);
        } else {
            base[SAMPLE_PHASE] = 0xff;
            base[JOYSTICK_ENABLED] = 0;
        }
    }
    set_controls_rows(base, enabled);
    setup_redraw_controls();
}

static void order_thresholds(uint8_t *base, unsigned thresholds, unsigned targets)
{
    uint16_t x = read_word(base, thresholds);
    uint16_t y = read_word(base, thresholds + 2);
    if (x == y)
        write_word(base, thresholds + 2, ++y);
    if (x > y) {
        write_word(base, thresholds, y);
        write_word(base, thresholds + 2, x);
        uint32_t first_target = read32(base, targets);
        write32(base, targets, read32(base, targets + 4));
        write32(base, targets + 4, first_target);
    }
}

void setup_gameport_thresholds(uint8_t *base)
{
    uint32_t scale = read32(base, THRESHOLD_SCALE);
    for (unsigned axis = 0; axis < 2; ++axis) {
        unsigned at = AXIS_RUNTIME + axis * 6;
        uint16_t minimum = read_word(base, at);
        uint16_t center = read_word(base, at + 2);
        uint16_t maximum = read_word(base, at + 4);
        uint16_t low = center - (((uint16_t)(center - minimum) * scale) >> 8);
        uint16_t high = center + (((uint16_t)(maximum - center) * scale) >> 8);
        write_word(base, LOW_THRESHOLDS + axis * 2, low);
        write_word(base, HIGH_THRESHOLDS + axis * 2, high < maximum ? high : maximum);
    }
    order_thresholds(base, LOW_THRESHOLDS, LOW_TARGETS);
    order_thresholds(base, HIGH_THRESHOLDS, HIGH_TARGETS);
}

static uint8_t bound_key(const uint8_t *base, uint16_t mask)
{
    for (unsigned i = 0; i < BINDINGS; ++i)
        if (read_word(base, BINDING_CONFIG + i * 2) == mask)
            return base[KEY_CONFIG + i];
    return 0;
}

void setup_encode_control_map(uint8_t *base)
{
    bool grip = grip_present(base);
    unsigned axes = grip ? 8 : 0;
    base[0x17] = bound_key(base, 1u << axes);
    base[0x18] = bound_key(base, 2u << axes);
    base[0x15] = bound_key(base, 4u << axes);
    base[0x16] = bound_key(base, 8u << axes);
    for (unsigned i = 0; i < (grip ? 8u : 4u); ++i)
        base[0x19 + i] = bound_key(base, 1u << (i + (grip ? 0 : 4)));
}
