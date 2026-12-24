#pragma once

#include "controller_input.h"

#include <array>
#include <cstdint>
#include <deque>
#include <map>
#include <vector>

struct Area {
    int x, y, width, height; // y runs down from the top
};

// The picture keeps the 4:3 shape of a CRT, centred between the two control panels.
Area picture_area(int width, int height);

// What can be drawn: a button for each controller_action, the steering strip and its knob, the brake button, and the
// floating pad, whose third part is ACTION_WEAPON.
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
    Area picture{};                               // picture_area() unless given
    bool operator==(const ScreenShape& o) const
    {
        return width == o.width && height == o.height && left == o.left && top == o.top && right == o.right &&
               bottom == o.bottom && dp == o.dp && picture.x == o.picture.x && picture.y == o.picture.y &&
               picture.width == o.picture.width && picture.height == o.picture.height;
    }
};

// Places the on-screen controls beside the picture and turns fingers into game input.
//
// The player watches the road, so the controls come to the thumbs. While driving, a touch anywhere on the right half
// accelerates and shows a pad around the thumb. The pad follows a thumb that drifts. A fast push up jumps and one to
// the left fires. The pad then stays where the push began until the thumb comes back. Until then the thumb can sweep
// from one of these buttons to the other at any speed, since the road may ask for a jump right after a shot. Braking is rare and costly by
// mistake, so it needs a new touch on a small button. The left side steers over the full height of the screen.
// Its strip follows the thumb up and down only: with the centre fixed, a tap on either side and a sweep across both
// steer at once. Menus have fixed buttons. On an upright screen all of this moves below the picture.
class TouchLayout {
public:
    explicit TouchLayout(ControllerInput& input) : input(input) {}

    // Returns true when the controls moved. Fingers on them are let go.
    bool set_screen(const ScreenShape& shape);
    // Driving has the steering strip where the menus have left and right, and the floating pad and the brake for the
    // buttons on the right.
    void set_driving(bool on);

    // Times are in milliseconds from any fixed start, like eventTime in GameActivity. Only its history has nanoseconds.
    void down(std::int32_t finger, float x, float y, std::int64_t time);
    void move(std::int32_t finger, float x, float y, std::int64_t time);
    void up(std::int32_t finger);
    void release_all();

    bool holding(int action) const { return pressed[action]; }
    // The parts of the floating pad are placed relative to its middle.
    const Area& area(int control) const { return areas[control]; }
    std::vector<ControlSprite> sprites() const;
    // True once after anything that changes sprites().
    bool take_changed();

private:
    enum class Owner { none, pause, arrows, menu, wheel, pad, brake };
    enum class Push { none, up, left };
    struct Sample {
        float x, y;
        std::int64_t time;
    };
    struct Finger {
        Owner owner;
        int action; // held down in the game, or -1
        float x, y;
        // On the floating pad: its middle, the push under way with the farthest it got, and the latest movement.
        Push push = Push::none;
        float middle_x = 0, middle_y = 0, farthest = 0;
        std::deque<Sample> trail{};
    };

    ControllerInput& input;
    ScreenShape screen;
    std::array<Area, CONTROL_COUNT> areas{};
    std::map<std::int32_t, Finger> fingers;
    std::array<bool, ACTION_COUNT> pressed{};
    double wheel = 0;
    int zone_top = 0; // fingers above this do nothing in a race
    int strip_y = 0; // where the steering strip was last used
    bool driving = false, changed = true;

    Finger find(float x, float y) const;
    int action_at(Owner owner, float x, float y, float slack) const;
    void follow(Finger& finger, std::int64_t time);
    void push(Finger& finger, Push button);
    void raise_strip(float y);
    void apply();
};
