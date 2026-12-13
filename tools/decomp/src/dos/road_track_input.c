#include <stdint.h>

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    CONFIG = 0x22ef9, CONFIG_BYTES = 68,
    VGA_SHARED = 0xafa00, VGA_BIAS = 0x155, STATE_MAGIC = 0x12345678, FALLBACK_COURSE = 0xfffffeffu,
    MAP_IO_ERROR = 0x681a5, MAP_LIMIT_ERROR = 0x681ac, COD_LIMIT_ERROR = 0x681b3,
    POS_LIMIT_ERROR = 0x681ba, OBJ_LIMIT_ERROR = 0x681c1, MAP_RESUME = 0x67fc0,
};

extern int road_track_check_access(const uint8_t *path);
extern int road_track_open(const uint8_t *path);
extern int road_track_read(uint8_t *buffer, uint32_t size);
extern void road_track_close(void);
extern uint32_t road_track_file_size(void);

void road_track_read_config(uint8_t *base, const uint8_t *path)
{
    if (!road_track_check_access(path) || !road_track_open(path))
        return;
    road_track_read(base + CONFIG, CONFIG_BYTES);
    road_track_close();
}

void road_track_apply_config(uint8_t *base)
{
    const uint8_t *config = base + CONFIG;
    base[0x220da] = config[10];
    base[0x82683] = config[1];
    *(LeWord *)(base + 0x82685) = *(const LeWord *)(config + 2);
    base[0x82689] = config[4];
    base[0x8268b] = config[5];
    *(LeWord *)(base + 0x82687) = *(const LeWord *)(config + 6);
    unsigned channels = config[8] ? 4 : 0;
    *(LeDword *)(base + 0x8269d) = channels;
    *(LeDword *)(base + 0x826a1) = config[11];
    if (channels + config[11] == 0)
        base[0x82683] = 0;
    if (base[0x82683]) {
        if (config[9] <= 64)
            for (unsigned channel = 0; channel < channels; ++channel)
                base[0x82e2e + channel * 0x4a] = config[9];
        *(LeDword *)(base + 0x82699) = config[12];
    }

    for (unsigned i = 0; i < 6; ++i)
        base[0x52914 + i] = config[13 + i];
    if (*(const LeDword *)(base + 0x219f0) == 1) {
        base[0x21045] = 0;
        for (unsigned i = 0; i < 12; ++i)
            base[0x21a20 + i] = config[21 + i];
    } else {
        for (unsigned i = 0; i < 9; ++i)
            base[0x21045 + 2 * i] = config[20 + i];
        *(LeWord *)(base + 0x2107b) = *(const LeWord *)(config + 33);
        *(LeWord *)(base + 0x21081) = *(const LeWord *)(config + 35);
        *(LeWord *)(base + 0x2107d) = *(const LeWord *)(config + 37);
        *(LeWord *)(base + 0x21083) = *(const LeWord *)(config + 39);
        *(LeWord *)(base + 0x2107f) = *(const LeWord *)(config + 41);
        *(LeWord *)(base + 0x21085) = *(const LeWord *)(config + 43);
    }

    base[0x481ce] = config[59];
    base[0x481cf] = config[60];
    *(LeDword *)(base + 0x481d0) = config[61];
    base[0x28bf8] = config[62];
    *(LeDword *)(base + 0x531b5) = config[63];
    *(LeDword *)(base + 0x24004) = config[64];
    *(LeDword *)(base + 0x14204) = config[65];
}

uint32_t road_track_receive_course(uint8_t *base)
{
    base[0x59e77] = 0;
    uint32_t address = VGA_SHARED - *(const LeDword *)(base + VGA_BIAS);
    const volatile uint8_t *state = (const void *)(uintptr_t)address;
    uint32_t course = FALLBACK_COURSE;
    if (*(const volatile LeDword *)(state + 0xd3) == STATE_MAGIC)
        course = *(const volatile LeDword *)(state + 0xc7);
    *(LeDword *)(base + 0x593da) = course;
    return course;
}

static unsigned read_asset(uint8_t *base, unsigned path, unsigned destination, int32_t max_size, unsigned too_big)
{
    if (!road_track_open(base + path))
        return MAP_IO_ERROR;
    uint32_t size = road_track_file_size();
    if ((int32_t)size > max_size)
        return too_big;
    if (!road_track_read(base + destination, size))
        return MAP_IO_ERROR;
    road_track_close();
    return 0;
}

uintptr_t road_track_load_files(uint8_t *base)
{
    unsigned next = read_asset(base, 0x68452, 0x684fe, 0x20cf, MAP_LIMIT_ERROR);
    if (!next)
        next = read_asset(base, 0x68472, 0x4a31e, 0x11ff, COD_LIMIT_ERROR);
    if (!next)
        next = read_asset(base, 0x68462, 0x4b51e, 0x07cf, POS_LIMIT_ERROR);
    if (!next)
        next = read_asset(base, 0x68482, 0x6a5ce, 0x3800, OBJ_LIMIT_ERROR);
    return (uintptr_t)(base + (next ? next : MAP_RESUME));
}
