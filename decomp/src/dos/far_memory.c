#include <stdint.h>

/* The adapter loads ES with the destination segment and FS with the source. */
void __attribute__((regparm(3))) dos_far_fill(uint16_t destination, uint8_t value,
                                             uint16_t count, int step)
{
    const uint16_t word = (uint16_t)(value * 0x101u);
    for (unsigned remaining = count / 2; remaining != 0; --remaining) {
        __asm__ volatile ("movw %w[value], %%es:(%k[offset])"
                          :: [value] "r" (word), [offset] "r" ((uint32_t)destination) : "memory");
        destination = (uint16_t)(destination + step);
    }
    if (count & 1) {
        __asm__ volatile ("movb %b[value], %%es:(%k[offset])"
                          :: [value] "q" (value), [offset] "r" ((uint32_t)destination) : "memory");
    }
}

void __attribute__((regparm(3))) dos_far_copy(uint16_t destination, uint16_t source,
                                             uint16_t count, int step)
{
    for (unsigned remaining = count / 2; remaining != 0; --remaining) {
        uint16_t word;
        __asm__ volatile ("movw %%fs:(%k[offset]), %w[value]"
                          : [value] "=r" (word) : [offset] "r" ((uint32_t)source) : "memory");
        __asm__ volatile ("movw %w[value], %%es:(%k[offset])"
                          :: [value] "r" (word), [offset] "r" ((uint32_t)destination) : "memory");
        source = (uint16_t)(source + step);
        destination = (uint16_t)(destination + step);
    }
    if (count & 1) {
        uint8_t byte;
        __asm__ volatile ("movb %%fs:(%k[offset]), %b[value]"
                          : [value] "=q" (byte) : [offset] "r" ((uint32_t)source) : "memory");
        __asm__ volatile ("movb %b[value], %%es:(%k[offset])"
                          :: [value] "q" (byte), [offset] "r" ((uint32_t)destination) : "memory");
    }
}
