#include <stddef.h>
#include <stdint.h>

struct RoadResultCar {
    uint8_t before_distance[0x24];
    uint32_t distance;
    uint8_t before_lap[0xa2 - 0x28];
    uint16_t lap;
    uint8_t before_type[0xb6 - 0xa4];
    uint16_t type;
    uint8_t before_flags[0xcc - 0xb8];
    uint32_t flags;
    uint8_t before_total[4];
    uint32_t total_ticks;
    uint8_t before_best[8];
    uint32_t best_ticks, finish_rank;
    uint8_t tail[0x148 - 0xe8];
};

struct RoadResultRank {
    struct RoadResultCar *car;
    uint32_t distance;
};

struct RoadResultAux {
    const struct RoadResultCar *car;
    uint32_t result_value;
    uint32_t other[2];
};

struct RoadResultRow {
    uint32_t car_type, flags, value, reserved, total_ticks, best_ticks;
};

struct RoadResultControl {
    uint8_t driver[3];
    uint32_t selection, course, transition, options, magic, reserved;
} __attribute__((packed));

enum {
    CARS = 8, ACTIVE_DRIVER = 1, BACK_TO_START = 1, POST_RACE = 6,
    VGA_SHARED = 0xafa00, VGA_BIAS = 0x155, STATE_MAGIC = 0x12345678,
    DRIVER = 0x246ae, SELECTION = 0x2499c, CAR_TABLE = 0x4f698, QUIT = 0x59e77,
    RACE_STATUS = 0x59552, COURSE = 0x593da, RANKING = 0x5c364, AUX = 0x5c3a4,
    OPTIONS = 0x5cac0,
};

struct RoadResultBlock {
    struct RoadResultRow rows[CARS];
    struct RoadResultControl control;
} __attribute__((packed));

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

_Static_assert(sizeof(struct RoadResultCar) == 0x148, "LE car stride");
_Static_assert(offsetof(struct RoadResultCar, type) == 0xb6, "LE car type");
_Static_assert(offsetof(struct RoadResultCar, finish_rank) == 0xe4, "LE finish rank");
_Static_assert(sizeof(struct RoadResultRank) == 8, "LE ranking stride");
_Static_assert(sizeof(struct RoadResultAux) == 16, "LE result metadata stride");
_Static_assert(sizeof(struct RoadResultRow) == 0x18, "shared result stride");
_Static_assert(offsetof(struct RoadResultBlock, control.transition) == 0xcb, "shared transition");
_Static_assert(offsetof(struct RoadResultBlock, control.magic) == 0xd3, "shared magic");
_Static_assert(sizeof(struct RoadResultBlock) == 219, "shared block size");

extern void road_result_rank(void);

static void separate_tied_times(struct RoadResultCar *cars)
{
    unsigned driver = 0;
    while (driver < CARS && !(cars[driver].flags & ACTIVE_DRIVER))
        ++driver;
    if (driver == CARS || cars[driver].finish_rank == UINT32_MAX)
        return;
    for (unsigned i = 0; i < CARS; ++i) {
        if ((cars[i].flags & ACTIVE_DRIVER) || cars[i].total_ticks != cars[driver].total_ticks ||
            cars[i].finish_rank == UINT32_MAX)
            continue;
        if ((int32_t)cars[driver].finish_rank >= (int32_t)cars[i].finish_rank)
            --cars[i].total_ticks;
        break;
    }
}

static void prepare_finish_order(struct RoadResultCar *cars, const struct RoadResultRank *ranking)
{
    uint32_t remaining_distance = 100;
    for (unsigned i = 0; i < CARS; ++i) {
        if (cars[i].finish_rank == UINT32_MAX)
            continue;
        cars[i].distance = 100 - cars[i].finish_rank * 10;
        cars[i].lap = 0;
        remaining_distance -= 10;
    }
    /* The prior ranking supplies the order for cars that have yet to finish. */
    for (unsigned i = 0; i < CARS; ++i) {
        struct RoadResultCar *car = ranking[i].car;
        if (car->finish_rank != UINT32_MAX)
            continue;
        car->total_ticks = 0;
        car->distance = remaining_distance;
        car->lap = 0;
        remaining_distance -= 10;
    }
}

static uint32_t result_value(const uint8_t *base, const struct RoadResultCar *car)
{
    const struct RoadResultAux *aux = (const void *)(base + AUX);
    unsigned i = 0;
    while (i < CARS && aux[i].car != car)
        ++i;
    /* On lookup exhaustion LE still reads +4 at its final, one-past cursor. */
    return *(const LeDword *)(base + AUX + i * sizeof(*aux) + offsetof(struct RoadResultAux, result_value));
}

void road_result_write(uint8_t *base)
{
    uint32_t address = VGA_SHARED - *(const LeDword *)(base + VGA_BIAS);
    volatile struct RoadResultBlock *block = (void *)(uintptr_t)address;
    uint32_t options = ~(uint32_t)base[OPTIONS];
    if (base[QUIT]) {
        block->control.magic = STATE_MAGIC;
        block->control.transition = BACK_TO_START;
        block->control.options = options;
        return;
    }

    struct RoadResultCar *cars = (void *)(base + CAR_TABLE);
    const struct RoadResultRank *ranking = (const void *)(base + RANKING);
    separate_tied_times(cars);
    prepare_finish_order(cars, ranking);
    LeWord *race_status = (void *)(base + RACE_STATUS);
    *race_status = 0;
    road_result_rank();
    *race_status = 1;

    for (unsigned i = 0; i < CARS; ++i) {
        const struct RoadResultCar *car = ranking[i].car;
        block->rows[i].car_type = car->type;
        block->rows[i].flags = car->flags;
        block->rows[i].value = result_value(base, car);
        block->rows[i].total_ticks = car->total_ticks;
        block->rows[i].best_ticks = car->best_ticks;
    }
    block->control.selection = *(const LeDword *)(base + SELECTION);
    block->control.options = options;
    block->control.course = *(const LeDword *)(base + COURSE);
    block->control.transition = POST_RACE;
    for (unsigned i = 0; i < sizeof(block->control.driver); ++i)
        block->control.driver[i] = base[DRIVER + i];
    block->control.magic = STATE_MAGIC;
}
