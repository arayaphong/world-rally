#pragma once
#include "context.h"
#include "setup_labels.h"
#include "setup_options.h"
#include "setup_sound.h"
#include <optional>
#include <string>
#include <utility>
#include <vector>

namespace wrf::front {

// SETUP: the settings, on pages that open from other pages. Only "save" on the first page keeps the changes.
class SetupPage {
public:
    explicit SetupPage(Context& context);
    wrf_result_v2 update(Key key, wrf_state_v2& state);

private:
    enum class Page { root, sound, controls, graphics, keys, joystick, choices };
    // The rows of the sound page.
    static constexpr int effects_row = 0, effect_volume_row = 1, music_row = 2, music_volume_row = 3;
    struct Level {
        Page page;
        int row;
        Setup before; // what "cancel" brings back
    };

    Page page() const { return levels_.back().page; }
    int row() const { return levels_.back().row; }
    int row_count() const;
    // The last two rows of most pages accept and cancel.
    bool is_last_row(int row) const { return page() != Page::choices && row >= row_count() - 2; }
    bool is_rumble(int row) const;
    // The volume that the selected row sets.
    std::optional<Channel> selected_volume() const;
    // The option that a row opens.
    const Option* option_of(int row) const;

    Key translate(Key key) const;
    std::optional<Sound> sound_of(wrf_key key) const;
    // Returns true if the player leaves the settings.
    bool press(wrf_key key);
    bool close(bool accept);
    void bind(wrf_key key);
    void move(int step);
    void change_sound(wrf_key key);
    void choose();
    void open(Page page);
    void open(const Option& option);
    void preview_volume();

    void draw() const;
    void draw_row(int row) const;
    void draw_sound_row(int row) const;
    void draw_key_row(int row) const;
    void draw_joystick_row(int row) const;
    void draw_joystick_help() const;
    void draw_selectable(int row, int left, int top, const std::string& text) const;
    const std::string& text(int label) const { return labels_.texts.at(label); }
    std::string option_text(const Option& option) const;
    const char* on_or_off(bool on) const;
    bool french() const { return context_.setup.language != 0; }

    Context& context_;
    Strip small_font_, large_font_;
    Image tile_;
    SetupLabels labels_;
    std::vector<Level> levels_; // the open pages; the last one is on the screen
    const Option* option_ = nullptr; // of the page with choices
    bool binding_ = false; // the next key or button becomes that of the selected row
    std::optional<std::pair<Channel, int>> preview_; // the volume that the player hears
};

}  // namespace wrf::front
