/* Seed VGA state, EXEC the C entry, and check the status and VGA result. */
#include "rally_runtime.h"

static uint8_t state[RALLY_SHARED_SIZE];

int rally_main(void)
{
    int marker = rally_dos_open("MISSING.DAT");
    if (marker >= 0)
        rally_dos_close(marker);
    int missing_engine = marker >= 0;

    for (unsigned i = 0; i < sizeof(state); ++i)
        state[i] = (uint8_t)i;
    rally_bios_video_mode(0x13);
    rally_far_write(0xa000, 0xfa00, state, sizeof(state));
    if (rally_dos_exec("ROAD.EXE") < 0)
        return 91;
    if (rally_dos_child_status() != (missing_engine ? 2 : 37))
        return 92;
    if (rally_get_video_mode() != 0x13)
        return 93;
    rally_far_read(0xa000, 0xfa00, state, sizeof(state));
    for (unsigned i = 0; i < sizeof(state); ++i) {
        uint8_t expected = missing_engine ? (uint8_t)i : (uint8_t)~i;
        if (state[i] != expected)
            return 94;
    }
    return 0;
}
