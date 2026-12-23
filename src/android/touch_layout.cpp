#include "touch_layout.h"

#include <algorithm>
#include <cmath>

namespace {

// Sizes in dp. A finger may land a little outside a button, and drift further once it holds one.
constexpr float margin = 12, bottom_margin = 24, gap = 8;
constexpr float narrowest_panel = 112, widest_panel = 188, tallest_panel = 240; // two buttons of 52 at least
constexpr float pause_height = 48, widest_pause = 120, knob_size = 52, tallest_wheel = 132;
constexpr float landing_slack = 16, drifting_slack = 44;

Area united(const Area& a, const Area& b)
{
    const int x = std::min(a.x, b.x), y = std::min(a.y, b.y);
    return {x, y, std::max(a.x + a.width, b.x + b.width) - x, std::max(a.y + a.height, b.y + b.height) - y};
}

bool inside(const Area& area, float x, float y, float slack)
{
    return x >= area.x - slack && x < area.x + area.width + slack && y >= area.y - slack &&
           y < area.y + area.height + slack;
}

bool overlaps(const Area& a, const Area& b)
{
    return a.x < b.x + b.width && b.x < a.x + a.width && a.y < b.y + b.height && b.y < a.y + a.height;
}

} // namespace

Area picture_area(int width, int height)
{
    const int shown_width = std::min(width, height * 4 / 3), shown_height = std::min(height, width * 3 / 4);
    return {(width - shown_width) / 2, (height - shown_height) / 2, shown_width, shown_height};
}

bool TouchLayout::set_screen(const ScreenShape& shape)
{
    if (shape == screen) return false;
    release_all();
    screen = shape;
    changed = true;
    const auto px = [&](float dp) { return static_cast<int>(std::lround(dp * shape.dp)); };
    const auto picture = picture_area(shape.width, shape.height);
    const auto panel_width = [&](int room) {
        return std::clamp(room - px(margin) - px(gap), px(narrowest_panel), px(widest_panel));
    };
    const int left_width = panel_width(picture.x - shape.left);
    const int right_width = panel_width(shape.width - picture.x - picture.width - shape.right);
    const int left = shape.left + px(margin), top = shape.top + px(margin);
    const int right = shape.width - shape.right - px(margin) - right_width;
    const int bottom = shape.height - shape.bottom - px(bottom_margin);
    const int height = std::min(px(tallest_panel), (bottom - top) * 3 / 4);

    // Jump and accelerate above weapon and brake, with the upper pair taller.
    const int column = (right_width - px(gap)) / 2, second = right + right_width - column;
    const int lower = (height - px(gap)) * 20 / 47, upper = height - px(gap) - lower;
    areas[ACTION_CONFIRM] = {right, bottom - height, column, upper};
    areas[ACTION_UP] = {second, bottom - height, column, upper};
    areas[ACTION_WEAPON] = {right, bottom - lower, column, lower};
    areas[ACTION_DOWN] = {second, bottom - lower, column, lower};

    const int strip = std::min(px(tallest_wheel), height), strip_top = bottom - (height + strip) / 2;
    const int half = (left_width - px(gap)) / 2;
    areas[CONTROL_WHEEL] = {left, strip_top, left_width, strip};
    areas[ACTION_LEFT] = {left, strip_top, half, strip};
    areas[ACTION_RIGHT] = {left + left_width - half, strip_top, half, strip};
    areas[CONTROL_KNOB] = {0, 0, px(knob_size), px(knob_size)};
    areas[ACTION_PAUSE] = {left, top, std::min(left_width, px(widest_pause)), px(pause_height)};
    return true;
}

void TouchLayout::set_driving(bool on)
{
    if (on == driving) return;
    driving = on;
    changed = true;
    for (auto& [id, finger] : fingers) {
        if (finger.owner != Owner::left && finger.owner != Owner::wheel) continue;
        // A thumb already waiting there can steer at once. It must not press a menu button by accident.
        finger = driving ? find(finger.x, finger.y) : Finger{Owner::none, -1, finger.x, finger.y};
    }
    apply();
}

// The button of a group under the finger, which has no gaps because the nearest one is taken.
int TouchLayout::action_at(Owner owner, float x, float y, float slack) const
{
    slack *= screen.dp;
    if (owner == Owner::pause) return inside(areas[ACTION_PAUSE], x, y, slack) ? ACTION_PAUSE : -1;
    if (owner == Owner::left) {
        const auto& all = areas[CONTROL_WHEEL];
        if (!inside(all, x, y, slack)) return -1;
        return x < all.x + all.width / 2.f ? ACTION_LEFT : ACTION_RIGHT;
    }
    const auto &first = areas[ACTION_CONFIRM], &last = areas[ACTION_DOWN];
    if (owner != Owner::right || !inside(united(first, last), x, y, slack)) return -1;
    const bool right = x >= (first.x + first.width + last.x) / 2.f;
    const bool lower = y >= (first.y + first.height + last.y) / 2.f;
    return lower ? (right ? ACTION_DOWN : ACTION_WEAPON) : (right ? ACTION_UP : ACTION_CONFIRM);
}

TouchLayout::Finger TouchLayout::find(float x, float y) const
{
    for (const auto owner : {Owner::pause, Owner::right}) {
        const int action = action_at(owner, x, y, landing_slack);
        if (action >= 0) return {owner, action, x, y};
    }
    const int side = action_at(Owner::left, x, y, landing_slack);
    if (side < 0) return {Owner::none, -1, x, y};
    if (!driving) return {Owner::left, side, x, y};
    const bool taken = std::any_of(fingers.begin(), fingers.end(),
                                   [](const auto& f) { return f.second.owner == Owner::wheel; });
    return {taken ? Owner::none : Owner::wheel, -1, x, y};
}

void TouchLayout::down(std::int32_t finger, float x, float y)
{
    fingers.erase(finger);
    fingers.emplace(finger, find(x, y));
    apply();
}

void TouchLayout::move(std::int32_t finger, float x, float y)
{
    const auto found = fingers.find(finger);
    if (found == fingers.end()) return;
    auto& f = found->second;
    f = {f.owner, action_at(f.owner, x, y, drifting_slack), x, y};
    if (f.owner == Owner::wheel) f.action = -1;
    apply();
}

void TouchLayout::up(std::int32_t finger)
{
    if (fingers.erase(finger)) apply();
}

void TouchLayout::release_all()
{
    fingers.clear();
    apply();
}

// Called after every single event, so a tap shorter than a frame still reaches the game.
void TouchLayout::apply()
{
    std::array<bool, ACTION_COUNT> now{};
    double position = 0;
    for (const auto& [id, finger] : fingers) {
        if (finger.action >= 0) now[finger.action] = true;
        if (finger.owner != Owner::wheel) continue;
        const auto& strip = areas[CONTROL_WHEEL];
        const double offset = (finger.x - strip.x - strip.width / 2.) / (strip.width / 2.);
        // A small rest zone in the middle, and full lock a little before the end, as on the web.
        position = std::copysign(std::clamp((std::abs(offset) - .08) / .77, 0., 1.), offset);
    }
    // Releases first, so a finger sliding from accelerate to brake never holds both.
    for (const bool press : {false, true})
        for (int action = 0; action < ACTION_COUNT; ++action)
            if (now[action] != pressed[action] && now[action] == press) input.set_action(action, press);
    changed |= now != pressed || position != wheel;
    pressed = now;
    wheel = position;
    input.set_slider(wheel);
}

std::vector<ControlSprite> TouchLayout::sprites() const
{
    std::vector<ControlSprite> result;
    const auto picture = picture_area(screen.width, screen.height);
    const auto add = [&](int control, const Area& area, bool on) {
        result.push_back({control, area, on, overlaps(area, picture)});
    };
    for (const int action : {ACTION_PAUSE, ACTION_CONFIRM, ACTION_UP, ACTION_WEAPON, ACTION_DOWN})
        add(action, areas[action], pressed[action]);
    if (!driving) {
        add(ACTION_LEFT, areas[ACTION_LEFT], pressed[ACTION_LEFT]);
        add(ACTION_RIGHT, areas[ACTION_RIGHT], pressed[ACTION_RIGHT]);
        return result;
    }
    const bool held = std::any_of(fingers.begin(), fingers.end(),
                                  [](const auto& f) { return f.second.owner == Owner::wheel; });
    const auto& strip = areas[CONTROL_WHEEL];
    add(CONTROL_WHEEL, strip, held);
    auto knob = areas[CONTROL_KNOB];
    const double travel = (strip.width - knob.width) / 2. - 4 * screen.dp;
    knob.x = static_cast<int>(std::lround(strip.x + (strip.width - knob.width) / 2. + wheel * travel));
    knob.y = strip.y + (strip.height - knob.height) / 2;
    add(CONTROL_KNOB, knob, held);
    return result;
}

bool TouchLayout::take_changed()
{
    const bool was = changed;
    changed = false;
    return was;
}
