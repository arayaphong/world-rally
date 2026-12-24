#ifndef WRF_SETUP_KEYS_H
#define WRF_SETUP_KEYS_H

#include "module_abi.h"

/* SETUP.CFG and its localized key labels still use the original Set 1
   indices. Convert between those bytes and native keys at this boundary. */
static inline uint8_t setup_key_byte(wrf_key key)
{
    static const uint8_t bytes[WRF_KEY_COUNT] = {
        0, 72, 80, 75, 77, 28, 57, 1, 54,
        15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 29,
        30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
        44, 45, 46, 47, 48, 49, 50, 51, 52, 53,
        56, 58, 71, 73, 79, 81, 82, 83, 86
    };
    return key < WRF_KEY_COUNT ? bytes[key] : 0;
}

static inline wrf_key setup_key(uint8_t byte)
{
    if (!byte)
        return WRF_KEY_NONE;
    for (wrf_key key = WRF_KEY_UP; key < WRF_KEY_COUNT; ++key) {
        if (setup_key_byte(key) == byte)
            return key;
    }
    return WRF_KEY_NONE;
}

/* Only buttons with a label may be assigned to a driving action. */
static inline const char *setup_pad_label(wrf_key key)
{
    switch (key) {
    case WRF_PAD_A: return "a";
    case WRF_PAD_B: return "b";
    case WRF_PAD_X: return "x";
    case WRF_PAD_Y: return "y";
    case WRF_PAD_LB: return "lb";
    case WRF_PAD_RB: return "rb";
    case WRF_PAD_LT: return "lt";
    case WRF_PAD_RT: return "rt";
    default: return 0;
    }
}

#endif
