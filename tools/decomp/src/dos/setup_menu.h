#ifndef WRF_SETUP_MENU_H
#define WRF_SETUP_MENU_H

#include <stdint.h>

typedef uint16_t Word __attribute__((aligned(1)));
typedef uint32_t Dword __attribute__((aligned(1)));

enum {
    MENU_SELECTION = 0x42f6, MENU_EXIT = 0x42fa,
    LAST_SCAN = 0x2416c, TICKS = 0x24170,
    MENU_END = 0x4d456e64, SELECTABLE = 1, VISIBLE = 2, LARGE_TEXT = 4, ESCAPE_ACTION = 8,
};

typedef struct {
    uint32_t flags;
    const char *label;
    uint32_t argument;
    uintptr_t action;
    uintptr_t submenu;
    int32_t x;
    int32_t y;
    uintptr_t cursor;
} MenuRow;

_Static_assert(sizeof(MenuRow) == 32, "SETUP menu entries are 32 bytes");

static inline uint32_t read32(const uint8_t *base, unsigned at)
{
    return *(const Dword *)(base + at);
}

static inline void write32(uint8_t *base, unsigned at, uint32_t value)
{
    *(Dword *)(base + at) = value;
}

static inline uint8_t scan_code(const uint8_t *base)
{
    return *(const volatile uint8_t *)(base + LAST_SCAN);
}

static inline uint32_t ticks(const uint8_t *base)
{
    return *(const volatile Dword *)(base + TICKS);
}

void setup_draw_menu(uint8_t *base, const MenuRow *menu);
void setup_draw_cursor(uint8_t *base);
void setup_draw_background(uint8_t *base);
void setup_present_frame(uint8_t *base);
void setup_activate_row(uint8_t *base, const MenuRow *row, const MenuRow *active, uintptr_t eax);

#endif
