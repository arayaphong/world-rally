#include <stdint.h>

enum {
    ACTIVE = 0x2cc53, DRAFT = 0x2cc63, POSITION = 0x2cc67,
    CURSOR = 0x2ccdb, TABLE = 0x2ccdf,
    LATCHES = 0x2cd08, INITIALS = 0x2ed20,
    KEY_STATE = 0xc03, GRIP_ENABLED = 0x22010, GRIP_STATE = 0x22018,
    ANALOG_STATE = 0x21681, AUDIO_CHANNEL = 0x4399d,
    RIGHT = 1, LEFT = 2, ENTER = 4, SPACE = 8,
};

typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));
typedef uint16_t Unaligned16 __attribute__((aligned(1), may_alias));

struct input {
    uint16_t keys, analog, grip;
};

struct feedback {
    uint32_t calls;
    uint8_t channel, effect;
    uint16_t period, parameter, reserved;
};

struct snapshot {
    uint8_t route, index, complete, active;
    uint32_t position, cursor, latch[3];
    struct feedback sfx;
    uint8_t draft[3], shared[3], guard_before, guard_after;
};

_Static_assert(sizeof(struct snapshot) == 44, "name probe wire format");

extern void probe_name_initialize(void);
extern unsigned probe_name_frame(void);
extern struct feedback *probe_name_feedback(uint8_t *image);
extern void probe_name_write(uint8_t *image, const void *data, unsigned size);

static void set32(uint8_t *image, unsigned offset, uint32_t value)
{
    *(Unaligned32 *)(image + offset) = value;
}

static uint32_t get32(const uint8_t *image, unsigned offset)
{
    return *(const Unaligned32 *)(image + offset);
}

static void route(uint8_t *image, unsigned id, const struct input *inputs, unsigned count)
{
    probe_name_initialize();
    struct feedback *feedback = probe_name_feedback(image);
    *feedback = (struct feedback){0};
    set32(image, AUDIO_CHANNEL, 0xa78b0203);
    for (unsigned i = 0; i < 3; ++i) {
        image[DRAFT + i] = i == 0 ? image[TABLE] : '-';
        image[INITIALS + i] = '_';
    }
    image[INITIALS - 1] = 0x6d;
    image[INITIALS + 3] = 0x9b;

    for (unsigned i = 0; i < count; ++i) {
        const struct input *input = inputs + i;
        image[KEY_STATE + 0x4d] = (input->keys & RIGHT) ? 0x80 : 0;
        image[KEY_STATE + 0x4b] = (input->keys & LEFT) ? 0x80 : 0;
        image[KEY_STATE + 0x1c] = (input->keys & ENTER) ? 0x80 : 0;
        image[KEY_STATE + 0x39] = (input->keys & SPACE) ? 0x80 : 0;
        *(Unaligned16 *)(image + ANALOG_STATE) = input->analog;
        set32(image, GRIP_STATE, input->grip);
        set32(image, GRIP_ENABLED, id == 3 ? 1 + (i == 0) : 0);

        struct snapshot snapshot = {.route = id, .index = i};
        snapshot.complete = probe_name_frame();
        snapshot.active = get32(image, ACTIVE);
        snapshot.position = get32(image, POSITION);
        snapshot.cursor = get32(image, CURSOR) - (uintptr_t)image - TABLE;
        snapshot.sfx = *feedback;
        for (unsigned j = 0; j < 3; ++j) {
            snapshot.latch[j] = get32(image, LATCHES + j * sizeof(uint32_t));
            snapshot.draft[j] = image[DRAFT + j];
            snapshot.shared[j] = image[INITIALS + j];
        }
        snapshot.guard_before = image[INITIALS - 1];
        snapshot.guard_after = image[INITIALS + 3];
        probe_name_write(image, &snapshot, sizeof(snapshot));
    }
}

int check_name(uint8_t *image, const uint8_t *inputs, unsigned size)
{
    for (unsigned id = 0; id < 4; ++id) {
        if (size < 2 || inputs[0] != id || !inputs[1])
            return 1;
        unsigned count = inputs[1];
        unsigned bytes = 2 + count * sizeof(struct input);
        if (size < bytes)
            return 1;
        route(image, id, (const struct input *)(inputs + 2), count);
        size -= bytes;
        inputs += bytes;
    }
    return size != 0;
}
