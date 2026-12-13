#include <stdint.h>
#include "dos_le.h"

typedef uint32_t U32 __attribute__((aligned(1), may_alias));
#define W(off) (*(U32 *)(im + (off)))
enum { Skip = 0xffffffffu };
extern void call_game_frame(void);

/* All fields are LE dwords in NAV.IN. Skip in a seed field carries forward
 * the previous tick's state. Inputs are installed anew on every tick. */
struct seed {
    uint32_t keys, grip_mode, grip, joystick, ticks;
    uint32_t row, idle, up_latch, down_latch, accept_latch;
    uint32_t leaving, delay, state, fade, choice;
};

static void fail(void)
{
    dos_call(0x4c5b, 0, 0, 0);
    __builtin_unreachable();
}

static void save(int fd, const void *data, unsigned n)
{
    if (dos_call(0x4000, fd, n, data) != (int)n)
        fail();
}

static void sample(uint8_t *im, int fd)
{
    const uint8_t *vga = (const uint8_t *)(uintptr_t)(0xa0000u - W(0x85d));
    uint32_t header[] = {W(0x69b), W(0x67b), W(0x683), W(0x687), W(0x68b), W(0x68f),
                         W(0x67f), W(0x697), W(0x23e1c), W(0x6a3), W(0x693),
                         im[0x23208], im[0x2320a]};
    uint8_t dac[768];
    __asm__ volatile ("outb %0,%w1" : : "a"((uint8_t)0), "d"(0x3c7));
    uint8_t *out = dac;
    unsigned count = sizeof(dac);
    __asm__ volatile ("rep insb" : "+D"(out), "+c"(count) : "d"(0x3c9) : "memory");
    save(fd, header, sizeof(header));
    save(fd, im + 0x2480d, 219);
    save(fd, vga + 64000, 219);
    save(fd, dac, sizeof(dac));
    save(fd, vga, 64000);
    save(fd, (const void *)(uintptr_t)W(0xd44), 64000);
}

#define SET(off, field) do { if (s.field != Skip) W(off) = s.field; } while (0)

void exercise_menu(uint8_t *im, const uint8_t *output, const uint8_t *input)
{
    int in = dos_call(0x3d00, 0, 0, input), out = dos_call(0x3c00, 0, 0, output);
    if (in < 0 || out < 0)
        fail();
    sample(im, out);
    struct seed s;
    for (;;) {
        int n = dos_call(0x3f00, in, sizeof(s), &s);
        if (n == 0)
            break;
        if (n != sizeof(s))
            fail();
        /* IRQ0 consults the live GrIP mode and driver entry. Mask interrupts
         * while injecting a logical controller so it cannot call hardware
         * for a driver the fixture never installed. Restore before DOS I/O. */
        uint32_t flags, driver = W(0x220cc);
        __asm__ volatile ("pushfl; popl %0; cli" : "=r"(flags) : : "cc", "memory");
        W(0x693) = 0;
        im[0x23208] = im[0x2320a] = 0;
        im[0xd0a] = (s.keys & 1) != 0;
        im[0xd12] = (s.keys & 2) != 0;
        im[0xcde] = (s.keys & 4) != 0;
        im[0xcfb] = (s.keys & 8) != 0;
        im[0xcc3] = (s.keys & 16) != 0;
        W(0x220cc) = s.grip_mode;
        W(0x220d4) = s.grip;
        im[0x2173d] = s.joystick;
        im[0x2173e] = s.joystick >> 8;
        W(0x148dc) = s.ticks;
        SET(0x69b, row);
        SET(0x67b, idle);
        SET(0x683, up_latch);
        SET(0x687, down_latch);
        SET(0x68b, accept_latch);
        SET(0x68f, leaving);
        SET(0x67f, delay);
        SET(0x697, state);
        SET(0x23e1c, fade);
        SET(0x6a3, choice);
        call_game_frame();
        W(0x220cc) = driver;
        __asm__ volatile ("pushl %0; popfl" : : "r"(flags) : "cc", "memory");
        sample(im, out);
    }
    dos_call(0x3e00, in, 0, 0);
    dos_call(0x3e00, out, 0, 0);
    /* Complete via START's own loop and normal cleanup, skipping a fresh tick. */
    W(0x693) = im[0x2320a] = 1;
    im[0x23208] = 0;
}
