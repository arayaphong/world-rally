/* DOS parent for a direct BOINK EXEC at the same VGA and shared-state boundary as RALLY. */
#include <stdbool.h>

#include "rally_runtime.h"

enum { WIDTH = 320, HEIGHT = 200, PALETTE = 768, CHUNK = 256 };
static uint8_t state[RALLY_SHARED_SIZE];
static uint8_t block[PALETTE];

static int dos_output(unsigned ax, unsigned bx, unsigned cx, const void *data)
{
    unsigned carry;
    __asm__ volatile ("int $0x21" : "+a"(ax), "+b"(bx), "+c"(cx), "+d"(data), "=@ccc"(carry)
                      : : "memory");
    return carry ? -1 : (int)(uint16_t)ax;
}

static void read_dac(void)
{
    __asm__ volatile ("outb %%al,%%dx" : : "a"(0), "d"(0x3c7));
    for (unsigned i = 0; i < PALETTE; ++i)
        __asm__ volatile ("inb %%dx,%%al" : "=a"(block[i]) : "d"(0x3c9));
}

static int save_frame(void)
{
    int output = dos_output(0x3c00, 0, 0, "C:\\FRAME.BIN");
    if (output < 0)
        return 0;
    read_dac();
    int success = dos_output(0x4000, output, PALETTE, block) == PALETTE;
    for (unsigned p = 0; success && p < WIDTH * HEIGHT; p += CHUNK) {
        rally_far_read(0xa000, p, block, CHUNK);
        success = dos_output(0x4000, output, CHUNK, block) == CHUNK;
    }
    dos_output(0x3e00, output, 0, 0);
    return success;
}

static bool retracing(void)
{
    uint8_t vga_status;
    __asm__ volatile ("inb %%dx,%%al" : "=a"(vga_status) : "d"(0x3da));
    return (vga_status & 8) != 0;
}

static void hold_capture_tail(void)
{
    int signal = rally_dos_open("C:\\AVCAP.DAT");
    if (signal < 0)
        return;
    rally_dos_close(signal);
    /* Keep the same capture dimensions until DOSBox's audio buffer drains. */
    for (unsigned frame = 0; frame < 20; ++frame) {
        while (retracing())
            ;
        while (!retracing())
            ;
    }
}

int rally_main(void)
{
    int input = rally_dos_open("C:\\STATE.BIN");
    if (input < 0)
        return 32;
    int size = rally_dos_read(input, state, sizeof(state));
    rally_dos_close(input);
    if (size != sizeof(state))
        return 33;
    rally_bios_video_mode(0x13);
    rally_far_write(0xa000, 0xfa00, state, sizeof(state));
    if (rally_dos_chdir("C:\\WorldRal") < 0 || rally_dos_exec("C:\\WorldRal\\GO\\BOINK.EXE") < 0)
        return 34;
    unsigned status = rally_dos_child_status();
    if (status)
        return status;
    if (rally_get_video_mode() != 0x13)
        return 35;
    rally_far_read(0xa000, 0xfa00, block, sizeof(state));
    for (unsigned i = 0; i < sizeof(state); ++i) {
        if (block[i] != state[i])
            return 36;
    }
    if (!save_frame())
        return 37;
    hold_capture_tail();
    rally_bios_video_mode(3);
    return 0;
}
