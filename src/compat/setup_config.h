#ifndef WRF_SETUP_CONFIG_H
#define WRF_SETUP_CONFIG_H

#include "module_abi.h"

#define WRF_SETUP_PATH "data/SETUP/SETUP.CFG"
/* The player's name. Without this file the game asks for it. */
#define WRF_PROFILE_PATH "data/profile.ini"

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
    SETUP_PAD_BINDINGS = 29, /* native only */
    SETUP_MUSIC_MUTED = 43, /* native only; zero in the retail file */
    SETUP_RUMBLE_DISABLED = 44, /* zero keeps rumble on for existing saves */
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

enum { SETUP_PAD_ACCELERATE, SETUP_PAD_BRAKE, SETUP_PAD_JUMP, SETUP_PAD_WEAPON, SETUP_PAD_COUNT };
/* An empty first slot must still mark this as a native map. */
enum { SETUP_PAD_UNBOUND = 0xff };

static inline const wrf_key *setup_pad_bindings(const uint8_t cfg[SETUP_SIZE])
{
    static const wrf_key defaults[SETUP_PAD_COUNT] = {WRF_PAD_RT, WRF_PAD_LT, WRF_PAD_A, WRF_PAD_X};
    /* DOS GrIP stores Set 1 scan codes here. Only native maps have bit 7 set. */
    return cfg[SETUP_PAD_BINDINGS] & 0x80 ? cfg + SETUP_PAD_BINDINGS : defaults;
}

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
