#include <stddef.h>
#include <stdint.h>

struct RoadHudCar {
    uint8_t before_speed[0x2c];
    uint32_t speed;
    uint8_t before_drag[0x40 - 0x30];
    uint32_t drag;
    uint8_t before_lap[0xa2 - 0x44];
    uint16_t lap, lap_status;
    uint8_t before_distance[0xc8 - 0xa6];
    uint32_t distance;
    uint8_t before_timing[0xd4 - 0xcc];
    uint32_t total_time, lap_time;
    uint8_t before_best_time[4];
    uint32_t best_time;
};

struct RoadHudState {
    uint16_t lap, lap_status;
    uint32_t distance;
    int32_t speed;
    uint16_t rank;
    uint32_t total_time, lap_time, best_time;
} __attribute__((packed));

struct RoadHudRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

enum { SPEED_DIVISOR = 0xdbd };

_Static_assert(offsetof(struct RoadHudCar, lap) == 0xa2, "LE car lap");
_Static_assert(offsetof(struct RoadHudCar, best_time) == 0xe0, "LE car best time");
_Static_assert(offsetof(struct RoadHudState, rank) == 0x0c, "LE HUD rank");
_Static_assert(offsetof(struct RoadHudState, total_time) == 0x0e, "LE HUD timing");
_Static_assert(sizeof(struct RoadHudState) == 0x1a, "LE HUD block size");

void road_hud_publish(const struct RoadHudCar *car, struct RoadHudState *hud, struct RoadHudRegisters *regs)
{
    hud->total_time = car->total_time;
    hud->lap_time = car->lap_time;
    hud->best_time = car->best_time;
    hud->distance = car->distance;
    hud->lap = car->lap;
    hud->lap_status = car->lap_status >> 8;

    /* The original SUB wraps to 32 bits before the signed division. */
    int32_t net_speed = car->speed - car->drag;
    int32_t speed = net_speed / SPEED_DIVISOR;
    hud->speed = speed;
    regs->eax = speed;
    regs->ebx = SPEED_DIVISOR;
    regs->edx = net_speed % SPEED_DIVISOR;
}
