#include <stdint.h>

extern void inject_irq1(unsigned scan);
extern void inject_irq0(unsigned scan);

enum { SCAN_PREFIX = 0xb25, LAST_SCAN = 0x1481c, KEYS = 0xc03, KEY_COUNT = 128 };

int check_keyboard(uint8_t *image)
{
    volatile uint8_t *state = image;
    const uint8_t guard_low = state[KEYS - 1];
    const uint8_t guard_high = state[KEYS + KEY_COUNT];
    for (unsigned irq = 0; irq < 2; ++irq) {
        for (unsigned prefix = 0; prefix < 5; ++prefix) {
            for (unsigned scan = 0; scan <= 255; ++scan) {
                state[SCAN_PREFIX] = prefix;
                state[LAST_SCAN] = 0xff;
                for (unsigned key = 0; key < KEY_COUNT; ++key)
                    state[KEYS + key] = (uint8_t)(3 * key + 51);

                if (irq == 0)
                    inject_irq0(scan);
                else
                    inject_irq1(scan);

                unsigned remaining = 0;
                if (scan == 0xe0 && prefix == 0)
                    remaining = 1;
                else if (scan == 0x2a && prefix == 1)
                    remaining = 2;
                else if (scan == 0xe0 && prefix == 2)
                    remaining = 3;
                if (state[SCAN_PREFIX] != remaining)
                    return 20 + irq;
                if (state[LAST_SCAN] != (remaining ? 0xff : scan))
                    return 30 + irq;
                for (unsigned key = 0; key < KEY_COUNT; ++key) {
                    const uint8_t expected = !remaining && key == (scan % KEY_COUNT)
                        ? (scan < KEY_COUNT ? 0x80 : 0) : (uint8_t)(3 * key + 51);
                    if (state[KEYS + key] != expected)
                        return 40 + irq;
                }
                if (state[KEYS - 1] != guard_low || state[KEYS + KEY_COUNT] != guard_high)
                    return 50 + irq;
            }
        }
    }
    return 0;
}
