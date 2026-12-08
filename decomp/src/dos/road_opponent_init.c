#include <stdint.h>

typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    CARS = 8, CAR_BYTES = 0x148, CAR_TABLE = 0x4f698, CAR_FLAGS = 0xcc,
    HUMAN_CONTROL = 1, CAR_PACE = 0x34, RANKING = 0x5c364, OPPONENTS = 0x5c3a4,
    COURSE = 0x593da, TRACK_ROWS = 0x684fa, OPTIONS = 0x5cac0,
    COURSE_TACTICS = 0x5c9e8, TACTICS = 0x5c9e7,
    COURSE_DELAY = 0x5ca70, EVENT_DELAY = 0x5ca6c,
    EVENT_INDEX = 0x5c570, EVENT_TIMER = 0x5c45d, EVENT_PENDING = 0x5c56c,
    PACE_ADJUSTMENT = 0x5c83c, COURSE_PACE = 0x5ca00, START_PACE = 0x5c9fc,
    PACE_DROPS = 0x5ca50, COURSE_PACE_FACTOR = 0x5cac5, PACE_FACTOR = 0x5cac1,
};

struct Rank {
    const uint8_t *car;
    int32_t progress;
};

struct Seed {
    uint8_t *car;
    int32_t value;
};

struct Opponent {
    struct Seed seed;
    int32_t progress;
    uint32_t pace;
};

_Static_assert(sizeof(struct Rank) == 8, "LE ranking stride");
_Static_assert(sizeof(struct Opponent) == 16, "LE opponent metadata stride");

static unsigned course_index(uint32_t selector)
{
    /* The preceding lap setup validates both components. */
    return (selector >> 8 & 0xff) * 5 + (selector & 0xff);
}

static unsigned is_human(const uint8_t *car)
{
    return *(const LeDword *)(car + CAR_FLAGS) & HUMAN_CONTROL;
}

void road_opponents_prepare(uint8_t *base)
{
    unsigned course = course_index(~*(const LeDword *)(base + COURSE));
    base[TACTICS] = base[COURSE_TACTICS + course];
    *(LeDword *)(base + EVENT_INDEX) = UINT32_MAX;
    *(LeDword *)(base + EVENT_TIMER) = UINT32_MAX;
    *(LeDword *)(base + EVENT_PENDING) = 0;
    *(LeDword *)(base + EVENT_DELAY) = *(const LeDword *)(base + COURSE_DELAY + 4 * course)
                                    + *(const LeDword *)(base + TRACK_ROWS) - 10;
    *(LeDword *)(base + PACE_ADJUSTMENT) = 0;

    for (unsigned i = 0; i < CARS; ++i) {
        uint8_t *car = base + CAR_TABLE + i * CAR_BYTES;
        if (is_human(car))
            continue;
        *(LeDword *)(car + 0x38) = 0xa00;
        *(LeDword *)(car + 0x54) = 0x70000;
        *(LeDword *)(car + 0x58) = 0x8000;
        *(LeDword *)(car + 0x84) = 0x100000;
    }
}

static void order_by_value(struct Opponent *opponents)
{
    for (unsigned i = 0; i < CARS - 1; ++i) {
        unsigned best = i;
        for (unsigned j = i + 1; j < CARS; ++j)
            if (opponents[j].seed.value > opponents[best].seed.value)
                best = j;
        struct Seed original = opponents[i].seed;
        opponents[i].seed = opponents[best].seed;
        opponents[best].seed = original;
    }
}

static void order_ties_by_progress(struct Opponent *opponents)
{
    for (unsigned i = 0; i < CARS - 1; ++i) {
        unsigned best = i;
        for (unsigned j = i + 1; j < CARS && opponents[j].seed.value == opponents[i].seed.value; ++j)
            if (opponents[j].progress > opponents[best].progress)
                best = j;
        struct Seed original = opponents[i].seed;
        int32_t progress = opponents[i].progress;
        opponents[i].seed = opponents[best].seed;
        opponents[i].progress = opponents[best].progress;
        opponents[best].seed = original;
        opponents[best].progress = progress;
    }
}

void road_opponents_finish_init(uint8_t *base)
{
    uint32_t selector = ~*(const LeDword *)(base + COURSE);
    unsigned course = course_index(selector);
    struct Opponent *opponents = (void *)(base + OPPONENTS);
    if ((selector & 0xff) == 0) {
        for (unsigned i = 0; i < CARS; ++i)
            opponents[i].seed = (struct Seed){base + CAR_TABLE + i * CAR_BYTES, 0};
    } else {
        order_by_value(opponents);
    }

    const struct Rank *rank = (const void *)(base + RANKING);
    for (unsigned i = 0; i < CARS; ++i) {
        unsigned place = 0;
        while (place < CARS - 1 && rank[place].car != opponents[i].seed.car)
            ++place;
        opponents[i].progress = rank[place].progress;
    }
    order_ties_by_progress(opponents);

    *(LeDword *)(base + PACE_FACTOR) = *(const LeDword *)(base + COURSE_PACE_FACTOR + 4 * course);
    uint32_t pace = *(const LeDword *)(base + COURSE_PACE + 4 * course);
    if (base[OPTIONS] == 0)
        pace -= 0x8000;
    *(LeDword *)(base + START_PACE) = pace;
    const uint32_t *drop = (const void *)(base + PACE_DROPS);
    for (unsigned i = 0; i < CARS; ++i) {
        uint8_t *car = opponents[i].seed.car;
        if (is_human(car))
            continue;
        opponents[i].pace = pace;
        *(LeDword *)(car + CAR_PACE) = pace;
        pace -= *drop++;
    }
}
