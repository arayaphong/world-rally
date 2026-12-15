#ifndef WRF_SETUP_KEYS_H
#define WRF_SETUP_KEYS_H

#include "module_abi.h"

/* SETUP.CFG and its localized key labels still use the original Set 1
   indices. Convert between those bytes and native keys at this boundary. */
static inline uint8_t setup_key_byte(wrf_key key)
{
    static const uint8_t bytes[WRF_KEY_COUNT] = {0, 72, 80, 75, 77, 28, 57, 1, 54};
    return key < WRF_KEY_COUNT ? bytes[key] : 0;
}

static inline wrf_key setup_key(uint8_t byte)
{
    for (wrf_key key = WRF_KEY_UP; key < WRF_KEY_COUNT; ++key) {
        if (setup_key_byte(key) == byte)
            return key;
    }
    return WRF_KEY_NONE;
}

#endif
