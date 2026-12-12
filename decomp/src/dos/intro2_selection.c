#include <stdint.h>

enum {
    DOWN_KEYS = 0x0c03,
    JOYSTICK = 0x21681, GRIP_PRESENT = 0x22010, GRIP_BUTTONS = 0x22018,
    FRAME_TICKS = 0x14820,
    INPUT_LEFT = 0x4b, INPUT_RIGHT = 0x4d, INPUT_ENTER = 0x1c, INPUT_SPACE = 0x39,
    DRIVER_ORDER = 0x25e9a, DRIVER_AUTO_LEFT = 0x25eba,
    DRIVER_ANGLE = 0x2b414, DRIVER_TARGET = 0x2b420,
    DRIVER_LEFT = 0x2c3f9, DRIVER_RIGHT = 0x2c3fd,
    DRIVER_CONFIRM_LATCH = 0x2c4e6, DRIVER_CONFIRM_PHASE = 0x2c4ea, DRIVER_CONFIRM_TICKS = 0x2c4ee,
    CUP_RECORDS = 0x2cdfd, CUP_UNLOCKS = 0x235ae,
    CUP_LEFT = 0x2d716, CUP_RIGHT = 0x2d71a, CUP_TRANSITION = 0x2d71e,
    CUP_CONFIRM_LATCH = 0x2d81b, CUP_CONFIRM_PHASE = 0x2d81f, CUP_CONFIRM_FRAMES = 0x2d823,
    CUP_PANEL_PHASE = 0x2d8c8, CUP_MOVEMENT_PHASE = 0x2db45,
    CUP_PREVIOUS_TILE = 0x2db4d, CUP_NEXT_TILE = 0x2db51,
    CUP_TRACK = 0x2dd12, CUP_CURRENT = 0x2dd14, CUP_TARGET = 0x2dd18,
    SHORTCUT_BUFFER = 0x2e1e3, SHORTCUT_CAPACITY = 0x2e1f7, SHORTCUT_TAIL = 0x2e1fb,
    SHORTCUT_SCRATCH = 0x2e1ff, SHORTCUT_KEY_LATCH = 0x2e205,
    SHORTCUT_FLAGS = 0x2e209, SHORTCUT_TABLE = 0x2e21d,
    SHORTCUT_FIRST_SCAN = 0x13, SHORTCUT_SECOND_SCAN = 0x21, UNLOCK_SHORTCUT = 4,
    RACE_STATE = 0x2ec60, STATE_NAME_BYTES = 0xc0,
    PLAYER_COUNT = 8, PLAYER_SIZE = 24, PLAYER_SELECTED = 1,
    STATE_CUP = STATE_NAME_BYTES + 3, STATE_TRACK = STATE_NAME_BYTES + 7,
};

typedef uint16_t Word __attribute__((aligned(1), may_alias));
typedef uint32_t Dword __attribute__((aligned(1), may_alias));

extern void intro2_selection_effect(const uint8_t *image, unsigned sample);

static uint32_t read32(const uint8_t *image, unsigned offset)
{
    return *(const Dword *)(image + offset);
}

static void write32(uint8_t *image, unsigned offset, uint32_t value)
{
    *(Dword *)(image + offset) = value;
}

static int input_active(const uint8_t *image, unsigned scan, unsigned grip_mask, unsigned joystick_mask)
{
    if (*(const volatile uint8_t *)(image + DOWN_KEYS + scan))
        return 1;
    if (*(const volatile Dword *)(image + GRIP_PRESENT) == 1
        && (*(const volatile Dword *)(image + GRIP_BUTTONS) & grip_mask))
        return 1;
    return (*(const volatile Word *)(image + JOYSTICK) & joystick_mask) != 0;
}

static int confirm_pressed(const uint8_t *image)
{
    return *(const volatile uint8_t *)(image + DOWN_KEYS + INPUT_ENTER)
        || input_active(image, INPUT_SPACE, 0xff, 0xf0);
}

void intro2_move_cup(uint8_t *image)
{
    if (read32(image, CUP_CONFIRM_PHASE) || read32(image, CUP_LEFT) == 1
        || read32(image, CUP_RIGHT) == 1)
        return;

    unsigned side;
    int32_t current = read32(image, CUP_CURRENT);
    int32_t target;
    if (input_active(image, INPUT_LEFT, 0x100, 1)) {
        side = CUP_LEFT;
        target = (int32_t)((uint32_t)current - 1);
        if (target < 0)
            target = 3;
    } else if (input_active(image, INPUT_RIGHT, 0x200, 2)) {
        side = CUP_RIGHT;
        target = (int32_t)((uint32_t)current + 1);
        if (target > 3)
            target = 0;
    } else {
        return;
    }
    write32(image, side, 1);
    write32(image, CUP_TRANSITION, 1);
    write32(image, CUP_MOVEMENT_PHASE, 1);
    write32(image, CUP_TARGET, target);
    write32(image, CUP_PREVIOUS_TILE, current);
    write32(image, CUP_NEXT_TILE, target);
    intro2_selection_effect(image, 0x25);
}

uint32_t intro2_confirm_cup(uint8_t *image)
{
    uint32_t current = read32(image, CUP_CURRENT);
    unsigned unlocks = *(const Word *)(image + CUP_UNLOCKS);
    if (read32(image, CUP_LEFT) || read32(image, CUP_RIGHT)
        || (current == 3 && !(unlocks & 8) && (unlocks & 7) != 7))
        return current;

    if (confirm_pressed(image) && read32(image, CUP_CONFIRM_LATCH) != 1) {
        write32(image, CUP_CONFIRM_LATCH, 1);
        write32(image, CUP_CONFIRM_FRAMES, 50u / read32(image, FRAME_TICKS));
        write32(image, CUP_CONFIRM_PHASE, 1);
        intro2_selection_effect(image, 0x26);
    }
    if (read32(image, CUP_CONFIRM_PHASE) == 1) {
        uint32_t frames = read32(image, CUP_CONFIRM_FRAMES) - 1;
        write32(image, CUP_CONFIRM_FRAMES, frames);
        if (frames == 0) {
            write32(image, CUP_CONFIRM_PHASE, 2);
            write32(image, CUP_PANEL_PHASE, 2);
            write32(image, CUP_TRANSITION, 1);
        }
    }
    return read32(image, CUP_CURRENT);
}

static void move_driver_left(uint8_t *image, int automatic)
{
    uint32_t step = (automatic ? 4u : 2u) * read32(image, FRAME_TICKS);
    int32_t angle = read32(image, DRIVER_ANGLE) - step;
    if (angle < 0)
        angle = (uint32_t)angle + 360;
    int32_t target = read32(image, DRIVER_TARGET);
    if (target == 0 ? angle >= (int32_t)(359 - step) : angle <= target) {
        write32(image, DRIVER_LEFT, 0);
        if (automatic)
            write32(image, DRIVER_AUTO_LEFT, read32(image, DRIVER_AUTO_LEFT) - 1);
        angle = target;
    }
    write32(image, DRIVER_ANGLE, angle);
}

static void move_driver_right(uint8_t *image)
{
    uint32_t step = 2u * read32(image, FRAME_TICKS);
    int32_t angle = read32(image, DRIVER_ANGLE) + step;
    if (angle >= 360)
        angle -= 360;
    int32_t target = read32(image, DRIVER_TARGET);
    if (target == 0 ? angle <= (int32_t)(step + 1) : angle >= target) {
        write32(image, DRIVER_RIGHT, 0);
        angle = target;
    }
    write32(image, DRIVER_ANGLE, angle);
}

void intro2_move_driver(uint8_t *image)
{
    if (read32(image, DRIVER_CONFIRM_PHASE))
        return;

    int automatic = (int32_t)read32(image, DRIVER_AUTO_LEFT) > 0;
    if (read32(image, DRIVER_LEFT) != 1 && read32(image, DRIVER_RIGHT) != 1) {
        if (automatic || input_active(image, INPUT_LEFT, 0x100, 1)) {
            int32_t target = read32(image, DRIVER_ANGLE) - 45;
            write32(image, DRIVER_LEFT, 1);
            write32(image, DRIVER_TARGET, target < 0 ? (uint32_t)target + 360 : (uint32_t)target);
            if (!automatic)
                intro2_selection_effect(image, 0x25);
        } else if (input_active(image, INPUT_RIGHT, 0x200, 2)) {
            int32_t target = read32(image, DRIVER_ANGLE) + 45;
            write32(image, DRIVER_RIGHT, 1);
            write32(image, DRIVER_TARGET, target >= 360 ? target - 360 : target);
            intro2_selection_effect(image, 0x25);
        }
    }
    if (read32(image, DRIVER_LEFT) == 1)
        move_driver_left(image, automatic);
    else if (read32(image, DRIVER_RIGHT) == 1)
        move_driver_right(image);
}

uint32_t intro2_confirm_driver(uint8_t *image)
{
    if (read32(image, DRIVER_LEFT) || read32(image, DRIVER_RIGHT)
        || (int32_t)read32(image, DRIVER_AUTO_LEFT) > 0)
        return read32(image, DRIVER_ORDER + (PLAYER_COUNT - 1) * sizeof(Dword));

    if (confirm_pressed(image) && read32(image, DRIVER_CONFIRM_LATCH) != 1) {
        write32(image, DRIVER_CONFIRM_LATCH, 1);
        write32(image, DRIVER_CONFIRM_TICKS, 50);
        write32(image, DRIVER_CONFIRM_PHASE, 1);
        intro2_selection_effect(image, 0x26);
    }
    if (read32(image, DRIVER_CONFIRM_PHASE)) {
        int32_t ticks = read32(image, DRIVER_CONFIRM_TICKS) - read32(image, FRAME_TICKS);
        if (ticks <= 0) {
            ticks = 0;
            write32(image, DRIVER_CONFIRM_PHASE, 2);
        }
        write32(image, DRIVER_CONFIRM_TICKS, ticks);
    }
    return read32(image, DRIVER_ORDER + (PLAYER_COUNT - 1) * sizeof(Dword));
}

void intro2_commit_cup(uint8_t *image)
{
    uint32_t cup = read32(image, CUP_CURRENT);
    uint32_t track = (cup << 8) | image[CUP_TRACK];
    write32(image, RACE_STATE + STATE_TRACK, ~track);
    write32(image, RACE_STATE + STATE_CUP, ~read32(image, CUP_RECORDS + cup * sizeof(Dword)));
}

uint32_t intro2_commit_driver(uint8_t *image)
{
    uint32_t chosen = read32(image, DRIVER_ORDER + (PLAYER_COUNT - 1) * sizeof(Dword));
    for (unsigned offset = RACE_STATE; offset < RACE_STATE + PLAYER_COUNT * PLAYER_SIZE; offset += PLAYER_SIZE) {
        uint32_t flags = read32(image, offset + 4) & ~(uint32_t)PLAYER_SELECTED;
        if (read32(image, offset) == chosen)
            flags |= PLAYER_SELECTED;
        write32(image, offset + 4, flags);
    }
    return chosen;
}

static unsigned next_index(unsigned index, unsigned capacity)
{
    return index + 1 == capacity ? 0 : index + 1;
}

static unsigned find_shortcut(const uint8_t *image, unsigned latest, unsigned capacity, unsigned tail)
{
    const uint8_t *buffer = image + SHORTCUT_BUFFER;
    unsigned start = latest;
    for (unsigned searched = 0;; ++searched) {
        if (searched == capacity)
            return UINT32_MAX;
        if (buffer[start] == SHORTCUT_FIRST_SCAN && buffer[next_index(start, capacity)] == SHORTCUT_SECOND_SCAN)
            break;
        start = start ? start - 1 : capacity - 1;
    }

    for (unsigned code = 0; ; ++code) {
        uint32_t address = read32(image, SHORTCUT_TABLE + code * sizeof(Dword));
        if (address == UINT32_MAX)
            return UINT32_MAX;
        const uint8_t *token = (const uint8_t *)(uintptr_t)address;
        unsigned index = start;
        while (*token) {
            if (index == tail)
                return UINT32_MAX;
            if (buffer[index] != *token)
                break;
            index = next_index(index, capacity);
            ++token;
        }
        if (!*token)
            return code;
    }
}

void intro2_track_shortcut(uint8_t *image, unsigned scan)
{
    if (scan & 0x80) {
        write32(image, SHORTCUT_KEY_LATCH, 0);
        return;
    }
    if (read32(image, SHORTCUT_KEY_LATCH) == 1)
        return;
    write32(image, SHORTCUT_KEY_LATCH, 1);

    unsigned capacity = read32(image, SHORTCUT_CAPACITY);
    unsigned latest = read32(image, SHORTCUT_TAIL);
    unsigned tail = next_index(latest, capacity);
    image[SHORTCUT_BUFFER + latest] = scan;
    write32(image, SHORTCUT_TAIL, tail);

    unsigned code = find_shortcut(image, latest, capacity, tail);
    if (code == UINT32_MAX)
        return;
    for (unsigned index = 0; index < capacity; ++index)
        image[SHORTCUT_BUFFER + index] = 0;
    write32(image, SHORTCUT_TAIL, 0);
    *(Word *)(image + SHORTCUT_SCRATCH) = 0;

    if (code == UNLOCK_SHORTCUT) {
        *(Word *)(image + CUP_UNLOCKS) = 7;
    } else {
        image[CUP_TRACK] = code;
        for (unsigned index = 0; index < UNLOCK_SHORTCUT; ++index)
            write32(image, SHORTCUT_FLAGS + index * sizeof(Dword), 0);
    }
    write32(image, SHORTCUT_FLAGS + code * sizeof(Dword), 1);
}
