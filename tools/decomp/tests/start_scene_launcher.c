#include "rally_runtime.h"

/* A DOS parent supplies the same mode and shared buffer as RALLY at EXEC.
 * STATE.BIN selects the natural or skipped BIGI handoff. */
int rally_main(void)
{
    uint8_t state[RALLY_SHARED_SIZE];
    int fd = rally_dos_open("C:\\STATE.BIN");
    if (fd < 0)
        return 30;
    int n = rally_dos_read(fd, state, sizeof(state));
    rally_dos_close(fd);
    if (n != sizeof(state))
        return 31;
    rally_bios_video_mode(0x13);
    rally_far_write(0xa000, 0xfa00, state, sizeof(state));
    if (rally_dos_chdir("C:\\WorldRal") < 0 || rally_dos_exec("START\\START.EXE") < 0)
        return 32;
    return rally_dos_child_status() & 255;
}
