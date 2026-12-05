/* INTRO2 grid and handoff fields shared with RALLY and BOINK. */
#include <stddef.h>
#include <stdint.h>

struct racer {
    uint32_t driver;
    uint32_t flags;
    uint32_t lap;
    uint32_t reserved_at_0c;
    uint32_t progress;
    uint32_t reserved_at_14;
};

struct __attribute__((packed)) intro2_state {
    struct racer grid[8];
    char initials[3];
    uint32_t cup_length;
    uint32_t circuit;
    uint32_t result;
    uint32_t previous_scene;
    uint32_t marker;
    uint32_t tail;
};

_Static_assert(sizeof(struct racer) == 24, "INTRO2 racer record size");
_Static_assert(offsetof(struct intro2_state, result) == 0xcb, "INTRO2 result offset");
_Static_assert(offsetof(struct intro2_state, marker) == 0xd3, "INTRO2 marker offset");
_Static_assert(sizeof(struct intro2_state) == 219, "INTRO2 shared state size");

/* The original selector supplies a driver ID from 0 to 7 in EAX. */
#if defined(__i386__)
__attribute__((regparm(2)))
#endif
void intro2_lineup(unsigned player, struct intro2_state *state)
{
    unsigned driver = player;
    for (unsigned i = 0; i < 8; ++i) {
        driver = (driver + 1) & 7;
        state->grid[i].driver = driver;
        state->grid[i].flags = driver == player ? 3 : 0;
        state->grid[i].lap = 0;
        state->grid[i].progress = 0;
    }
    state->result = 0;
    state->marker = 0x12345678;
}
