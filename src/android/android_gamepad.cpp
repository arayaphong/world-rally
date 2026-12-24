#include "android_gamepad.h"

#include <android/input.h>
#include <android/keycodes.h>

namespace {

wrf_key button(int key_code)
{
    switch (key_code) {
    case AKEYCODE_DPAD_UP: return WRF_PAD_UP;
    case AKEYCODE_DPAD_DOWN: return WRF_PAD_DOWN;
    case AKEYCODE_DPAD_LEFT: return WRF_PAD_LEFT;
    case AKEYCODE_DPAD_RIGHT: return WRF_PAD_RIGHT;
    case AKEYCODE_BUTTON_A: return WRF_PAD_A;
    case AKEYCODE_BUTTON_B: return WRF_PAD_B;
    case AKEYCODE_BUTTON_X: return WRF_PAD_X;
    case AKEYCODE_BUTTON_Y: return WRF_PAD_Y;
    case AKEYCODE_BUTTON_L1: return WRF_PAD_LB;
    case AKEYCODE_BUTTON_R1: return WRF_PAD_RB;
    case AKEYCODE_BUTTON_L2: return WRF_PAD_LT;
    case AKEYCODE_BUTTON_R2: return WRF_PAD_RT;
    case AKEYCODE_BUTTON_START: return WRF_PAD_START;
    case AKEYCODE_BUTTON_SELECT: return WRF_PAD_BACK;
    default: return WRF_KEY_NONE;
    }
}

bool comes_from(int event_source, int source) { return (event_source & source) == source; }

} // namespace

bool AndroidGamepad::reads(const GameActivityKeyEvent& event)
{
    return comes_from(event.source, AINPUT_SOURCE_GAMEPAD) && button(event.keyCode) != WRF_KEY_NONE;
}

bool AndroidGamepad::reads(const GameActivityMotionEvent& event)
{
    return comes_from(event.source, AINPUT_SOURCE_JOYSTICK);
}

void AndroidGamepad::enable_axes()
{
    for (const int axis : {AMOTION_EVENT_AXIS_HAT_X, AMOTION_EVENT_AXIS_HAT_Y, AMOTION_EVENT_AXIS_LTRIGGER,
                           AMOTION_EVENT_AXIS_RTRIGGER, AMOTION_EVENT_AXIS_BRAKE, AMOTION_EVENT_AXIS_GAS})
        GameActivityPointerAxes_enableAxis(axis);
}

GamepadControls AndroidGamepad::controls() const
{
    auto all = axes;
    for (std::size_t i = 0; i < all.buttons.size(); ++i) all.buttons[i] |= keys.buttons[i];
    return all;
}

template <class Change> bool AndroidGamepad::update(int device, Change change)
{
    auto next = device == id ? *this : AndroidGamepad{};
    next.id = device;
    change(next);
    const bool used = next.controls().in_use();
    if (device == id || used) *this = next;
    return used;
}

bool AndroidGamepad::handle(const GameActivityKeyEvent& event)
{
    return update(event.deviceId, [&](AndroidGamepad& pad) {
        pad.keys.buttons[button(event.keyCode)] = event.action == AKEY_EVENT_ACTION_DOWN;
    });
}

bool AndroidGamepad::handle(const GameActivityMotionEvent& event)
{
    return update(event.deviceId, [&](AndroidGamepad& pad) {
        const auto axis = [&](int axis) { return GameActivityPointerAxes_getAxisValue(&event.pointers[0], axis); };
        pad.axes.x = axis(AMOTION_EVENT_AXIS_X);
        pad.axes.y = axis(AMOTION_EVENT_AXIS_Y);
        auto& on = pad.axes.buttons;
        on[WRF_PAD_LEFT] = axis(AMOTION_EVENT_AXIS_HAT_X) < -.5f;
        on[WRF_PAD_RIGHT] = axis(AMOTION_EVENT_AXIS_HAT_X) > .5f;
        on[WRF_PAD_UP] = axis(AMOTION_EVENT_AXIS_HAT_Y) < -.5f;
        on[WRF_PAD_DOWN] = axis(AMOTION_EVENT_AXIS_HAT_Y) > .5f;
        // Pads name their triggers in one of two ways.
        on[WRF_PAD_LT] = axis(AMOTION_EVENT_AXIS_LTRIGGER) > .5f || axis(AMOTION_EVENT_AXIS_BRAKE) > .5f;
        on[WRF_PAD_RT] = axis(AMOTION_EVENT_AXIS_RTRIGGER) > .5f || axis(AMOTION_EVENT_AXIS_GAS) > .5f;
    });
}
