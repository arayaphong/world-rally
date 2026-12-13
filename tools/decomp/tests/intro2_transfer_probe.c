#include <stdint.h>

extern void transfer_in(void);
extern void transfer_out(void);

int check_transfer(uint8_t *image)
{
    enum { SHARED_BYTES = 219, ADJUSTMENT = 0x79e, SHARED = 0x2ec60 };
    typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));
    uint8_t vga[SHARED_BYTES + 2];
    uint8_t *state = image + SHARED;
    Unaligned32 *adjustment = (Unaligned32 *)(image + ADJUSTMENT);
    const uint8_t after_state = state[SHARED_BYTES];
    *adjustment = 0xafa00 - (uintptr_t)(vga + 1);
    vga[0] = 0xa1;
    vga[SHARED_BYTES + 1] = 0xa2;
    state[-1] = 0xb1;
    for (unsigned byte = 0; byte < SHARED_BYTES; ++byte) {
        vga[byte + 1] = 37 * byte + 8;
        state[byte] = 0x45;
    }
    transfer_in();
    for (unsigned byte = 0; byte < SHARED_BYTES; ++byte) {
        if (state[byte] != (uint8_t)(37 * byte + 8) || state[byte] != vga[byte + 1])
            return 31;
        state[byte] = 77 * byte + 19;
    }
    if (state[-1] != 0xb1 || state[SHARED_BYTES] != after_state)
        return 32;
    transfer_out();
    for (unsigned byte = 0; byte < SHARED_BYTES; ++byte) {
        if (vga[byte + 1] != (uint8_t)(77 * byte + 19) || state[byte] != vga[byte + 1])
            return 33;
    }
    if (vga[0] != 0xa1 || vga[SHARED_BYTES + 1] != 0xa2)
        return 34;
    return 0;
}
