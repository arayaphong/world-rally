#include "setup_page.h"
#include "setup_keys.h"
#include "little_endian.h"
#include <algorithm>
#include <array>

namespace wrf::front {
namespace {
constexpr int rumble_row = SETUP_PAD_COUNT;

// The key that plays the part of a button in the menus.
wrf_key menu_key(wrf_key key)
{
    switch (key) {
    case WRF_PAD_UP: return WRF_KEY_UP;
    case WRF_PAD_DOWN: return WRF_KEY_DOWN;
    case WRF_PAD_LEFT: return WRF_KEY_LEFT;
    case WRF_PAD_RIGHT: return WRF_KEY_RIGHT;
    case WRF_PAD_A: return WRF_KEY_ENTER;
    default: return key;
    }
}

bool is_sideways(wrf_key key) { return key == WRF_KEY_LEFT || key == WRF_KEY_RIGHT; }

// ROAD of the DOS game reads the keys from this second list, in the order up, down, left, right, jump and weapon.
void update_control_map(Setup& setup)
{
    static constexpr std::array<std::uint16_t, 8> actions{4, 8, 1, 2, 16, 32, 64, 128};
    std::ranges::transform(actions, setup.control_map.begin(), [&](std::uint16_t action) -> std::uint8_t {
        for (std::size_t i = 0; i < setup.bindings.size(); ++i)
            if (load_le<std::uint16_t>(setup.action_masks, 2 * i) == action) return setup.bindings[i];
        return 0;
    });
}
}  // namespace

SetupPage::SetupPage(Context& context)
    : context_(context), small_font_(load_small_font(context.host)), large_font_(load_large_font(context.host)),
      tile_(load_image(context.host, "assets/DATA/SETUP4.png")), labels_(SetupLabels::load(context.host, context.setup))
{
    context.reads_gamepad = true;
    context.palette = tile_.palette;
    open(Page::root);
}

wrf_result_v2 SetupPage::update(Key key, wrf_state_v2& state)
{
    key = translate(key);
    const auto sound = key ? sound_of(*key) : std::nullopt;
    const bool done = key && press(*key);
    preview_volume();
    // After the preview, because changing the track cuts off effects.
    if (sound && context_.setup.effects_enabled()) {
        context_.host.set_effect_volume(context_.setup.effect_level());
        context_.play(*sound);
    }
    draw();
    const auto result = done ? go_to_start(state) : stay();
    context_.show();
    return result;
}

int SetupPage::row_count() const
{
    switch (page()) {
    case Page::root: return 7;
    case Page::sound: return 6;
    case Page::controls: return 4;
    case Page::graphics: return 8;
    case Page::keys: return 8;
    case Page::joystick: return rumble_row + 3;
    case Page::choices: return int(option_->choices.size());
    }
    std::unreachable();
}

bool SetupPage::is_rumble(int row) const { return page() == Page::joystick && row == rumble_row; }

const Option* SetupPage::option_of(int row) const
{
    if (page() == Page::root && (row == 3 || row == 4)) return &root_options[row - 3];
    if (page() == Page::graphics && row < 3) return &graphics_options[row];
    return nullptr;
}

std::optional<Channel> SetupPage::selected_volume() const
{
    if (page() == Page::sound && row() == effect_volume_row) return Channel::effects;
    if (page() == Page::sound && row() == music_volume_row) return Channel::music;
    return std::nullopt;
}

Key SetupPage::translate(Key key) const
{
    if (!key) return key;
    if (key == WRF_PAD_START || key == WRF_PAD_BACK) return wrf_key{WRF_KEY_ESCAPE};
    if (binding_ && page() == Page::joystick)
        return key == WRF_KEY_ESCAPE || setup_pad_label(*key) ? key : std::nullopt;
    return menu_key(*key);
}

// The same sounds as in START. Escape is silent there too.
std::optional<Sound> SetupPage::sound_of(wrf_key key) const
{
    const auto accept_if = [](bool heard) { return heard ? std::optional(Sound::accept) : std::nullopt; };
    if (binding_)
        return accept_if(key != WRF_KEY_ESCAPE && (page() == Page::joystick || labels_.can_bind(setup_key_byte(key))));
    if (key == WRF_KEY_UP || key == WRF_KEY_DOWN) return Sound::move;
    if (selected_volume()) return std::nullopt;
    const bool toggles = is_rumble(row()) || (page() == Page::sound && !is_last_row(row()));
    return accept_if(is_confirm(key) || (toggles && is_sideways(key)));
}

bool SetupPage::press(wrf_key key)
{
    const int row = this->row();
    if (binding_) {
        bind(key);
    } else if (key == WRF_KEY_UP || key == WRF_KEY_DOWN) {
        move(key == WRF_KEY_UP ? -1 : 1);
    } else if (key == WRF_KEY_ESCAPE || (is_confirm(key) && is_last_row(row))) {
        return close(key != WRF_KEY_ESCAPE && row == row_count() - 2);
    } else if (is_confirm(key) || is_sideways(key)) {
        if (page() == Page::sound && !is_last_row(row)) change_sound(key);
        else if (is_rumble(row)) context_.setup.rumble_disabled = !context_.setup.rumble_disabled;
        else if (is_confirm(key)) choose();
    }
    return false;
}

bool SetupPage::close(bool accept)
{
    if (page() == Page::root) {
        if (accept) {
            update_control_map(context_.setup);
            context_.setup.save(context_.host);
        }
        return true;
    }
    if (!accept) context_.setup = levels_.back().before;
    levels_.pop_back();
    return false;
}

void SetupPage::bind(wrf_key key)
{
    Setup& setup = context_.setup;
    if (key != WRF_KEY_ESCAPE && page() == Page::joystick) {
        auto buttons = setup.pad_buttons();
        if (buttons[row()] != key) {
            std::ranges::replace(buttons, key, wrf_key{SETUP_PAD_UNBOUND});
            buttons[row()] = key;
            setup.stored_pad_buttons = buttons;
        }
    } else if (key != WRF_KEY_ESCAPE) {
        const std::uint8_t code = setup_key_byte(key);
        if (!labels_.can_bind(code)) return;
        setup.bindings[row()] = code;
    }
    binding_ = false;
}

void SetupPage::move(int step)
{
    int& row = levels_.back().row;
    const auto is_silent = [&] {
        const auto volume = selected_volume();
        return volume && !is_on(context_.setup, *volume);
    };
    do row = (row + step + row_count()) % row_count();
    while (is_silent());
}

void SetupPage::change_sound(wrf_key key)
{
    Setup& setup = context_.setup;
    if (const auto volume = selected_volume()) {
        if (is_sideways(key)) set_bars(setup, *volume, std::clamp(bars(setup, *volume) + (key == WRF_KEY_LEFT ? -1 : 1), 1, max_bars));
    } else {
        toggle(setup, row() == effects_row ? Channel::effects : Channel::music);
    }
}

void SetupPage::choose()
{
    Setup& setup = context_.setup;
    const int row = this->row();
    if (const Option* option = option_of(row)) return open(*option);
    switch (page()) {
    case Page::root: return open(std::array{Page::sound, Page::controls, Page::graphics}.at(row));
    case Page::controls: return open(row == 0 ? Page::keys : Page::joystick);
    case Page::graphics: setup.*graphics_switches.at(row - graphics_options.size()) ^= 1; return;
    case Page::keys:
    case Page::joystick: binding_ = true; return;
    case Page::choices:
        setup.*option_->setting = option_->choices[row].value;
        levels_.pop_back();
        if (option_->setting == &Setup::language || option_->setting == &Setup::keyboard)
            labels_ = SetupLabels::load(context_.host, setup);
        return;
    case Page::sound: return;
    }
}

void SetupPage::open(Page page) { levels_.push_back({page, 0, context_.setup}); }

void SetupPage::open(const Option& option)
{
    option_ = &option;
    open(Page::choices);
    if (const int selected = option.selected(context_.setup); selected < row_count()) levels_.back().row = selected;
}

// The rows of the volumes play a sample for as long as the cursor stays on them.
void SetupPage::preview_volume()
{
    const Host& host = context_.host;
    const auto channel = selected_volume();
    const auto wanted = channel ? std::optional(std::pair(*channel, bars(context_.setup, *channel))) : std::nullopt;
    if (wanted == preview_) return;
    const bool moved = !wanted || !preview_ || wanted->first != preview_->first;
    if (moved && preview_) host.play_track(0, 0);
    preview_ = wanted;
    if (channel == Channel::music) {
        context_.play_track(12);
    } else if (channel == Channel::effects) {
        host.set_effect_volume(context_.setup.effect_level());
        if (moved) host.set_engine(120, true);
    }
}

}  // namespace wrf::front
