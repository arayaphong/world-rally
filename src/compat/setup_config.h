#ifndef WRF_SETUP_CONFIG_H
#define WRF_SETUP_CONFIG_H

#include "module_abi.h"

#define WRF_SETUP_PATH "data/SETUP/SETUP.CFG"

/* Offsets in the version 11 file. Keep unused bytes intact when saving. */
enum {
    SETUP_SIZE = 68,
    SETUP_VERSION = 11,
    SETUP_CARD = 1,
    SETUP_PORT = 2,
    SETUP_IRQ = 4,
    SETUP_DMA = 5,
    SETUP_RATE = 6,
    SETUP_MUSIC_VOLUME = 10,
    SETUP_VOICES = 11,
    SETUP_EFFECT_VOLUME = 12,
    SETUP_BINDINGS = 13,
    SETUP_CONTROL_MAP = 21,
    SETUP_MUSIC_MUTED = 43, /* native only; zero in the retail file */
    SETUP_ACTION_MASKS = 45,
    SETUP_CUP_UNLOCK = 57,
    SETUP_ROTATION = 59,
    SETUP_CAMERA = 60,
    SETUP_DEPTH = 61,
    SETUP_ROAD_MAPPING = 63,
    SETUP_DUST = 64,
    SETUP_LANGUAGE = 66,
    SETUP_KEYBOARD = 67
};

static inline int setup_effects_enabled(const uint8_t cfg[SETUP_SIZE])
{
    return cfg[SETUP_CARD] && cfg[SETUP_VOICES] && cfg[SETUP_EFFECT_VOLUME];
}

/* Music level to play, 0..255. The stored level survives switching music off. */
static inline uint8_t setup_music_volume(const uint8_t cfg[SETUP_SIZE])
{
    return cfg[SETUP_MUSIC_MUTED] ? 0 : cfg[SETUP_MUSIC_VOLUME];
}

#ifdef __cplusplus
extern "C" {
#endif
int32_t setup_load(const wrf_host_v2 *host, uint8_t cfg[SETUP_SIZE]);
/* Hosts without the effect volume extension keep playing at full level. */
int32_t setup_apply_effect_volume(const wrf_host_v2 *host, const uint8_t cfg[SETUP_SIZE]);
int32_t setup_save(const wrf_host_v2 *host, const uint8_t cfg[SETUP_SIZE]);
#ifdef __cplusplus
}
#endif
#endif
