// How the pages of SETUP look.
#include "setup_page.h"
#include "setup_keys.h"
#include <algorithm>
#include <array>
#include <format>

namespace wrf::front {
namespace {
constexpr int font_size = 8;

int centered(const std::string& text) { return (screen_width - int(text.size()) * font_size) / 2; }

// The colors of the text from here to the same place nine rows below. Its brighter ones become red.
void highlight(Frame& frame, int left, int top)
{
    for (auto& color : frame.pixels().subspan((top - 1) * screen_width + left, 9 * screen_width))
        if (color >= 0xf0) color -= 0x10;
}

constexpr std::uint8_t outline = 0xf4, bright = 0xfb, dim = 1;

void draw_bars(Frame& frame, int left, int top, int count)
{
    constexpr int width = 6, height = 8;
    const auto screen = frame.view();
    for (int bar = 0; bar < max_bars; ++bar, left += width + 2) {
        fill(screen, left, top, width, 1, outline);
        fill(screen, left, top + height - 1, width, 1, outline);
        fill(screen, left, top, 1, height, outline);
        fill(screen, left + width - 1, top, 1, height, outline);
        if (bar < count) fill(screen, left + 1, top + 1, width - 2, height - 2, bright);
    }
}
}  // namespace

void SetupPage::draw() const
{
    static constexpr std::array titles{label::setup, label::sound, label::controls, label::graphics, label::keyboard, label::joystick};
    const auto screen = context_.frame.view();
    draw_tiled(screen, tile_.view(), context_.ticks, context_.ticks);
    draw_centered(screen, large_font_, 14, text(page() == Page::choices ? option_->title : titles.at(std::to_underlying(page()))));
    for (int row = 0; row < row_count(); ++row) draw_row(row);
    if (page() == Page::joystick) draw_joystick_help();
    else draw_text(screen, small_font_, 0, 188, text(label::help));
}

void SetupPage::draw_row(int row) const
{
    static constexpr std::array root_rows{label::sound, label::controls_row, label::graphics_row};
    std::string words;
    int top = 70 + row * 10;
    if (is_last_row(row)) {
        const bool cancels = row == row_count() - 1;
        top = cancels ? 160 : 150;
        words = page() == Page::root ? text(cancels ? label::quit : label::save) : text(cancels ? label::cancel : label::accept);
    } else if (const Option* option = option_of(row)) {
        words = option_text(*option);
    } else {
        switch (page()) {
        case Page::root: words = text(root_rows.at(row)); break;
        case Page::sound: return draw_sound_row(row);
        case Page::keys: return draw_key_row(row);
        case Page::joystick: return draw_joystick_row(row);
        case Page::controls:
            words = text(row == 0 ? label::keyboard : label::joystick);
            top += row * 10;
            break;
        case Page::graphics: {
            const auto index = row - graphics_options.size();
            const bool on = context_.setup.*graphics_switches.at(index);
            words = text(label::switches + 2 * int(index) + on);
            break;
        }
        case Page::choices: words = text(option_->choices[row].label); break;
        }
    }
    draw_selectable(row, centered(words), top, words);
}

void SetupPage::draw_selectable(int row, int left, int top, const std::string& text) const
{
    draw_text(context_.frame.view(), small_font_, left, top, text);
    if (row == this->row()) highlight(context_.frame, left, top);
}

// The label of an option ends with a gap for its value, as in "language: --------".
std::string SetupPage::option_text(const Option& option) const
{
    const std::string& label = text(option.label);
    const auto colon = label.find(':');
    const int selected = option.selected(context_.setup);
    return std::format("{} {}", colon == std::string::npos ? "" : label.substr(0, colon + 1),
                       selected < int(option.choices.size()) ? text(option.choices[selected].label) : "?");
}

void SetupPage::draw_sound_row(int row) const
{
    static constexpr std::array<std::array<const char*, 4>, 2> names{
        {{"sfx", "sfx vol", "music", "music vol"}, {"effets", "vol effets", "musique", "vol musique"}}};
    static constexpr std::array tops{60, 72, 94, 106};
    constexpr int name_left = 72, value_left = 168;
    const Channel channel = row < music_row ? Channel::effects : Channel::music;
    const bool on = is_on(context_.setup, channel);
    Frame& frame = context_.frame;
    const int top = tops.at(row);
    draw_text(frame.view(), small_font_, name_left, top, names[french()].at(row));
    if (row == effects_row || row == music_row) {
        draw_text(frame.view(), small_font_, value_left, top, on_or_off(on));
    } else {
        draw_bars(frame, value_left, top, on ? bars(context_.setup, channel) : 0);
        if (!on)
            std::ranges::replace_if(frame.pixels().subspan(top * screen_width, font_size * screen_width),
                                    [](std::uint8_t color) { return color > outline; }, dim);
    }
    if (row == this->row()) highlight(frame, name_left, top);
}

void SetupPage::draw_key_row(int row) const
{
    static constexpr std::array names{label::accelerate, label::brake, label::left, label::right, label::jump, label::weapon};
    const int top = 70 + row * 10;
    const std::uint8_t code = context_.setup.bindings.at(row);
    const bool asks = binding_ && row == this->row() && context_.ticks / 10 % 2;
    draw_text(context_.frame.view(), small_font_, 64, top, text(names.at(row)));
    draw_selectable(row, 176, top, asks || code >= labels_.keys.size() ? "?" : labels_.keys[code]);
}

void SetupPage::draw_joystick_row(int row) const
{
    static constexpr std::array<int, SETUP_PAD_COUNT> names{label::accelerate, label::brake, label::jump, label::weapon};
    const int top = 48 + row * 14;
    std::string name, value;
    if (is_rumble(row)) {
        name = french() ? "vibration:" : "rumble:";
        value = on_or_off(!context_.setup.rumble_disabled);
    } else {
        const wrf_key button = context_.setup.pad_buttons().at(row);
        name = text(names.at(row));
        value = binding_ && row == this->row() ? "?" : button == SETUP_PAD_UNBOUND ? "-" : setup_pad_label(button);
    }
    draw_text(context_.frame.view(), small_font_, 80, top, name);
    draw_selectable(row, 208, top, value);
}

void SetupPage::draw_joystick_help() const
{
    const auto screen = context_.frame.view();
    draw_centered(screen, small_font_, 122,
                  binding_   ? "a  b  x  y  lb  rb  lt  rt"
                  : french() ? "fixes: d-pad l-stick start back"
                             : "fixed: d-pad l-stick start back");
    draw_centered(screen, small_font_, 188,
                  binding_ ? (french() ? "pressez un bouton  start/back: annuler" : "press a button  start/back: cancel")
                           : (french() ? "a/ret: changer  start/back: annuler" : "a/ret: change  start/back: cancel"));
}

const char* SetupPage::on_or_off(bool on) const
{
    return on ? (french() ? "oui" : "on") : (french() ? "non" : "off");
}

}  // namespace wrf::front
