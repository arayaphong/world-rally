#include <stdint.h>

enum {
    VIDEO_BYTES = 64000, SHARED_BYTES = 219, SHARED = 0x2ec60, VGA_ADJ = 0x79e,
    ESCAPE = 0xc04, BUSY = 0x2314c, DONE = 0x2314e, RESULT = 0xcb, MARKER = 0xd3,
};

typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));

extern void intro2_test_frame(unsigned driver);
extern void intro2_test_prepare(void);
extern int intro2_write_lifecycle_trace(const void *trace, unsigned size);

static Unaligned32 *at(uint8_t *p, unsigned offset)
{
    return (Unaligned32 *)(p + offset);
}

struct trace_row {
    uint8_t stage, calls[3], busy, done;
    uint8_t state[SHARED_BYTES], transfer[SHARED_BYTES];
};

struct lifecycle_trace {
    uint8_t setup_calls[5];
    uint8_t music_track;
    uint8_t loaded_state[SHARED_BYTES];
    struct trace_row frames[7];
};

static int check_prepare(uint8_t *image, uint8_t *signals, uint8_t *screen, struct lifecycle_trace *trace)
{
    uint8_t *state = image + SHARED;
    uint8_t *transfer = screen + 1 + VIDEO_BYTES;
    for (unsigned i = 0; i < VIDEO_BYTES; ++i)
        screen[i + 1] = 0x4d;
    for (unsigned i = 0; i < SHARED_BYTES; ++i)
        transfer[i] = (uint8_t)(17 * i + 3);
    *at(image, 0) = 7;
    image[0x27] = 0x99;
    *at(image, 0x22447) = 0x12345678;
    *at(image, 0x4399d) = 0x12345678;
    for (unsigned i = 0; i < 12; ++i)
        image[0x22040 + i] = 0x12;
    for (unsigned i = 0; i < 16; ++i)
        image[0x21667 + i] = 0x34;
    intro2_test_prepare();
    if (signals[4] != 5 || *at(image, 0) || image[0x27] || *at(image, 0x22447) != 12
        || *at(image, 0xc85) != (uintptr_t)(image + 0x190c) || *at(image, 0x4399d))
        return 101;
    for (unsigned i = 0; i < 5; ++i) {
        if (signals[5 + i] != i + 1)
            return 102;
        trace->setup_calls[i] = signals[5 + i];
    }
    for (unsigned i = 0; i < VIDEO_BYTES; ++i)
        if (screen[i + 1])
            return 103;
    for (unsigned i = 0; i < SHARED_BYTES; ++i) {
        if (state[i] != (uint8_t)(17 * i + 3) || state[i] != transfer[i])
            return 104;
        trace->loaded_state[i] = state[i];
    }
    for (unsigned i = 0; i < *at(image, 0x23); ++i)
        if (image[0x43872 + i] != image[0x15 + i])
            return 105;
    for (unsigned i = 0; i < 12; ++i)
        if (image[0x22040 + i])
            return 106;
    for (unsigned i = 0; i < 16; ++i)
        if (image[0x21667 + i] != ((i & 1) ? 0x34 : 0))
            return 107;
    trace->music_track = *at(image, 0x22447);
    return 0;
}

int intro2_check_lifecycle(uint8_t *image, uint8_t *signals, uint8_t *screen)
{
    struct lifecycle_trace trace;
    uint8_t *state = image + SHARED;
    uint8_t *transfer = screen + 1 + VIDEO_BYTES;
    *at(image, VGA_ADJ) = 0xa0000 - (uintptr_t)(screen + 1);
    screen[0] = 0x71;
    transfer[SHARED_BYTES] = 0x72;
    const int setup = check_prepare(image, signals, screen, &trace);
    if (setup)
        return setup;
    for (unsigned i = 0; i < 7; ++i) {
        const unsigned stage = i < 2 || i == 5 ? 0 : i == 4 ? 2 : 1;
        const unsigned cancelled = i >= 5;
        const unsigned completed = i >= 3;
        *at(image, 0) = stage;
        image[ESCAPE] = cancelled ? 0x80 : 0;
        image[BUSY] = 1;
        image[DONE] = 0;
        signals[0] = signals[1] = signals[2] = 0;
        signals[3] = i == 1 || i == 3;
        for (unsigned index = 0; index < VIDEO_BYTES + SHARED_BYTES; ++index)
            screen[1 + index] = 0x4d;
        for (unsigned index = 0; index < SHARED_BYTES; ++index)
            state[index] = (uint8_t)(19 * index + 11);
        intro2_test_frame(2);

        if (signals[0] != (i < 2) || signals[1] != (i == 2 || i == 3) || signals[2] != (i == 1))
            return 10 + i;
        if (*at(image, 0) != (i == 1 ? 1 : stage) || image[BUSY] != !completed || image[DONE] != completed)
            return 20 + i;
        if (screen[0] != 0x71 || transfer[SHARED_BYTES] != 0x72)
            return 30 + i;
        for (unsigned index = 0; index < VIDEO_BYTES; ++index)
            if (screen[1 + index] != (cancelled ? 0 : 0x4d))
                return 40 + i;
        if (completed) {
            if (*at(state, RESULT) != cancelled)
                return 50 + i;
            if (!cancelled && (*at(state, MARKER) != 0x12345678 || *at(state, 7 * 24) != (i == 3 ? 6 : 2)
                               || *at(state, 7 * 24 + 4) != 3))
                return 70 + i;
        }
        for (unsigned index = 0; index < SHARED_BYTES; ++index) {
            if (transfer[index] != (completed ? state[index] : 0x4d))
                return 80 + i;
            trace.frames[i].state[index] = state[index];
            trace.frames[i].transfer[index] = transfer[index];
        }
        trace.frames[i].stage = *at(image, 0);
        for (unsigned index = 0; index < 3; ++index)
            trace.frames[i].calls[index] = signals[index];
        trace.frames[i].busy = image[BUSY];
        trace.frames[i].done = image[DONE];
    }
    return intro2_write_lifecycle_trace(&trace, sizeof(trace));
}
