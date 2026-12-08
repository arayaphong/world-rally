#include "road_opponent_state.h"

typedef uint16_t LeWord __attribute__((aligned(1)));

enum {
    DELTA = 0x14200, ELAPSED = 0x6805c, PLAYER_FINISHED = 0x59550,
    EVENT_TARGET = 0x5c461, EVENT_COMMAND = 0x5c465, CLOSE_COMMANDS = 0x5c587, FAR_COMMANDS = 0x5c574,
    CAR_COMMAND = 0x114, COMMAND_REQUEST = 0x10000, CAR_EFFECT = 0x134,
    PACE_BIAS = 0x5c696, PACE_CHECKED = 0x5c840, GRID_OFFSETS = 0x527b8,
};

static void apply_queued_command(uint8_t *base)
{
    LeDword *timer = (void *)(base + EVENT_TIMER);
    if ((int32_t)*timer < 0)
        return;
    *timer -= *(const LeDword *)(base + DELTA);
    if ((int32_t)*timer >= 0)
        return;
    uint8_t *target = (void *)(uintptr_t)*(const LeDword *)(base + EVENT_TARGET);
    *(LeDword *)(target + CAR_COMMAND) = *(const LeDword *)(base + EVENT_COMMAND);
    *(LeDword *)(target + CAR_FLAGS) |= COMMAND_REQUEST;
}

static void schedule_command(uint8_t *base, const struct Rank *rank, uint16_t finished)
{
    LeDword *pending = (void *)(base + EVENT_PENDING);
    if ((int32_t)*(const LeDword *)(base + EVENT_DELAY) <= 0)
        *pending = 1;
    if (*pending != 1 || is_human(rank[0].car))
        return;

    unsigned place = 1;
    while (place < CARS && !is_human(rank[place].car))
        ++place;
    if (place == CARS)
        return;
    int32_t gap = (int32_t)((uint32_t)rank[place - 1].progress - (uint32_t)rank[place].progress);
    if (gap < 128 || gap > 640)
        return;

    LeDword *index = (void *)(base + EVENT_INDEX);
    uint32_t next = *index == UINT32_MAX ? *(const LeDword *)(base + ELAPSED) & 15 : *index;
    if (++next >= 19)
        next = 0;
    *index = next;
    if (finished)
        return;

    unsigned table = gap < 256 ? CLOSE_COMMANDS : FAR_COMMANDS;
    *(LeDword *)(base + EVENT_COMMAND) = base[table + next];
    *(LeDword *)(base + EVENT_TARGET) = (uintptr_t)rank[place - 1].car;
    *(LeDword *)(base + EVENT_TIMER) = 35;
    uint8_t *player = (void *)rank[place].car;
    *(LeWord *)(player + CAR_EFFECT) = 0x2b;
    *(LeWord *)(player + CAR_EFFECT + 2) = 0x1ac;
    *(LeWord *)(player + CAR_EFFECT + 4) = 0;
    *(LeWord *)(player + CAR_EFFECT + 6) = 0x20;
    *pending = 0;
    unsigned course = course_index(~*(const LeDword *)(base + COURSE));
    *(LeDword *)(base + EVENT_DELAY) = *(const LeDword *)(base + COURSE_DELAY + 4 * course);
}

void road_opponents_update(uint8_t *base)
{
    const struct Rank *rank = (const void *)(base + RANKING);
    uint16_t finished = *(const LeWord *)(base + PLAYER_FINISHED);
    apply_queued_command(base);
    schedule_command(base, rank, finished);
    *(LeDword *)(base + PACE_CHECKED) = 0;

    struct Opponent *opponents = (void *)(base + OPPONENTS);
    uint32_t origin = *(const LeDword *)(base + TRACK_ROWS) * 64 - 1000;
    int32_t elapsed = (int32_t)*(const LeDword *)(base + ELAPSED);
    uint32_t factor = *(const LeDword *)(base + PACE_FACTOR);
    uint32_t bias = *(const LeDword *)(base + PACE_BIAS);
    for (unsigned i = 0; i < CARS; ++i) {
        struct Opponent *opponent = &opponents[i];
        uint8_t *car = opponent->seed.car;
        opponent->progress = ranked_progress(rank, car);
        if (is_human(car))
            continue;

        unsigned type = (car - (base + CAR_TABLE)) / CAR_BYTES;
        uint32_t grid_distance = *(const LeDword *)(base + GRID_OFFSETS + 4 * type);
        uint64_t product = (int64_t)(int32_t)opponent->pace * elapsed;
        uint32_t predicted = origin + grid_distance + (uint32_t)(product >> 16)
                           + ((factor * opponent->pace) >> 16);
        int32_t correction = (int32_t)((predicted - (uint32_t)opponent->progress) * 1024u);
        if (correction > 0x20000)
            correction = 0x20000;
        if (correction < -0x20000)
            correction = -0x20000;
        uint32_t pace = opponent->pace + correction + bias;
        if ((int32_t)pace < 0x30000)
            pace = 0x30000;
        if (finished == 1)
            pace += 0x50000;
        *(LeDword *)(car + CAR_PACE) = pace;
    }
}
