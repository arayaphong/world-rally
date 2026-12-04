#include <stdint.h>

static inline void vga_write(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a" (value), "Nd" (port) : "memory");
}

static inline uint8_t palette_byte(uint16_t offset)
{
    uint8_t value;
    __asm__ volatile ("movb (%1), %0" : "=q" (value) : "r" ((uint32_t)offset) : "memory");
    return value;
}

uint8_t __attribute__((regparm(3))) fade_write_palette(uint32_t source,
                                                        uint16_t first, uint16_t count)
{
    uint16_t offset = (uint16_t)source;
    const uint16_t stride = source >> 16 ? UINT16_MAX : 1;
    uint8_t blue;

    vga_write(0x3c6, 0xff);
    do {
        vga_write(0x3c8, (uint8_t)first);
        vga_write(0x3c9, palette_byte(offset) >> 2);
        offset += stride;
        vga_write(0x3c9, palette_byte(offset) >> 2);
        offset += stride;
        blue = palette_byte(offset);
        offset += stride;
        vga_write(0x3c9, blue >> 2);
        ++first;
    } while (--count != 0);

    // The far-call bridge performs the final shift to reproduce AL and CF.
    return blue;
}
