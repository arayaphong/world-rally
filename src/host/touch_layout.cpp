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
constexpr float brake_width = 64, brake_height = 48;

// The floating pad has the same size on every screen. ControlArt.java and controls.js cut the round button out of
// the other parts.
constexpr float pad_ring = 61, jump_width = 116, jump_height = 80, jump_top = 125;
constexpr float weapon_width = 80, weapon_height = 88, weapon_left = 114;

// Drifting thumbs are slow and deliberate pushes are fast: about 4 mm within the time of five frames.
constexpr float push_distance = 24;
constexpr std::int64_t push_time = 80; // milliseconds
// How far past the diagonal a sweep changes the button, so that a thumb resting there does not fire and jump in turn.
constexpr float sweep_margin = 1.3f;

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

bool TouchLayout::set_screen(const ScreenShape& wanted)
{
    ScreenShape shape = wanted;
    if (!shape.picture.width) shape.picture = picture_area(shape.width, shape.height);
    if (shape == screen) return false;
    release_all();
    screen = shape;
    changed = true;
    const auto px = [&](float dp) { return static_cast<int>(std::lround(dp * shape.dp)); };
    const auto& picture = shape.picture;
    const int beside_right = shape.width - picture.x - picture.width, below = picture.y + picture.height;
    const bool upright = shape.height - below > shape.width / 2; // a tablet only has a strip there
    zone_top = upright ? below : 0;
    const auto panel_width = [&](int room) {
        return std::clamp(room - px(margin) - px(gap), px(narrowest_panel), px(widest_panel));
    };
    const int left_width = panel_width((upright ? shape.width / 2 : picture.x) - shape.left);
    const int right_width = panel_width((upright ? shape.width / 2 : beside_right) - shape.right);
    const int left = shape.left + px(margin), top = (upright ? below : shape.top) + px(margin);
    const int right = shape.width - shape.right - px(margin) - right_width;
    const int bottom = shape.height - shape.bottom - px(bottom_margin);
    const int height = std::min(px(tallest_panel), (bottom - top) * 3 / 4);

    // Menus: confirm in the round middle at the right edge, over up and down.
    const int middle = std::min({px(middle_size), right_width - px(weapon_room), height * 47 / 100}), ring = px(middle_ring);
    const int column = middle * 26 / 25, column_x = right + right_width - column, part = height / 3;
    const int middle_x = column_x + (column - middle) / 2, middle_y = bottom - height / 2 - middle / 2;
    areas[ACTION_CONFIRM] = {middle_x - ring, middle_y - ring, middle + 2 * ring, middle + 2 * ring};
    areas[ACTION_UP] = {column_x, bottom - height, column, part};
    areas[ACTION_DOWN] = {column_x, bottom - part, column, part};
    areas[CONTROL_GAS] = {-px(pad_ring), -px(pad_ring), 2 * px(pad_ring), 2 * px(pad_ring)};
    areas[CONTROL_JUMP] = {-px(jump_width) / 2, -px(jump_top), px(jump_width), px(jump_height)};
    areas[ACTION_WEAPON] = {-px(weapon_left), -px(weapon_height) / 2, px(weapon_width), px(weapon_height)};
    // As far from the bottom right corner as the pause button is from the top left one.
    areas[CONTROL_BRAKE] = {right + right_width - px(brake_width), shape.height - shape.bottom - px(margin) - px(brake_height),
                            px(brake_width), px(brake_height)};

    const int strip = std::min(px(tallest_wheel), height), strip_top = bottom - (height + strip) / 2;
    const int half = (left_width - px(gap)) / 2;
    areas[CONTROL_WHEEL] = {left, strip_top, left_width, strip};
    strip_y = strip_top;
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
        // A thumb already waiting there can drive at once, but braking needs a new touch. In a menu, the thumb that was
        // driving must not press a button by accident.
        const Finger idle{Owner::none, -1, finger.x, finger.y};
        finger = driving ? find(finger.x, finger.y) : idle;
        if (finger.owner == Owner::brake) finger = idle;
    }
    apply();
}

// The pause or menu button under the finger.
int TouchLayout::action_at(Owner owner, float x, float y, float slack) const
{
    slack *= screen.dp;
    if (owner == Owner::pause) return inside(areas[ACTION_PAUSE], x, y, slack) ? ACTION_PAUSE : -1;
    if (owner == Owner::arrows) {
        const auto& all = areas[CONTROL_WHEEL];
        if (!inside(all, x, y, slack)) return -1;
        return x < all.x + all.width / 2.f ? ACTION_LEFT : ACTION_RIGHT;
    }
    if (owner == Owner::menu) {
        const auto& middle = areas[ACTION_CONFIRM];
        if (std::hypot(x - middle.x - middle.width / 2.f, y - middle.y - middle.height / 2.f) <= middle.width / 2.f)
            return ACTION_CONFIRM;
        const int side = y < middle.y + middle.height / 2.f ? ACTION_UP : ACTION_DOWN;
        if (inside(areas[side], x, y, slack)) return side;
    }
    return -1;
}

TouchLayout::Finger TouchLayout::find(float x, float y) const
{
    const int pause = action_at(Owner::pause, x, y, landing_slack);
    if (pause >= 0) return {Owner::pause, pause, x, y};
    if (!driving) {
        for (const auto owner : {Owner::menu, Owner::arrows})
            if (const int action = action_at(owner, x, y, landing_slack); action >= 0) return {owner, action, x, y};
        return {Owner::none, -1, x, y};
    }
    if (y < zone_top) return {Owner::none, -1, x, y};
    if (inside(areas[CONTROL_BRAKE], x, y, 0)) return {Owner::brake, ACTION_DOWN, x, y};
    if (x >= screen.width / 2.f) return {Owner::pad, ACTION_UP, x, y, Push::none, x, y};
    const auto& strip = areas[CONTROL_WHEEL];
    const bool taken = std::any_of(fingers.begin(), fingers.end(),
                                   [](const auto& f) { return f.second.owner == Owner::wheel; });
    const bool steers = !taken && x < strip.x + strip.width + landing_slack * screen.dp;
    return {steers ? Owner::wheel : Owner::none, -1, x, y};
}

// Move the floating pad with the thumb, or find a push and wait for the thumb to come back from it.
void TouchLayout::follow(Finger& finger, std::int64_t time)
{
    if (finger.push != Push::none) {
        const float up = finger.middle_y - finger.y, left = finger.middle_x - finger.x;
        const bool jumping = finger.push == Push::up;
        const float here = jumping ? up : left, other = jumping ? left : up;
        const float enough = push_distance * screen.dp;
        if (other >= enough && other > here * sweep_margin) return push(finger, jumping ? Push::left : Push::up);
        const float out = std::max(up, left);
        finger.farthest = std::max(finger.farthest, out);
        // Thumbs seldom return the whole way, so half of it counts. A sweep to the other button may cut the corner.
        const bool sweeping = other > here * .4f;
        if (out > (sweeping ? std::min(finger.farthest / 2, enough) : finger.farthest / 2)) return;
        finger.push = Push::none;
        finger.trail.clear();
    }
    auto& trail = finger.trail;
    trail.push_back({finger.x, finger.y, time});
    // Keep where the thumb was at the start of the time span, even if it had been still for longer.
    while (trail.size() > 1 && trail[1].time <= time - push_time) trail.pop_front();
    finger.middle_x = finger.x;
    finger.middle_y = finger.y;
    const float up = trail.front().y - finger.y, left = trail.front().x - finger.x;
    const float right_or_left = std::abs(left), down_or_up = std::abs(up);
    const bool jumps = up >= push_distance * screen.dp && up >= right_or_left;
    if (!jumps && (left < push_distance * screen.dp || left <= down_or_up)) return;
    finger.middle_x = trail.front().x;
    finger.middle_y = trail.front().y;
    push(finger, jumps ? Push::up : Push::left);
}

// Jump or fire once. A held key would jump again at every landing. The race keeps a short press for a whole tick.
void TouchLayout::push(Finger& finger, Push button)
{
    finger.push = button;
    finger.farthest = std::max(finger.middle_y - finger.y, finger.middle_x - finger.x);
    const int action = button == Push::up ? ACTION_CONFIRM : ACTION_WEAPON;
    input.set_action(action, true);
    input.set_action(action, false);
}

// Show the steering strip at the height of the thumb, between the pause button and the end of the screen.
void TouchLayout::raise_strip(float y)
{
    const auto &strip = areas[CONTROL_WHEEL], &pause = areas[ACTION_PAUSE];
    const int highest = pause.y + pause.height + static_cast<int>(gap * screen.dp);
    const int lowest = screen.height - screen.bottom - static_cast<int>(margin * screen.dp) - strip.height;
    const int wanted = std::max(highest, std::min(lowest, static_cast<int>(std::lround(y)) - strip.height / 2));
    changed |= wanted != strip_y;
    strip_y = wanted;
}

void TouchLayout::down(std::int32_t finger, float x, float y, std::int64_t time)
{
    fingers.erase(finger);
    auto& f = fingers.emplace(finger, find(x, y)).first->second;
    if (f.owner == Owner::pad) {
        f.trail.push_back({x, y, time});
        changed = true;
    }
    if (f.owner == Owner::wheel) raise_strip(y);
    apply();
}

void TouchLayout::move(std::int32_t finger, float x, float y, std::int64_t time)
{
    const auto found = fingers.find(finger);
    if (found == fingers.end()) return;
    auto& f = found->second;
    const bool moved = x != f.x || y != f.y;
    f.x = x;
    f.y = y;
    if (f.owner == Owner::pad) {
        follow(f, time);
        changed |= moved;
    }
    if (f.owner == Owner::wheel) raise_strip(y);
    // The brake and the buttons on the right of a menu keep their finger, so that a drag chooses nothing else.
    if (f.owner == Owner::pause || f.owner == Owner::arrows) f.action = action_at(f.owner, x, y, drifting_slack);
    apply();
}

void TouchLayout::up(std::int32_t finger)
{
    if (!fingers.erase(finger)) return;
    changed = true;
    apply();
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
        // A small rest zone in the middle, and full lock a little before the end.
        position = std::copysign(std::clamp((std::abs(offset) - .08) / .77, 0., 1.), offset);
    }
    // Another finger may brake while the thumb still accelerates.
    if (driving && now[ACTION_DOWN]) now[ACTION_UP] = false;
    // Releases first, so that the game never sees both.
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
    const auto add = [&](int control, const Area& area, bool on) {
        result.push_back({control, area, on, overlaps(area, screen.picture)});
    };
    const auto button = [&](int action) { add(action, areas[action], pressed[action]); };
    button(ACTION_PAUSE);
    if (!driving) {
        // Confirm comes last, because it covers the others.
        for (const int action : {ACTION_LEFT, ACTION_RIGHT, ACTION_UP, ACTION_DOWN, ACTION_CONFIRM}) button(action);
        return result;
    }
    add(CONTROL_BRAKE, areas[CONTROL_BRAKE], pressed[ACTION_DOWN]);
    const bool held = std::any_of(fingers.begin(), fingers.end(),
                                  [](const auto& f) { return f.second.owner == Owner::wheel; });
    auto strip = areas[CONTROL_WHEEL];
    strip.y = strip_y;
    add(CONTROL_WHEEL, strip, held);
    auto knob = areas[CONTROL_KNOB];
    const double travel = (strip.width - knob.width) / 2. - 4 * screen.dp;
    knob.x = static_cast<int>(std::lround(strip.x + (strip.width - knob.width) / 2. + wheel * travel));
    knob.y = strip.y + (strip.height - knob.height) / 2;
    add(CONTROL_KNOB, knob, held);
    for (const auto& [id, finger] : fingers) {
        if (finger.owner != Owner::pad) continue;
        const auto part = [&, &f = finger](int control, bool on) {
            auto area = areas[control];
            area.x += static_cast<int>(std::lround(f.middle_x));
            area.y += static_cast<int>(std::lround(f.middle_y));
            result.push_back({control, area, on, false}); // its images are see-through already
        };
        part(ACTION_WEAPON, finger.push == Push::left);
        part(CONTROL_JUMP, finger.push == Push::up);
        part(CONTROL_GAS, pressed[ACTION_UP]);
    }
    return result;
}

bool TouchLayout::take_changed()
{
    const bool was = changed;
    changed = false;
    return was;
}
