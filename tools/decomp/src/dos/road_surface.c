#include <stddef.h>
#include <stdint.h>

struct RoadSurfaceCar {
    uint8_t before_distance[0x24];
    uint32_t distance;
    uint8_t before_speed[4];
    uint32_t speed, rate, base_limit, base_rate, limit;
    uint8_t before_lateral[4];
    int32_t lateral;
    uint8_t before_height[0x60 - 0x48];
    uint32_t height;
    uint8_t before_slope[0x6c - 0x64];
    int32_t slope;
    uint32_t ground_height;
    uint8_t before_height_offset[4];
    uint32_t height_offset, height_correction;
    uint8_t before_surface_id[0xac - 0x80];
    uint16_t surface_id;
    uint8_t before_vertical_effect[0xc4 - 0xae];
    uint32_t vertical_effect;
    uint8_t before_flags[4];
    uint32_t flags;
    uint8_t before_boost[0x118 - 0xd0];
    int16_t boost;
    uint8_t before_edge_timer[0x13c - 0x11a];
    uint32_t edge_timer, edge_phase, edge_pulse;
};

struct RoadSurfaceRow {
    uint8_t before_codes[4];
    uint16_t left, center, right;
    uint8_t after_codes[4];
} __attribute__((packed));

struct RoadSurfaceDescriptor {
    int32_t factor;
    uint8_t before_id[4];
    uint16_t id;
    uint8_t before_type[6];
    uint16_t type;
    uint8_t before_edge_timer[10];
    uint16_t edge_timer;
    uint8_t after_edge_timer[2];
} __attribute__((packed));

_Static_assert(offsetof(struct RoadSurfaceCar, distance) == 0x24, "LE distance offset");
_Static_assert(offsetof(struct RoadSurfaceCar, speed) == 0x2c, "LE speed offset");
_Static_assert(offsetof(struct RoadSurfaceCar, limit) == 0x3c, "LE speed limit offset");
_Static_assert(offsetof(struct RoadSurfaceCar, lateral) == 0x44, "LE lateral offset");
_Static_assert(offsetof(struct RoadSurfaceCar, height) == 0x60, "LE height offset");
_Static_assert(offsetof(struct RoadSurfaceCar, slope) == 0x6c, "LE slope offset");
_Static_assert(offsetof(struct RoadSurfaceCar, height_correction) == 0x7c, "LE height correction offset");
_Static_assert(offsetof(struct RoadSurfaceCar, surface_id) == 0xac, "LE surface ID offset");
_Static_assert(offsetof(struct RoadSurfaceCar, vertical_effect) == 0xc4, "LE vertical effect offset");
_Static_assert(offsetof(struct RoadSurfaceCar, flags) == 0xcc, "LE flags offset");
_Static_assert(offsetof(struct RoadSurfaceCar, boost) == 0x118, "LE boost offset");
_Static_assert(offsetof(struct RoadSurfaceCar, edge_timer) == 0x13c, "LE surface timer offset");
_Static_assert(sizeof(struct RoadSurfaceCar) == 0x148, "LE car stride");
_Static_assert(sizeof(struct RoadSurfaceRow) == 14, "LE track row stride");
_Static_assert(sizeof(struct RoadSurfaceDescriptor) == 0x20, "LE surface descriptor stride");
_Static_assert(offsetof(struct RoadSurfaceDescriptor, edge_timer) == 0x1c, "LE descriptor timer offset");

static uint32_t scale_surface(int32_t factor, uint32_t raw)
{
    /* The LE IMUL followed by MOV AX,DX and ROL returns product bits 16..47. */
    return (uint32_t)((uint64_t)((int64_t)factor * (int32_t)raw) >> 16);
}

const struct RoadSurfaceDescriptor *road_surface_update(struct RoadSurfaceCar *car, uint8_t *base)
{
    const uint32_t accelerate = UINT32_C(0x20000000);
    const struct RoadSurfaceRow *rows = (const void *)(base + 0x684fe);
    const struct RoadSurfaceRow *row = &rows[car->distance >> 6];
    uint16_t code = row->center;
    if (car->lateral < -400)
        code = row->left;
    if (car->lateral > 400)
        code = row->right;

    const struct RoadSurfaceDescriptor *surfaces = (const void *)(base + 0x4d296);
    const struct RoadSurfaceDescriptor *surface = &surfaces[code >> 1];
    uint32_t flags = car->flags;
    if (surface->edge_timer && (flags & UINT32_C(0x00020000)))
        car->edge_timer = surface->edge_timer;
    if ((int32_t)car->edge_timer <= 0) {
        car->edge_pulse = 0;
    } else {
        uint32_t delta = *(const uint32_t *)(base + 0x14200);
        if (car->lateral >= -380 && car->lateral <= 380)
            car->edge_timer = 0;
        car->edge_timer -= delta;
        uint32_t phase = car->edge_phase + delta;
        if ((int32_t)phase >= 3) {
            phase = 0;
            car->edge_pulse = ~car->edge_pulse;
        }
        car->edge_phase = phase;
    }

    uint32_t height = car->height + car->height_offset - car->height_correction;
    car->vertical_effect = ((int32_t)height < -0x3e0000 || surface->type == 2)
                               ? UINT32_C(0xff240000) : 0;
    int grounded = (int32_t)(height - car->ground_height) < 0x20000;
    base[0x50685] = (uint8_t)grounded;
    if (!grounded)
        surface = (const void *)(base + 0x4d276);

    car->surface_id = surface->id;
    uint32_t limit = scale_surface(surface->factor, car->base_limit);
    uint32_t rate = scale_surface(surface->factor, car->base_rate);
    if (car->boost > 0) {
        limit += limit >> 2;
        rate += rate;
    }
    if (grounded) {
        limit -= (uint32_t)(car->slope >> 1);
        int32_t adjustment = car->slope >> 8;
        if (flags & accelerate)
            rate -= (uint32_t)adjustment;
        else
            rate += (uint32_t)adjustment;
    }
    if (base[0x5cac0] == 0 && (flags & 1u)) {
        /* Truncate signed 90/100 without overflowing the 32-bit intermediate. */
        int32_t signed_limit = (int32_t)limit;
        limit = (uint32_t)((signed_limit / 10) * 9 + ((signed_limit % 10) * 9) / 10);
    }
    car->limit = limit;
    car->rate = rate;
    if ((int32_t)car->speed > (int32_t)limit) {
        car->speed -= rate;
        car->flags = flags & ~accelerate;
    }
    return surface;
}
