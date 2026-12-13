#ifndef ROAD_OPPONENT_STATE_H
#define ROAD_OPPONENT_STATE_H

#include <stdint.h>

typedef uint32_t LeDword __attribute__((aligned(1)));

enum {
    CARS = 8, CAR_BYTES = 0x148, CAR_TABLE = 0x4f698, CAR_FLAGS = 0xcc,
    HUMAN_CONTROL = 1, CAR_PACE = 0x34, RANKING = 0x5c364, OPPONENTS = 0x5c3a4,
    COURSE = 0x593da, TRACK_ROWS = 0x684fa,
    COURSE_DELAY = 0x5ca70, EVENT_DELAY = 0x5ca6c,
    EVENT_INDEX = 0x5c570, EVENT_TIMER = 0x5c45d, EVENT_PENDING = 0x5c56c,
    PACE_ADJUSTMENT = 0x5c83c, PACE_FACTOR = 0x5cac1,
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

static inline unsigned course_index(uint32_t selector)
{
    /* The lap setup validates both components before opponents are initialized. */
    return (selector >> 8 & 0xff) * 5 + (selector & 0xff);
}

static inline unsigned is_human(const uint8_t *car)
{
    return *(const LeDword *)(car + CAR_FLAGS) & HUMAN_CONTROL;
}

static inline int32_t ranked_progress(const struct Rank *rank, const uint8_t *car)
{
    unsigned place = 0;
    while (place < CARS - 1 && rank[place].car != car)
        ++place;
    return rank[place].progress;
}

#endif
