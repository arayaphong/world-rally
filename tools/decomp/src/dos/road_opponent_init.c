#include "road_opponent_state.h"

enum {
    OPTIONS = 0x5cac0,
    COURSE_TACTICS = 0x5c9e8, TACTICS = 0x5c9e7,
    COURSE_PACE = 0x5ca00, START_PACE = 0x5c9fc,
    PACE_DROPS = 0x5ca50, COURSE_PACE_FACTOR = 0x5cac5,
};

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
    for (unsigned i = 0; i < CARS; ++i)
        opponents[i].progress = ranked_progress(rank, opponents[i].seed.car);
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
