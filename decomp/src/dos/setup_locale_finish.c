#include "setup_menu.h"

enum {
    CFG_LANGUAGE = 0x42, CFG_KEYBOARD = 0x43,
    LANGUAGE_ROW = 0x108, KEYBOARD_ROW = 0x128,
    UNKNOWN_OPTION = 0x2613, ERROR_CODE = 0xf752,
    MENU_LABEL_BYTES = 41,
};

extern int setup_load_language(uint8_t *base, unsigned index);
extern int setup_load_key_names(uint8_t *base, unsigned index);

/* Keep the localized prefix and populate its suffix from the active choice.
 * Resource slots have room for the terminating zero within the same row. */
static void refresh_option(MenuRow *row, unsigned value, const char *fallback)
{
    const MenuRow *choice = (const MenuRow *)row->submenu + 1;
    while (choice->flags != MENU_END && choice->argument != value)
        ++choice;
    row->argument = value;
    const char *suffix = choice->flags == MENU_END ? fallback : choice->label;
    char *label = (char *)row->label;
    unsigned at = 0;
    while (at < MENU_LABEL_BYTES - 2 && label[at] && label[at] != ':')
        ++at;
    if (at == MENU_LABEL_BYTES - 2 || label[at] != ':' || !label[at + 1])
        return;
    at += 2;
    while (at < MENU_LABEL_BYTES - 1 && *suffix)
        label[at++] = *suffix++;
    label[at] = 0;
}

void setup_refresh_locale(uint8_t *base)
{
    const char *fallback = (const char *)base + UNKNOWN_OPTION;
    refresh_option((MenuRow *)(base + LANGUAGE_ROW), base[CFG_LANGUAGE], fallback);
    refresh_option((MenuRow *)(base + KEYBOARD_ROW), base[CFG_KEYBOARD], fallback);
}

int setup_accept_locale(uint8_t *base, const MenuRow *choice, unsigned keyboard)
{
    unsigned value = choice->argument;
    base[keyboard ? CFG_KEYBOARD : CFG_LANGUAGE] = value;
    int loaded = keyboard ? setup_load_key_names(base, value) : setup_load_language(base, value);
    write32(base, MENU_SELECTION, 1);
    write32(base, MENU_EXIT, 1);
    setup_refresh_locale(base);
    write32(base, ERROR_CODE, keyboard ? 4 : 3);
    return loaded;
}
