#include <stddef.h>
#include <stdint.h>

struct RoadGroundCar {
    uint8_t before_distance[0x24];
    int32_t distance;
    uint8_t before_slope[0x6c - 0x28];
    int32_t slope;
    uint32_t height;
};

struct RoadGroundRow {
    uint8_t before_height[2];
    int16_t height;
    uint8_t after_height[10];
} __attribute__((packed));

typedef uintptr_t RoadTrackEnd __attribute__((aligned(1)));

_Static_assert(offsetof(struct RoadGroundCar, distance) == 0x24, "LE distance offset");
_Static_assert(offsetof(struct RoadGroundCar, slope) == 0x6c, "LE slope offset");
_Static_assert(offsetof(struct RoadGroundCar, height) == 0x70, "LE ground height offset");
_Static_assert(sizeof(struct RoadGroundRow) == 14, "LE track row stride");
_Static_assert(offsetof(struct RoadGroundRow, height) == 2, "LE row height offset");

static int32_t row_height(uintptr_t row)
{
    return ((const struct RoadGroundRow *)row)->height;
}

static int32_t slope_between(int32_t difference)
{
    return (int32_t)((uint32_t)difference << 24) / 64;
}

uint32_t road_ground_update(struct RoadGroundCar *car, const uint8_t *base)
{
    const uintptr_t first = (uintptr_t)base + 0x684fe;
    const uintptr_t end = *(const RoadTrackEnd *)(base + 0x684f6);
    const uintptr_t stride = sizeof(struct RoadGroundRow);
    const int32_t position = car->distance;
    const int32_t remainder = position % 64;
    const uintptr_t row = first + (uintptr_t)(position / 64) * stride;
    const uintptr_t previous = row - stride;
    const uintptr_t next = row + stride;
    const int32_t current_height = row_height(row);
    const int32_t before_height = row_height((int32_t)previous < (int32_t)first ? end - stride : previous);
    const int32_t after_height = row_height((int32_t)next >= (int32_t)end ? first : next);

    /* The slope interpolation discards the high dword before IDIV. */
    const int32_t previous_slope = slope_between(current_height - before_height);
    const int32_t next_slope = slope_between(after_height - current_height);
    const uint32_t slope_change = (uint32_t)next_slope - (uint32_t)previous_slope;
    const int32_t slope_step = (int32_t)(slope_change * (uint32_t)remainder) / 64;
    car->slope = (int32_t)((uint32_t)previous_slope + (uint32_t)slope_step) >> 8;

    /* This path uses the full signed multiply and wraps at equality. */
    const uint32_t current_fixed = (uint32_t)current_height << 16;
    const uint32_t next_fixed = (uint32_t)row_height(next == end ? first : next) << 16;
    const int64_t height_step = (int64_t)(int32_t)(next_fixed - current_fixed) * remainder / 64;
    const uint32_t height = current_fixed + (uint32_t)height_step;
    car->height = height;
    return height;
}
