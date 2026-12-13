/* DOS parent for checking BOINK return state, including unsuccessful EXEC. */
#include "rally_runtime.h"

#ifndef PROBE_CHILD
#define PROBE_CHILD "C:\\WorldRal\\GO\\BOINK.EXE"
#endif

struct snapshot {
    uint8_t mode;
    uint8_t pic_master;
    uint8_t pic_slave;
    uint8_t timer_vector[4];
    uint8_t keyboard_vector[4];
    uint8_t irq7_vector[4];
    uint8_t handoff[RALLY_SHARED_SIZE];
};

static uint8_t state[RALLY_SHARED_SIZE];
static struct snapshot report;

static int dos_output(unsigned ax, unsigned bx, unsigned cx, const void *data)
{
    unsigned carry;
    __asm__ volatile ("int $0x21" : "+a"(ax), "+b"(bx), "+c"(cx), "+d"(data), "=@ccc"(carry)
                      : : "memory");
    return carry ? -1 : (int)(uint16_t)ax;
}

static int save(const char *name, const void *data, unsigned length)
{
    int handle = dos_output(0x3c00, 0, 0, name);
    if (handle < 0)
        return 0;
    int written = dos_output(0x4000, handle, length, data);
    dos_output(0x3e00, handle, 0, 0);
    return written == (int)length;
}

static int snapshot(const char *name)
{
    report.mode = rally_get_video_mode();
    __asm__ volatile ("inb $0x21,%%al" : "=a"(report.pic_master));
    __asm__ volatile ("inb $0xa1,%%al" : "=a"(report.pic_slave));
    rally_far_read(0, 4 * 8, report.timer_vector, sizeof(report.timer_vector));
    rally_far_read(0, 4 * 9, report.keyboard_vector, sizeof(report.keyboard_vector));
    rally_far_read(0, 4 * 15, report.irq7_vector, sizeof(report.irq7_vector));
    rally_far_read(0xa000, 0xfa00, report.handoff, sizeof(report.handoff));
    return save(name, &report, sizeof(report));
}

int rally_main(void)
{
    uint8_t use_text_mode = 0;
    int input = rally_dos_open("C:\\STATE.BIN");
    if (input < 0)
        return 32;
    int size = rally_dos_read(input, state, sizeof(state));
    rally_dos_close(input);
    if (size != sizeof(state))
        return 33;
    input = rally_dos_open("C:\\MODE.BIN");
    if (input >= 0) {
        rally_dos_read(input, &use_text_mode, sizeof(use_text_mode));
        rally_dos_close(input);
    }
    rally_bios_video_mode(use_text_mode ? 3 : 0x13);
    rally_far_write(0xa000, 0xfa00, state, sizeof(state));
    if (!snapshot("C:\\BEFORE.BIN"))
        return 34;
    if (rally_dos_chdir("C:\\WorldRal") < 0 || rally_dos_exec(PROBE_CHILD) < 0)
        return 35;
    uint16_t status = rally_dos_child_status();
    if (!save("C:\\RETURN.BIN", &status, sizeof(status)) || !snapshot("C:\\AFTER.BIN"))
        return 36;
    return 0;
}
