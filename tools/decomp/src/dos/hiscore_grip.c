#include "hiscore_scene.h"

#include "dos_le.h"

enum {
    GRIP_ENTRY = SCENE_OFFSET(0x21caf, 0x21cab, 0x220af),
    GRIP_PATH = SCENE_OFFSET(0x21cb9, 0x21cb5, 0x220b9),
    GRIP_IMAGE_SIZE = SCENE_OFFSET(0x21cc4, 0x21cc0, 0x220c4),
    GRIP_IMAGE = SCENE_OFFSET(0x21cc8, 0x21cc4, 0x220c8),
    GRIP_BUTTONS = SCENE_OFFSET(0x21cd0, 0x21ccc, 0x220d0),
    GRIP_STATE = SCENE_OFFSET(0x21cd4, 0x21cd0, 0x220d4),
    GRIP_HORIZONTAL = SCENE_OFFSET(0x21cd8, 0x21cd4, 0x220d8),
    GRIP_VERTICAL = SCENE_OFFSET(0x21cdc, 0x21cd8, 0x220dc),
    GRIP_AXIS_MAX = SCENE_OFFSET(0x21ce0, 0x21cdc, 0x220e0),
    GRIP_VERTICAL_HIGH = SCENE_OFFSET(0x21ce4, 0x21ce0, 0x220e4),
    GRIP_VERTICAL_LOW = SCENE_OFFSET(0x21ce8, 0x21ce4, 0x220e8),
    GRIP_HORIZONTAL_LOW = SCENE_OFFSET(0x21cec, 0x21ce8, 0x220ec),
    GRIP_HORIZONTAL_HIGH = SCENE_OFFSET(0x21cf0, 0x21cec, 0x220f0),
    GRIP_DEVICES = SCENE_OFFSET(0x21cf4, 0x21cf0, 0x220f4),
    GRIP_KEYMAP = SCENE_OFFSET(0x21cfc, 0x21cf8, 0x220fc), GRIP_NO_DEVICE = 0xff, GRIP_MAX_FILE_SIZE = 0xffff,
    GRIP_REFRESH = 0x84a0, GRIP_INIT = 0x84a1, GRIP_SHUTDOWN = 0x84a2, GRIP_DEVICE_MAP = 0x84b0,
    GRIP_AXIS_RANGE = 0x84b4, GRIP_READ_AXIS = 0x84c0, GRIP_READ_BUTTONS = 0x84c1,
};

extern int hiscore_grip_attach(const uint8_t *buffer, unsigned bytes);
extern void hiscore_grip_detach(void);
extern uint32_t hiscore_grip_call(const uint8_t *entry, unsigned command, unsigned device_class, unsigned index);

static uint32_t request(uint8_t *image, unsigned command, unsigned device_class, unsigned index)
{
    return hiscore_grip_call(image + GRIP_ENTRY, command, device_class, index);
}

void hiscore_grip_start(uint8_t *image, uint8_t *joystick_setting)
{
    const int handle = dos_call(0x3d02, 0, 0, image + GRIP_PATH);
    if (handle < 0) {
        *joystick_setting = 0;
        return;
    }

    uint8_t *buffer = (uint8_t *)(uintptr_t)*word(image, ARENA_START);
    const int bytes = dos_call(0x3f00, handle, GRIP_MAX_FILE_SIZE, buffer);
    uint8_t extra;
    const int tail = bytes == GRIP_MAX_FILE_SIZE ? dos_call(0x3f00, handle, 1, &extra) : 0;
    dos_call(0x3e00, handle, 0, 0);
    if (bytes < 16 || tail != 0)
        return;

    *word(image, GRIP_IMAGE_SIZE) = bytes;
    *word(image, GRIP_IMAGE) = (uintptr_t)buffer;
    if (!hiscore_grip_attach(buffer, bytes))
        return;
    if ((uint16_t)request(image, GRIP_INIT, 0, 0) != 1) {
        hiscore_grip_detach();
        return;
    }

    const uint32_t devices = request(image, GRIP_DEVICE_MAP, 0, 0);
    *word(image, GRIP_DEVICES) = devices;
    image[INPUT_DEVICE] = GRIP_NO_DEVICE;
    for (unsigned device = 1; device <= 4; ++device) {
        if ((devices & (1u << device)) == 0)
            continue;
        image[INPUT_DEVICE] = device;
        const uint32_t axis_max = (uint16_t)request(image, GRIP_AXIS_RANGE, (device << 8) | 2, 0);
        const uint32_t middle = axis_max >> 1;
        const uint32_t quarter = middle >> 1;
        *word(image, GRIP_AXIS_MAX) = axis_max;
        *word(image, GRIP_VERTICAL_HIGH) = middle + quarter;
        *word(image, GRIP_VERTICAL_LOW) = middle - quarter;
        *word(image, GRIP_HORIZONTAL_LOW) = middle - quarter;
        *word(image, GRIP_HORIZONTAL_HIGH) = middle + quarter;
        break;
    }
    *word(image, INPUT_DRIVER) = 1;
}

void hiscore_grip_stop(uint8_t *image)
{
    if (!*word(image, INPUT_DRIVER))
        return;
    request(image, GRIP_SHUTDOWN, 0, 0);
    hiscore_grip_detach();
    *word(image, INPUT_DRIVER) = 0;
}

static void map_key(uint8_t *image, unsigned slot, unsigned pressed)
{
    const unsigned key = image[GRIP_KEYMAP + slot];
    if (key < 128)
        image[KEY_DOWN + key] = (image[KEY_DOWN + key] & 0xfe) | pressed;
}

void hiscore_grip_poll(uint8_t *image)
{
    const unsigned device = image[INPUT_DEVICE];
    if (!*word(image, INPUT_DRIVER) || device == GRIP_NO_DEVICE)
        return;

    request(image, GRIP_REFRESH, 0, 0);
    const unsigned port = device << 8;
    const uint32_t buttons = request(image, GRIP_READ_BUTTONS, port | 1, 7);
    const int32_t horizontal = (uint16_t)request(image, GRIP_READ_AXIS, port | 2, 0x000);
    const int32_t vertical = (uint16_t)request(image, GRIP_READ_AXIS, port | 2, 0x100);
    *word(image, GRIP_BUTTONS) = buttons;
    *word(image, GRIP_HORIZONTAL) = horizontal;
    *word(image, GRIP_VERTICAL) = vertical;

    const unsigned left = horizontal < (int32_t)*word(image, GRIP_HORIZONTAL_LOW);
    const unsigned right = horizontal > (int32_t)*word(image, GRIP_HORIZONTAL_HIGH);
    const unsigned up = vertical > (int32_t)*word(image, GRIP_VERTICAL_HIGH);
    const unsigned down = vertical < (int32_t)*word(image, GRIP_VERTICAL_LOW);
    *word(image, GRIP_STATE) = (buttons & ~0xf00u) | (left << 8) | (right << 9) | (up << 10) | (down << 11);
    map_key(image, 2, left);
    map_key(image, 3, right);
    map_key(image, 0, up);
    map_key(image, 1, down);
    for (unsigned button = 0; button < 8; ++button)
        map_key(image, 4 + button, (buttons >> button) & 1);
}
