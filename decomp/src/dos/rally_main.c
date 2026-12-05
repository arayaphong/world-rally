/* RALLY.EXE, DOS MZ. All game state exchanged across EXEC is at A000:FA00. */
#include "rally.h"
#include "rally_runtime.h"

static char roots[513];
static uint16_t loader_error;

static int read_roots(void)
{
    int file = rally_dos_open("roots.dir");
    if (file < 0)
        return 0;
    int size = rally_dos_read(file, roots, sizeof(roots) - 1);
    rally_dos_close(file);
    if (size < 0)
        return 0;

    /* A CR ends a line; the legacy parser skips the following LF. DOS
       installations can also end the second path directly at EOF. */
    char *end = roots;
    while (*end && *end != '\r')
        ++end;
    char *resources = roots + size;
    if (*end == '\r') {
        *end = 0;
        if (end + 1 < roots + size)
            resources = end + 2;
    }
    end = resources;
    while (*end && *end != '\r')
        ++end;
    *end = 0;
    rally_program_root_offset = (uint16_t)(uintptr_t)roots;
    rally_resource_root_offset = (uint16_t)(uintptr_t)resources;
    return 1;
}

static void program_directory(void)
{
    const char *path = (const char *)(uintptr_t)rally_program_root_offset;
    unsigned char drive = path[0] - 'A';
    if ((int8_t)drive > 26)
        drive -= 32;
    rally_dos_select_drive(drive);
    rally_dos_chdir(path);
}

void rally_set_video_mode(uint8_t mode)
{
    rally_bios_video_mode(mode);
}

void rally_exec_scene(const char *name, uint8_t use_shared)
{
    program_directory();
    if (use_shared)
        rally_far_write(0xa000, 0xfa00, rally_shared, sizeof(rally_shared));
    if (rally_dos_exec(name) < 0) {
        /* 0A23h loads CS into AX before the error switch. At the DOS game
           load segment all failing EXEC requests select default entry 7. */
        loader_error = 7;
    }
    if (use_shared) {
        rally_far_read(0xa000, 0xfa00, rally_shared, sizeof(rally_shared));
        rally_state_readback();
    }
}

static void print_result(uint16_t result)
{
    static const char *const messages[] = {
        "- World Rally Fever - Copyright (C) Team17 Software Ltd 1996.\r\n$",
        "WRF loader error #1: int 21,4b - invalid function nbr.\r\n$",
        "WRF loader error #2: int 21,4b - file not found.\r\n$",
        "WRF loader error #3: int 21,4b - access denied.\r\n$",
        "WRF loader error #4: int 21,4b - insufficient memory.\r\n$",
        "WRF loader error #5: int 21,4b - invalid environment.\r\n$",
        "WRF loader error #6: int 21,4b - invalid format.\r\n$",
        "WRF loader error #7: int 21,4b - undefined error.\r\n$",
        "WRF loader error #8: bad magic.\r\n$",
        "WRF loader error #9: file \"roots.dir\" not found. run \"install.exe\".\r\n$",
        "WRF loader error #10: not enough low memory.\r\n$",
    };
    if (result < sizeof(messages) / sizeof(messages[0])) {
        rally_dos_print(messages[result]);
    } else {
        unsigned n = result - 11;
        char message[] = "(child error #000)\r\n$";
        unsigned p = 14;
        if (n >= 100)
            message[p++] = '0' + n / 100;
        if (n >= 10)
            message[p++] = '0' + n / 10 % 10;
        message[p++] = '0' + n % 10;
        message[p++] = ')';
        message[p++] = '\r';
        message[p++] = '\n';
        message[p] = '$';
        rally_dos_print(message);
    }
}

int rally_main(void)
{
    if (!read_roots()) {
        loader_error = 9;
    } else {
        rally_roots_parsed();
        if (rally_dos_max_free() <= 0x6400) {
            loader_error = 10;
        } else {
            rally_previous_mode = rally_get_video_mode();
            rally_set_video_mode(0x13);
            rally_shared[0xcb] = 1;
            rally_stage = 2;
            for (;;) {
                uint8_t status;
                int exiting = rally_stage == 0xff;
                if (!exiting) {
                    rally_dispatch_ready();
                    rally_stage = rally_dispatch(rally_stage);
                }
                status = (uint8_t)rally_dos_child_status();
                if (status) {
                    loader_error = 11 + status;
                    break;
                }
                if (loader_error || exiting)
                    break;
            }
            if (rally_get_video_mode() != 3)
                rally_set_video_mode(rally_previous_mode);
        }
    }
    print_result(loader_error);
    if (loader_error != 9)
        program_directory();
    return (uint8_t)loader_error;
}
