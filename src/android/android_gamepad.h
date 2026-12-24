#pragma once

#include "gamepad_keys.h"

#include <game-activity/GameActivity.h>

// Collects the events of a real gamepad. The one last pressed is in use, so a second one cannot disturb it.
class AndroidGamepad {
public:
    static constexpr int none = -1;

    // Events the game takes. Android handles all others, such as the volume keys.
    static bool reads(const GameActivityKeyEvent& event);
    static bool reads(const GameActivityMotionEvent& event);
    static void enable_axes();

    // Return true if the player is using this gamepad.
    bool handle(const GameActivityKeyEvent& event);
    bool handle(const GameActivityMotionEvent& event);
    void release() { keys = axes = {}; }
    void unplug()
    {
        release();
        id = none;
    }

    int device() const { return id; }
    GamepadControls controls() const;

private:
    int id = none;
    // Many pads report a trigger or the D-pad both as a key and as an axis.
    GamepadControls keys, axes;

    template <class Change> bool update(int device, Change change);
};
