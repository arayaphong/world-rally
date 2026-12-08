#ifndef ROAD_GROUND_H
#define ROAD_GROUND_H

#include <stdint.h>

typedef uint16_t GroundWord __attribute__((aligned(1)));
typedef uint32_t GroundDword __attribute__((aligned(1)));

enum {
    SCREEN_WIDTH = 320, SCREEN_HEIGHT = 200, ROAD_ROWS = 199, ROW_BYTES = 14,
    FRAMEBUFFER = 0x665, ROW_TABLE = 0x54f38, EDGE_TABLE = 0x54338,
    ROAD_TEXTURES = 0x64546, SKY_SLOPE = 0x53534,
    CAMERA_SUBROW = 0x30fce, CAMERA_X = 0x30ff4, CAMERA_Y = 0x30ff8,
};

struct GroundRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

struct __attribute__((packed)) RoadRow {
    uint16_t surface[3];
    uint16_t texture_row;
    uint16_t width;
    int16_t left;
    uint16_t shade;
};

_Static_assert(sizeof(struct RoadRow) == ROW_BYTES, "LE row stride");

static inline uint16_t ground_read16(const uint8_t *base, unsigned offset)
{
    return *(const GroundWord *)(base + offset);
}

static inline uint32_t ground_read32(const uint8_t *base, unsigned offset)
{
    return *(const GroundDword *)(base + offset);
}

static inline void ground_write16(uint8_t *base, unsigned offset, uint16_t value)
{
    *(GroundWord *)(base + offset) = value;
}

static inline void ground_write32(uint8_t *base, unsigned offset, uint32_t value)
{
    *(GroundDword *)(base + offset) = value;
}

static inline uint8_t *ground_pointer(const uint8_t *base, unsigned offset)
{
    return (void *)(uintptr_t)ground_read32(base, offset);
}

#endif
