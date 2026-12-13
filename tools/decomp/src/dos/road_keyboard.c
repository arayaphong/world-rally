#include <stdint.h>

struct RoadKeyboardResult {
    uint32_t flags;
    uint32_t left_mask;
    uint32_t right_mask;
    uint32_t last_scan;
};

void road_keyboard_read(uint32_t flags, const volatile uint8_t bindings[6],
                        const volatile uint8_t key_down[256],
                        const volatile int16_t *steering,
                        const volatile uint16_t *action_locked,
                        struct RoadKeyboardResult *result)
{
    if (key_down[bindings[0]])
        flags |= UINT32_C(0x20000000);
    if (key_down[bindings[1]])
        flags |= UINT32_C(0x10000000);

    uint32_t left = UINT32_C(0x80000000);
    uint32_t right = UINT32_C(0x40000000);
    if (*steering > 0) {
        left = UINT32_C(0x40000000);
        right = UINT32_C(0x80000000);
    }
    if (key_down[bindings[2]])
        flags |= left;
    if (key_down[bindings[3]])
        flags |= right;

    if (key_down[bindings[4]] && *action_locked == 0)
        flags |= UINT32_C(0x08000000);
    uint8_t last = bindings[5];
    if (key_down[last])
        flags |= UINT32_C(0x00010000);

    *result = (struct RoadKeyboardResult){flags, left, right, last};
}
