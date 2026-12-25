#include "setup_config.h"
#include "setup_keys.h"
#include <array>
#include <stdio.h>
#include <string.h>

static constexpr auto defaults = [] {
    /* Sound Blaster Pro and eight voices: SFX and music both start on. */
    std::array<uint8_t, SETUP_SIZE> cfg{SETUP_VERSION, 33, 32, 2, 7, 1, 34, 86, 0, 64, 255, 8, 100};
    constexpr uint8_t keys[] = {72, 80, 75, 77, 28, 54}, camera[] = {2, 3, 1, 1, 1, 1};
    for (unsigned i = 0; i < 6; ++i) {
        cfg[SETUP_BINDINGS + i] = cfg[SETUP_CONTROL_MAP + i] = keys[i];
        cfg[SETUP_CAMERA + i] = camera[i];
    }
    constexpr uint8_t actions[] = {4, 8, 1, 2, 16, 32}; /* 16-bit masks */
    for (unsigned i = 0; i < 6; ++i)
        cfg[SETUP_ACTION_MASKS + 2 * i] = actions[i];
    return cfg;
}();

int32_t setup_save(const wrf_host_v2 *host, const uint8_t cfg[SETUP_SIZE])
{
    if (!host->write_resource || cfg[0] != SETUP_VERSION)
        return 2;
    return host->write_resource(host->context, WRF_SETUP_PATH, cfg, SETUP_SIZE);
}

int32_t setup_apply_effect_volume(const wrf_host_v2 *host, const uint8_t cfg[SETUP_SIZE])
{
    if (host->struct_size < sizeof(wrf_host_with_effect_volume))
        return 0;
    const uint8_t volume = cfg[SETUP_EFFECT_VOLUME];
    return ((const wrf_host_with_effect_volume *)host)->set_effect_volume(host->context, volume > 100 ? 100 : volume);
}

int32_t setup_load(const wrf_host_v2 *host, uint8_t cfg[SETUP_SIZE])
{
    /* Read one byte past the record to distinguish a longer file from EOF. */
    uint8_t buffer[SETUP_SIZE + 1];
    uint32_t used = 0;
    while (used < sizeof(buffer)) {
        uint32_t count = 0;
        int32_t status = host->read_resource(host->context, WRF_SETUP_PATH, used,
                                             buffer + used, sizeof(buffer) - used, &count);
        if (status == -2 && used == 0) {
            memcpy(cfg, defaults.data(), SETUP_SIZE);
            return setup_save(host, cfg);
        }
        if (status)
            return status;
        if (!count)
            break;
        used += count;
    }
    if (used != SETUP_SIZE) {
        fprintf(stderr, WRF_SETUP_PATH ": expected %d bytes, read %u%s\n",
                SETUP_SIZE, used, used > SETUP_SIZE ? " or more" : "");
        return 2;
    }
    if (buffer[0] != SETUP_VERSION) {
        fprintf(stderr, WRF_SETUP_PATH ": expected version %d, got %u\n", SETUP_VERSION, buffer[0]);
        return 2;
    }
    const wrf_key *pad = setup_pad_bindings(buffer);
    for (unsigned i = 0; i < SETUP_PAD_COUNT; ++i) {
        if (pad[i] == SETUP_PAD_UNBOUND)
            continue;
        if (!setup_pad_label(pad[i]) || memchr(pad, pad[i], i)) {
            fprintf(stderr, WRF_SETUP_PATH ": invalid or duplicate joystick button %u at row %u\n",
                    pad[i], i + 1);
            return 2;
        }
    }
    memcpy(cfg, buffer, SETUP_SIZE);
    return 0;
}
