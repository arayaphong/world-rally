#include "setup_menu.h"

enum {
    SOUND_CARD = 1, SOUND_PORT = 2, SOUND_IRQ = 4, SOUND_DMA = 5,
    SOUND_RATE = 6, SOUND_CD_VOLUME = 0x0a, SOUND_FX_VOICES = 0x0b, SOUND_FX_VOLUME = 0x0c,
    SOUND_SAVED = 0x44,
    KEY_CONFIG = 0x0d, KEY_SAVED = 0x51, KEY_BINDINGS = 6, KEY_FIRST_ROW = 7,
    KEY_MENU = 0xad4, KEY_NAMES = 0x3ecb, KEY_BLINK = 0x3596b, KEY_BLINK_PERIOD = 0x3596f,
    GRAPHICS_CFG = 0x3b, GRAPHICS_SAVED = 0x7f, GRAPHICS_OPTIONS = 6,
    GRAPHICS_MENU = 0xe9c, UNKNOWN_OPTION = 0x2613, OBJECTS_OFF_LABEL = 0x31ef,
    TOGGLE_LABEL_PAIR_BYTES = 0x52, TOGGLE_ON_LABEL = 0x29,
};

enum {
    ACCEPT = 0x33012, GRAPHICS_OPEN = 0x36358, GRAPHICS_CANCEL = 0x364ee,
    SET_ROTATION = 0x36577, SET_CAMERA = 0x365c7, SET_DEPTH = 0x36617,
    TOGGLE_OBJECTS = 0x36631, TOGGLE_ROAD = 0x3669c, TOGGLE_DUST = 0x36707,
    AUDIO_OPEN = 0x332bf, AUDIO_CANCEL = 0x33b9e, SET_SOUND_CARD = 0x33c3f,
    SET_SOUND_PORT = 0x33d2c, SET_SOUND_IRQ = 0x33d7d, SET_SOUND_DMA = 0x33dcd,
    SET_SOUND_RATE = 0x33e1d, SET_SOUND_CD_VOLUME = 0x33e6e,
    SET_SOUND_FX_VOICES = 0x33ebe, SET_SOUND_FX_VOLUME = 0x33f0e,
    KEY_OPEN = 0x35304, KEY_CANCEL = 0x35973,
    KEY_BIND_0 = 0x353b3, KEY_BIND_1 = 0x354a7, KEY_BIND_2 = 0x3559b,
    KEY_BIND_3 = 0x3568f, KEY_BIND_4 = 0x35783, KEY_BIND_5 = 0x35877,
    CONTROLS_OPEN = 0x33f28, CONTROLS_CANCEL = 0x3520d,
    JOYSTICK_OPEN = 0x359c6, JOYSTICK_CANCEL = 0x362f9, JOYSTICK_ENABLE = 0x3411a,
};

extern void setup_menu_action(const MenuRow *row, const MenuRow *active, uintptr_t eax);
extern void setup_wait_frame(void);
extern void setup_encode_controls(void);
extern void setup_write_settings(void);
extern void setup_refresh_audio(void);
extern void setup_controls_open(uint8_t *base);
extern void setup_controls_cancel(uint8_t *base);
extern void setup_joystick_open(uint8_t *base, MenuRow *menu);
extern void setup_joystick_cancel(uint8_t *base);
extern void setup_joystick_enable(uint8_t *base);

static unsigned find_option(const MenuRow *options, uint32_t value, unsigned flags)
{
    for (unsigned i = 1; options[i].flags != MENU_END; ++i)
        if ((options[i].flags & flags) == flags && options[i].argument == value)
            return i;
    return 0;
}

static void audio_copy(uint8_t *dest, const uint8_t *source)
{
    for (unsigned i = SOUND_CARD; i < SOUND_RATE + 2; ++i)
        dest[i] = source[i];
    for (unsigned i = SOUND_CD_VOLUME; i <= SOUND_FX_VOLUME; ++i)
        dest[i] = source[i];
}

static void audio_open(uint8_t *base)
{
    audio_copy(base + SOUND_SAVED, base);
    setup_refresh_audio();
}

static void audio_cancel(uint8_t *base)
{
    audio_copy(base, base + SOUND_SAVED);
    write32(base, MENU_SELECTION, 1);
    write32(base, MENU_EXIT, 1);
}

static void audio_card_defaults(uint8_t *base, uint8_t card)
{
    if (card >= 0x20 && card <= 0x22) {
        *(Word *)(base + SOUND_PORT) = 0x220;
        base[SOUND_IRQ] = 5;
        base[SOUND_DMA] = 1;
        *(Word *)(base + SOUND_RATE) = 22050;
    } else if (card == 0x10) {
        *(Word *)(base + SOUND_PORT) = 0x220;
        base[SOUND_IRQ] = 7;
        base[SOUND_DMA] = 1;
        *(Word *)(base + SOUND_RATE) = 44100;
    }
}

static void audio_value(uint8_t *base, unsigned field, uint32_t value)
{
    if (field == SOUND_PORT || field == SOUND_RATE) {
        *(Word *)(base + field) = value;
    } else {
        base[field] = value;
        if (field == SOUND_CARD)
            audio_card_defaults(base, value);
    }
    setup_refresh_audio();
    write32(base, MENU_EXIT, 1);
}

void setup_choose_option(uint8_t *base, const MenuRow *row)
{
    unsigned selection = find_option((const MenuRow *)row->submenu, row->argument, SELECTABLE);
    write32(base, MENU_SELECTION, selection ? selection : 1);
}

static void graphics_toggle_label(uint8_t *base, MenuRow *menu, unsigned option)
{
    unsigned label = OBJECTS_OFF_LABEL + (option - 3) * TOGGLE_LABEL_PAIR_BYTES;
    if (base[GRAPHICS_CFG + option])
        label += TOGGLE_ON_LABEL;
    menu[option + 1].label = (const char *)base + label;
}

/* Preserve the label through the game's colon and separating space. The
 * shipped localized strings reserve the rest of the row for the option. */
static void graphics_value_label(MenuRow *row, const char *value)
{
    char *label = (char *)row->label;
    while (*label && *label != ':')
        ++label;
    if (!*label)
        return;
    label += 2;
    while ((*label++ = *value++))
        ;
}

void setup_refresh_graphics(uint8_t *base)
{
    MenuRow *menu = (MenuRow *)(base + GRAPHICS_MENU);
    for (unsigned i = 0; i < 3; ++i) {
        MenuRow *row = &menu[i + 1];
        const MenuRow *options = (const MenuRow *)row->submenu;
        row->argument = base[GRAPHICS_CFG + i];
        unsigned index = find_option(options, row->argument, 0);
        graphics_value_label(row, index ? options[index].label : (const char *)base + UNKNOWN_OPTION);
    }
    for (unsigned i = 3; i < GRAPHICS_OPTIONS; ++i)
        graphics_toggle_label(base, menu, i);
    write32(base, MENU_SELECTION, menu[1].flags == (SELECTABLE | VISIBLE) ? 1 : 2);
}

static void graphics_open(uint8_t *base)
{
    for (unsigned i = 0; i < GRAPHICS_OPTIONS; ++i)
        base[GRAPHICS_SAVED + i] = base[GRAPHICS_CFG + i];
    setup_refresh_graphics(base);
}

static void graphics_cancel(uint8_t *base)
{
    for (unsigned i = 0; i < GRAPHICS_OPTIONS; ++i)
        base[GRAPHICS_CFG + i] = base[GRAPHICS_SAVED + i];
    write32(base, MENU_EXIT, 1);
    write32(base, MENU_SELECTION, 1);
}

static void graphics_value(uint8_t *base, unsigned option, uint32_t value)
{
    base[GRAPHICS_CFG + option] = value;
    setup_refresh_graphics(base);
    write32(base, MENU_EXIT, 1);
}

static void option_frame(uint8_t *base, const MenuRow *menu)
{
    setup_wait_frame();
    setup_present_frame(base);
    setup_draw_background(base);
    setup_draw_menu(base, menu);
}

static void option_release(uint8_t *base, const MenuRow *menu)
{
    do {
        setup_draw_cursor(base);
        option_frame(base, menu);
    } while (!(scan_code(base) & 0x80));
}

static void graphics_toggle(uint8_t *base, unsigned option)
{
    MenuRow *menu = (MenuRow *)(base + GRAPHICS_MENU);
    base[GRAPHICS_CFG + option] = base[GRAPHICS_CFG + option] != 1;
    graphics_toggle_label(base, menu, option);
    option_release(base, menu);
}

static const char *key_name(const uint8_t *base, uint8_t scan)
{
    const uint8_t *entry = base + KEY_NAMES;
    while (read32(entry, 0) != UINT32_MAX && read32(entry, 0) != scan)
        entry += 8;
    return (const char *)(uintptr_t)read32(entry, 4);
}

static void keyboard_open(uint8_t *base, MenuRow *menu)
{
    for (unsigned i = 0; i < KEY_BINDINGS; ++i) {
        uint8_t scan = base[KEY_CONFIG + i];
        base[KEY_SAVED + i] = scan;
        menu[KEY_FIRST_ROW + i].label = key_name(base, scan);
    }
    write32(base, MENU_SELECTION, KEY_FIRST_ROW);
}

static void keyboard_cancel(uint8_t *base)
{
    for (unsigned i = 0; i < KEY_BINDINGS; ++i)
        base[KEY_CONFIG + i] = base[KEY_SAVED + i];
    write32(base, MENU_EXIT, 1);
    write32(base, MENU_SELECTION, 1);
}

static void keyboard_bind(uint8_t *base, MenuRow *row, unsigned binding)
{
    const MenuRow *menu = (const MenuRow *)(base + KEY_MENU);
    write32(base, KEY_BLINK_PERIOD, 10);
    write32(base, KEY_BLINK, 0);
    option_release(base, menu);
    setup_draw_cursor(base);
    const char *label = row->label;
    const char *alternate = (const char *)base + UNKNOWN_OPTION;
    for (;;) {
        setup_wait_frame();
        setup_present_frame(base);
        setup_draw_background(base);
        int32_t countdown = read32(base, KEY_BLINK) - ticks(base);
        if (countdown <= 0) {
            countdown = read32(base, KEY_BLINK_PERIOD);
            const char *next = alternate;
            alternate = label;
            label = next;
        }
        write32(base, KEY_BLINK, countdown);
        row->label = label;
        setup_draw_menu(base, menu);
        setup_draw_cursor(base);
        uint8_t scan = scan_code(base);
        if (!(scan & 0x80)) {
            base[KEY_CONFIG + binding] = scan;
            row->label = key_name(base, scan);
            if ((uint8_t)row->label[0] != 0x9c)
                break;
        }
    }
    option_frame(base, menu);
    option_release(base, menu);
}

void setup_save_menu(uint8_t *base)
{
    setup_encode_controls();
    setup_write_settings();
    write32(base, MENU_EXIT, 1);
}

void setup_activate_row(uint8_t *base, const MenuRow *row, const MenuRow *active, uintptr_t eax)
{
    switch (row->action - (uintptr_t)base) {
    case ACCEPT:
        write32(base, MENU_SELECTION, 1);
        write32(base, MENU_EXIT, 1);
        break;
    case GRAPHICS_OPEN:
        graphics_open(base);
        break;
    case GRAPHICS_CANCEL:
        graphics_cancel(base);
        break;
    case SET_ROTATION:
        graphics_value(base, 0, row->argument);
        break;
    case SET_CAMERA:
        graphics_value(base, 1, row->argument);
        break;
    case SET_DEPTH:
        graphics_value(base, 2, row->argument);
        break;
    case TOGGLE_OBJECTS:
        graphics_toggle(base, 3);
        break;
    case TOGGLE_ROAD:
        graphics_toggle(base, 4);
        break;
    case TOGGLE_DUST:
        graphics_toggle(base, 5);
        break;
    case AUDIO_OPEN:
        audio_open(base);
        break;
    case AUDIO_CANCEL:
        audio_cancel(base);
        break;
    case SET_SOUND_CARD:
        audio_value(base, SOUND_CARD, row->argument);
        break;
    case SET_SOUND_PORT:
        audio_value(base, SOUND_PORT, row->argument);
        break;
    case SET_SOUND_IRQ:
        audio_value(base, SOUND_IRQ, row->argument);
        break;
    case SET_SOUND_DMA:
        audio_value(base, SOUND_DMA, row->argument);
        break;
    case SET_SOUND_RATE:
        audio_value(base, SOUND_RATE, row->argument);
        break;
    case SET_SOUND_CD_VOLUME:
        audio_value(base, SOUND_CD_VOLUME, row->argument);
        break;
    case SET_SOUND_FX_VOICES:
        audio_value(base, SOUND_FX_VOICES, row->argument);
        break;
    case SET_SOUND_FX_VOLUME:
        audio_value(base, SOUND_FX_VOLUME, row->argument);
        break;
    case KEY_OPEN:
        keyboard_open(base, (MenuRow *)row->submenu);
        break;
    case KEY_CANCEL:
        keyboard_cancel(base);
        break;
    case KEY_BIND_0:
    case KEY_BIND_1:
    case KEY_BIND_2:
    case KEY_BIND_3:
    case KEY_BIND_4:
    case KEY_BIND_5:
        keyboard_bind(base, (MenuRow *)row, row - (const MenuRow *)(base + KEY_MENU) - KEY_FIRST_ROW);
        break;
    case CONTROLS_OPEN:
        setup_controls_open(base);
        break;
    case CONTROLS_CANCEL:
        setup_controls_cancel(base);
        break;
    case JOYSTICK_OPEN:
        setup_joystick_open(base, (MenuRow *)row->submenu);
        break;
    case JOYSTICK_CANCEL:
        setup_joystick_cancel(base);
        break;
    case JOYSTICK_ENABLE:
        setup_joystick_enable(base);
        break;
    default:
        setup_menu_action(row, active, eax);
    }
}
