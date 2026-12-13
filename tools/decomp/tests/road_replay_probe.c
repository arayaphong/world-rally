/* Reproduce the DOS EXEC boundary with a captured RALLY handoff. */
#include "rally_runtime.h"

int rally_main(void)
{
    uint8_t state[RALLY_SHARED_SIZE];
    int input = rally_dos_open("C:\\STATE.BIN");
    if (input < 0)
        return 32;
    int count = rally_dos_read(input, state, sizeof(state));
    rally_dos_close(input);
    if (count != sizeof(state))
        return 33;
    uint8_t mode = 0x13;
    int video = rally_dos_open("C:\\VIDEO.BIN");
    if (video >= 0) {
        int length = rally_dos_read(video, &mode, sizeof(mode));
        rally_dos_close(video);
        if (length != sizeof(mode))
            return 35;
    }
    rally_bios_video_mode(mode);
    rally_far_write(0xa000, 0xfa00, state, sizeof(state));
    if (rally_dos_chdir("C:\\WorldRal") < 0 || rally_dos_exec("ROAD.EXE") < 0)
        return 34;
    return (uint8_t)rally_dos_child_status();
}
