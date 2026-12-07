#include <stddef.h>
#include <stdint.h>

struct RoadLapCar {
    uint8_t before_distance[0x24];
    uint32_t distance;
    uint8_t before_lap[0xa2 - 0x28];
    uint16_t lap;
    uint8_t before_flags[0xcc - 0xa4];
    uint32_t flags;
    uint8_t before_timing[4];
    uint32_t total_ticks, lap_ticks;
    uint8_t before_best[4];
    uint32_t best_ticks, finish_rank;
    uint8_t before_bonus[0x110 - 0xe8];
    uint32_t last_bonus;
    uint8_t before_effect[0x134 - 0x114];
    uint16_t effect, pitch, pan, level;
    uint8_t tail[0x148 - 0x13c];
};

struct RoadRankEntry {
    const struct RoadLapCar *car;
    uint32_t distance;
};

/* Layout of the i386 PUSHAD frame used at the two points of entry. */
struct RoadLapRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    CARS = 8, PLAYER = 2,
    TRACK_END = 0x684f6, TRACK = 0x684fe, RANKING = 0x5c364,
    LAP_LIMIT = 0x5954e, RACE_STATUS = 0x59552, DELTA = 0x14200,
};

_Static_assert(sizeof(struct RoadLapCar) == 0x148, "LE car stride");
_Static_assert(offsetof(struct RoadLapCar, lap) == 0xa2, "LE lap");
_Static_assert(offsetof(struct RoadLapCar, flags) == 0xcc, "LE flags");
_Static_assert(offsetof(struct RoadLapCar, total_ticks) == 0xd4, "LE timing");
_Static_assert(offsetof(struct RoadLapCar, finish_rank) == 0xe4, "LE finish rank");
_Static_assert(offsetof(struct RoadLapCar, last_bonus) == 0x110, "LE last bonus");
_Static_assert(offsetof(struct RoadLapCar, effect) == 0x134, "LE lap effect");
_Static_assert(sizeof(struct RoadRankEntry) == 8, "LE ranking entry");

static uint32_t track_length(int32_t bytes, struct RoadLapRegisters *regs)
{
    regs->ebx = 14;
    regs->edx = bytes % 14;
    return (uint32_t)(bytes / 14) * 64u;
}

void road_rank_update(uint8_t *base, struct RoadLapRegisters *regs)
{
    int32_t bytes = *(const LeDword *)(base + TRACK_END) - (uintptr_t)(base + TRACK);
    uint32_t length = track_length(bytes, regs);
    const struct RoadLapCar *cars = (const void *)(base + 0x4f698);
    struct RoadRankEntry *rank = (void *)(base + RANKING);

    /* The original initialization writes the first score repeatedly. */
    rank[0].distance = UINT32_MAX;
    for (unsigned i = 0; i < CARS; ++i) {
        uint32_t score = (uint32_t)(int32_t)(int16_t)cars[i].lap * length + cars[i].distance;
        unsigned at = 0;
        while (at < CARS - 1 && (int32_t)score <= (int32_t)rank[at].distance)
            ++at;
        for (unsigned j = CARS - 1; j > at; --j) {
            rank[j] = rank[j - 1];
            regs->ebx = rank[j].distance;
        }
        rank[at] = (struct RoadRankEntry){&cars[i], score};
        regs->edi = (uintptr_t)&rank[at];
    }

    unsigned place = 0;
    const struct RoadLapCar *car = rank[0].car;
    while (!(car->flags & PLAYER) && ++place < CARS)
        car = rank[place].car;
    regs->ecx = CARS - place;
    regs->ebp = length;
    regs->esi = (uintptr_t)(rank + place);
    uint32_t hud_rank = car->finish_rank;
    if (hud_rank == UINT32_MAX) {
        hud_rank = place;
        regs->esi = place * 8;
        regs->edx = 0;
        regs->ebx = 8;
    }
    *(LeWord *)(base + 0x6806c) = (uint16_t)hud_rank;
    regs->eax = hud_rank;
}

static void cross_line(struct RoadLapCar *car, uint8_t *base, uint32_t length, uint16_t limit,
                       uint32_t flags, struct RoadLapRegisters *regs)
{
    if ((flags & PLAYER) && car->lap != 0 && car->lap != limit) {
        car->effect = 0x23;
        car->pitch = 0x1ac;
        car->pan = 0;
        car->level = 0x1c;
    }
    car->last_bonus = UINT32_MAX;
    ++car->lap;
    car->distance -= length;
    regs->eax = car->lap_ticks;
    if (car->lap != 1 && (car->best_ticks == 0 || (int32_t)car->best_ticks > (int32_t)car->lap_ticks)) {
        if (flags & PLAYER)
            *(LeDword *)(base + 0x49dc5) = 0x15e;
        car->best_ticks = car->lap_ticks;
    }
    car->lap_ticks = 0;
    if (flags & PLAYER) {
        regs->ebx = limit;
        if (car->lap == limit)
            *(LeDword *)(base + 0x5266a) = 0x8c;
    }
}

void road_lap_update(struct RoadLapCar *car, uint32_t flags, uint8_t *base, struct RoadLapRegisters *regs)
{
    uint32_t length = track_length((int32_t)regs->eax, regs);
    uint16_t limit = *(const LeWord *)(base + LAP_LIMIT);
    regs->eax = length;
    if ((int32_t)car->distance >= (int32_t)length)
        cross_line(car, base, length, limit, flags, regs);

    if (*(const LeWord *)(base + RACE_STATUS) != 2) {
        regs->ebx = limit;
        if ((int16_t)car->lap > (int16_t)limit) {
            if (car->finish_rank == UINT32_MAX) {
                const struct RoadRankEntry *rank = (const void *)(base + RANKING);
                unsigned place = 0;
                while (place < CARS && rank[place].car != car)
                    ++place;
                car->finish_rank = place;
                regs->eax = place;
                regs->ecx = CARS - place;
                regs->ebx = (uintptr_t)(rank + place);
            }
            return;
        }
    }
    if (car->lap != 0) {
        uint32_t delta = *(const LeDword *)(base + DELTA);
        car->total_ticks += delta;
        car->lap_ticks += delta;
        regs->eax = delta;
    }
}
