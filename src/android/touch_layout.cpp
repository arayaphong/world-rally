#include "touch_layout.h"

#include <algorithm>
#include <cmath>

namespace {

// Sizes in dp. A finger may land a little outside a button, and drift further once it holds one.
constexpr float margin = 12, bottom_margin = 24, gap = 8;
constexpr float narrowest_panel = 112, widest_panel = 188, tallest_panel = 240; // two buttons of 52 at least
constexpr float pause_height = 48, widest_pause = 120, knob_size = 52, tallest_wheel = 132;
constexpr float landing_slack = 16, drifting_slack = 44;
constexpr float middle_size = 112, middle_ring = 5; // the round button and the dark ring that sets it apart
constexpr float weapon_room = 52; // what the round button leaves beside it on narrow panels
constexpr float drag_reach = 30, drag_return = 12;  // about 5 mm to act, and 2 mm less to come back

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

    // The round middle at the right edge, over the parts above, below and to the left of it.
    pad = {right, bottom - height, right_width, height};
    const int middle = std::min({px(middle_size), right_width - px(weapon_room), height * 47 / 100}), ring = px(middle_ring);
    const int column = middle * 26 / 25, column_x = right + right_width - column, part = height / 3;
    const int middle_x = column_x + (column - middle) / 2, middle_y = bottom - height / 2 - middle / 2;
    areas[ACTION_CONFIRM] = {middle_x - ring, middle_y - ring, middle + 2 * ring, middle + 2 * ring};
    areas[ACTION_UP] = {column_x, bottom - height, column, part};
    areas[ACTION_DOWN] = {column_x, bottom - part, column, part};
    // ControlArt.java writes the label in the 70% that the middle leaves free.
    const int weapon_width = (middle_x - ring - right) * 10 / 7, weapon_height = middle * 4 / 5;
    areas[ACTION_WEAPON] = {right, middle_y + (middle - weapon_height) / 2, weapon_width, weapon_height};
    areas[CONTROL_GAS] = areas[ACTION_CONFIRM];
    areas[CONTROL_JUMP] = areas[ACTION_UP];
    areas[CONTROL_BRAKE] = areas[ACTION_DOWN];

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
        if (finger.owner == Owner::none || finger.owner == Owner::pause) continue;
        // A thumb already waiting there can drive at once. It must not press a menu button by accident.
        finger = driving ? find(finger.x, finger.y) : Finger{Owner::none, -1, finger.x, finger.y};
    }
    apply();
}

// The pause button or the menu arrow under the finger.
int TouchLayout::action_at(Owner owner, float x, float y, float slack) const
{
    slack *= screen.dp;
    if (owner == Owner::pause) return inside(areas[ACTION_PAUSE], x, y, slack) ? ACTION_PAUSE : -1;
    if (owner == Owner::left) {
        const auto& all = areas[CONTROL_WHEEL];
        if (!inside(all, x, y, slack)) return -1;
        return x < all.x + all.width / 2.f ? ACTION_LEFT : ACTION_RIGHT;
    }
    return -1;
}

// The part of the pad under a finger that lands. Between the parts, the nearest direction counts.
TouchLayout::Zone TouchLayout::zone_at(float x, float y) const
{
    if (!inside(pad, x, y, landing_slack * screen.dp)) return Zone::none;
    const auto& middle = areas[ACTION_CONFIRM];
    const float dx = x - middle.x - middle.width / 2.f, dy = y - middle.y - middle.height / 2.f;
    if (std::hypot(dx, dy) <= middle.width / 2.f) return Zone::middle;
    if (inside(areas[ACTION_UP], x, y, 0) || (dy < 0 && -dy >= std::abs(dx))) return Zone::up;
    if (inside(areas[ACTION_DOWN], x, y, 0) || (dy > 0 && dy >= std::abs(dx))) return Zone::down;
    return dx < 0 ? Zone::left : Zone::middle;
}

// Follow a finger that moves on the pad while driving. It stays in its zone until it has clearly come back.
void TouchLayout::drag(Finger& finger) const
{
    const float dx = finger.x - finger.from_x, dy = finger.y - finger.from_y;
    const auto along = [&](Zone zone) { return zone == Zone::up ? -dy : zone == Zone::down ? dy : -dx; };
    const float away = std::max({-dy, dy, -dx});
    const bool to_side = finger.zone != Zone::middle;
    // A finger that landed beside the round button does what it landed on until it is well inside the button.
    if (!finger.gas && std::hypot(dx, dy) > finger.reach - drag_return * screen.dp) return;
    if (to_side && along(finger.zone) >= finger.reach - drag_return * screen.dp && along(finger.zone) * 1.5f >= away) return;
    finger.zone = Zone::middle;
    if (away >= finger.reach) finger.zone = -dx >= std::abs(dy) ? Zone::left : dy < 0 ? Zone::up : Zone::down;
    if (finger.zone == Zone::middle) finger.gas = true;
}

int TouchLayout::pad_action(const Finger& finger) const
{
    if (!driving) {
        return finger.zone == Zone::up ? ACTION_UP : finger.zone == Zone::down ? ACTION_DOWN :
               finger.zone == Zone::middle ? ACTION_CONFIRM : -1;
    }
    return finger.zone == Zone::down ? ACTION_DOWN : finger.gas ? ACTION_UP : -1;
}

// Jump or fire once. A held key would jump again at every landing. The race keeps a short press for a whole tick.
void TouchLayout::tap(const Finger& finger)
{
    if (!driving || (finger.zone != Zone::up && finger.zone != Zone::left)) return;
    const int action = finger.zone == Zone::up ? ACTION_CONFIRM : ACTION_WEAPON;
    input.set_action(action, true);
    input.set_action(action, false);
}

TouchLayout::Finger TouchLayout::find(float x, float y) const
{
    const int pause = action_at(Owner::pause, x, y, landing_slack);
    if (pause >= 0) return {Owner::pause, pause, x, y};
    if (const auto zone = zone_at(x, y); zone != Zone::none) {
        const auto& middle = areas[ACTION_CONFIRM];
        Finger finger{Owner::pad, -1, x, y, zone, x, y, drag_reach * screen.dp, zone == Zone::middle};
        if (zone != Zone::middle) {
            // Coming from outside, it is in the middle once it is on the round button.
            finger.from_x = middle.x + middle.width / 2.f;
            finger.from_y = middle.y + middle.height / 2.f;
            finger.reach = middle.width / 2.f;
        }
        finger.action = pad_action(finger);
        return finger;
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
    tap(fingers.emplace(finger, find(x, y)).first->second);
    apply();
}

void TouchLayout::move(std::int32_t finger, float x, float y)
{
    const auto found = fingers.find(finger);
    if (found == fingers.end()) return;
    auto& f = found->second;
    if (f.owner == Owner::pad) {
        const auto before = f.zone;
        f.x = x;
        f.y = y;
        if (driving) drag(f); // a menu button keeps its finger, so that a drag chooses nothing else
        f.action = pad_action(f);
        if (f.zone != before) tap(f);
        apply();
        return;
    }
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
    decltype(lit) now_lit{};
    double position = 0;
    for (const auto& [id, finger] : fingers) {
        if (finger.action >= 0) now[finger.action] = true;
        now_lit[static_cast<int>(finger.zone)] = true;
        if (finger.owner != Owner::wheel) continue;
        const auto& strip = areas[CONTROL_WHEEL];
        const double offset = (finger.x - strip.x - strip.width / 2.) / (strip.width / 2.);
        // A small rest zone in the middle, and full lock a little before the end, as on the web.
        position = std::copysign(std::clamp((std::abs(offset) - .08) / .77, 0., 1.), offset);
    }
    // Releases first, so a finger dragged from accelerate to brake never holds both.
    for (const bool press : {false, true})
        for (int action = 0; action < ACTION_COUNT; ++action)
            if (now[action] != pressed[action] && now[action] == press) input.set_action(action, press);
    changed |= now != pressed || now_lit != lit || position != wheel;
    lit = now_lit;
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
    const auto on = [&](Zone zone) { return lit[static_cast<int>(zone)]; };
    add(ACTION_PAUSE, areas[ACTION_PAUSE], pressed[ACTION_PAUSE]);
    if (driving) add(ACTION_WEAPON, areas[ACTION_WEAPON], on(Zone::left));
    // The middle comes last, because it covers the others.
    add(driving ? int{CONTROL_JUMP} : ACTION_UP, areas[ACTION_UP], on(Zone::up));
    add(driving ? int{CONTROL_BRAKE} : ACTION_DOWN, areas[ACTION_DOWN], on(Zone::down));
    add(driving ? int{CONTROL_GAS} : ACTION_CONFIRM, areas[ACTION_CONFIRM], driving ? pressed[ACTION_UP] : on(Zone::middle));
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
