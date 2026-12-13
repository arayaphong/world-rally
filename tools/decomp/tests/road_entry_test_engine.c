/* Test double for ROADREF.EXE. Verify the inbound state and change every byte. */
#include "rally_runtime.h"

static uint8_t state[RALLY_SHARED_SIZE];

int rally_main(void)
{
    if (rally_get_video_mode() != 0x13)
        return 81;
    rally_far_read(0xa000, 0xfa00, state, sizeof(state));
    for (unsigned i = 0; i < sizeof(state); ++i) {
        if (state[i] != (uint8_t)i)
            return 82;
        state[i] = (uint8_t)~state[i];
    }
    rally_far_write(0xa000, 0xfa00, state, sizeof(state));
    return 37;
}
