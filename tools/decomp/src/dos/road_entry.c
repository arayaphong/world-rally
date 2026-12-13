/* DOS entry for the prepared ROAD engine alongside this executable. */
#include "rally_runtime.h"

int rally_main(void)
{
    int result = rally_dos_exec("ROADREF.EXE");
    if (result < 0)
        return -result;
    return (uint8_t)rally_dos_child_status();
}
