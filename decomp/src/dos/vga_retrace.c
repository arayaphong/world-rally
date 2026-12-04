#include <stdint.h>

static inline uint8_t read_status(uint16_t port)
{
    uint8_t status;
    __asm__ volatile ("inb %w1, %0" : "=a" (status) : "d" (port));
    return status;
}

/* Poll the active CRT controller until vertical retrace begins and then ends. */
void __attribute__((regparm(1))) vga_wait_retrace(uint16_t crtc_base)
{
    const uint16_t port = (crtc_base & 0xff00) | (uint8_t)(crtc_base + 6);
    const uint8_t retrace = 0x08;
    while (!(read_status(port) & retrace)) {
    }
    while (read_status(port) & retrace) {
    }
}
