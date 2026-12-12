#ifndef WRF_MODULE_ABI_H
#define WRF_MODULE_ABI_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define WRF_SCENE_ABI_V1 1u
#define WRF_FRAME_WIDTH 320u
#define WRF_FRAME_HEIGHT 200u
#define WRF_PALETTE_BYTES 768u

/* Owned by the runner. The bytes use the existing RALLY scene handoff layout. */
typedef struct wrf_state_v1 {
    uint8_t bytes[219];
} wrf_state_v1;

enum wrf_scene_action {
    WRF_CONTINUE = 0, WRF_RELOAD = 1, WRF_FINISH = 2
};

typedef struct wrf_result_v1 {
    uint32_t action;
    uint32_t next_scene;
} wrf_result_v1;

/* Calls are synchronous on the scene thread. Data pointers are borrowed for
   one call. Return 0 on success or a nonzero error code. Paths are relative
   to the installation root. An EOF read succeeds with zero bytes. */
typedef struct wrf_host_v1 {
    uint32_t abi_version;
    uint32_t struct_size;
    void *context;
    int32_t (*read_resource)(void *context, const char *path, uint64_t offset,
                             uint8_t *out, uint32_t capacity, uint32_t *bytes_read);
    /* 64,000 palette indices in row order and 256 RGB triplets in 0..255. */
    int32_t (*present_frame)(void *context, const uint8_t *indices, const uint8_t *palette_rgb);
    /* One Set 1 scan byte, or has_key=0 when no byte is queued. */
    int32_t (*poll_key)(void *context, uint8_t *scan, uint32_t *has_key);
    int32_t (*submit_pcm)(void *context, uint32_t rate_hz,
                          const uint8_t *mono_u8, uint32_t sample_count);
    /* Optional v1 extensions. Modules using these check struct_size at entry. */
    int32_t (*write_resource)(void *context, const char *path, const uint8_t *data, uint32_t size);
    int32_t (*set_track)(void *context, uint32_t cd_track, uint32_t volume);
    int32_t (*set_engine)(void *context, uint32_t speed_kmh, uint32_t throttle);
    int32_t (*play_effect)(void *context, uint32_t mod_instrument);
} wrf_host_v1;

typedef struct wrf_scene_v1 {
    uint32_t abi_version;
    uint32_t struct_size;
    int32_t (*enter)(const wrf_host_v1 *host, wrf_state_v1 *state, uint32_t scene_id);
    int32_t (*update)(const wrf_host_v1 *host, wrf_state_v1 *state, wrf_result_v1 *result);
    void (*leave)(const wrf_host_v1 *host, wrf_state_v1 *state);
} wrf_scene_v1;

/* The descriptor and function addresses are valid until the runner unloads
   the library. No scene may retain host or state pointers after leave.
   Module callbacks must not throw exceptions across the C ABI. */
const wrf_scene_v1 *wrf_get_scene(void);

#ifdef __cplusplus
}
#endif
#endif
