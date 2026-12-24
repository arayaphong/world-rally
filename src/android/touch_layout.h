#pragma once

#include "controller_input.h"

#include <array>
#include <cstdint>
#include <map>
#include <vector>

struct Area {
    int x, y, width, height; // y runs down from the top
};

// The picture keeps the 4:3 shape of a CRT, centred between the two control panels.
Area picture_area(int width, int height);

// What can be drawn: a button for each controller_action, the steering strip, the pad as it looks while driving
// and the knob of the strip.
enum { CONTROL_WHEEL = ACTION_COUNT, CONTROL_GAS, CONTROL_JUMP, CONTROL_BRAKE, CONTROL_KNOB, CONTROL_COUNT };

struct ControlSprite {
    int control;
    Area area;
    bool pressed;
    bool over_picture; // drawn see-through on screens with narrow panels
};

// The screen as the controls need it, in pixels.
struct ScreenShape {
    int width = 0, height = 0;
    int left = 0, top = 0, right = 0, bottom = 0; // taken by the camera
    float dp = 1;                                 // pixels per density-independent pixel
    bool operator==(const ScreenShape& o) const
    {
        return width == o.width && height == o.height && left == o.left && top == o.top && right == o.right &&
               bottom == o.bottom && dp == o.dp;
    }
};

// Places the on-screen controls beside the picture and turns fingers into game input.
//
// The right thumb rests on the middle of the pad and seldom lifts. While driving, the middle accelerates. From there a
// short drag up jumps and one to the left fires, both still accelerating, and a drag down brakes instead.
// Touching those parts of the pad directly does the same without accelerating. In menus the pad is up, confirm and down.
class TouchLayout {
public:
    explicit TouchLayout(ControllerInput& input) : input(input) {}

    // Returns true when the controls moved. Fingers on them are let go.
    bool set_screen(const ScreenShape& shape);
    // Driving has the steering strip where the menus have left and right, and another pad.
    void set_driving(bool on);

    void down(std::int32_t finger, float x, float y);
    void move(std::int32_t finger, float x, float y);
    void up(std::int32_t finger);
    void release_all();

    bool holding(int action) const { return pressed[action]; }
    const Area& area(int control) const { return areas[control]; }
    std::vector<ControlSprite> sprites() const;
    // True once after anything that changes sprites().
    bool take_changed();

private:
    enum class Owner { none, pause, left, wheel, pad };
    enum class Zone { none, middle, up, left, down };
    struct Finger {
        Owner owner;
        int action; // held down in the game, or -1
        float x, y;
        // On the pad: the zone, where drags are measured from and how far they must go.
        Zone zone = Zone::none;
        float from_x = 0, from_y = 0, reach = 0;
        bool gas = false; // has been in the middle
    };

    ControllerInput& input;
    ScreenShape screen;
    std::array<Area, CONTROL_COUNT> areas{};
    Area pad{};
    std::map<std::int32_t, Finger> fingers;
    std::array<bool, 5> lit{}; // zones with a finger
    std::array<bool, ACTION_COUNT> pressed{};
    double wheel = 0;
    bool driving = false, changed = true;

    Finger find(float x, float y) const;
    int action_at(Owner owner, float x, float y, float slack) const;
    Zone zone_at(float x, float y) const;
    void drag(Finger& finger) const;
    int pad_action(const Finger& finger) const;
    void tap(const Finger& finger);
    void apply();
};
