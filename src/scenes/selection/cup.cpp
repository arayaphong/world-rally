#include "cup.h"
#include "course_catalog.h"
#include "scene_ids.h"
#include "scene_module.h"
#include "trace.h"
#include <algorithm>
#include <cstdlib>
#include <format>
#include <string>
#include <string_view>

namespace wrf::selection {
namespace {
struct FlagSite {
    int x, y, label_dx, label_dy;
};

// INTRO2 object 1 tables at 0x2cebd, 0x2d074 and 0x2d0f4.
constexpr FlagSite sites[cup_count][stages_per_cup] = {
    {{129, 65, 36, 26}, {99, 131, -4, 34}, {136, 74, 16, 30}, {74, 78, -12, 34}},
    {{247, 83, -12, 34}, {45, 83, -4, 34}, {129, 65, -16, 34}, {2, 102, 0, 34}},
    {{45, 83, -4, 34}, {239, 85, 0, 34}, {2, 102, 0, 34}, {145, 80, 16, 26}},
    {{136, 74, -12, 34}, {239, 85, 12, 34}, {74, 78, -32, 34}, {200, 86, -32, 34}},
};

constexpr std::uint8_t marker_color = 48; // no picture of this page uses it

// The palette of the map has greys for the stages that cannot be played yet.
std::array<std::uint8_t, 256> find_greys(const Palette& palette)
{
    const auto light = [](Color c) { return c.r * 30 + c.g * 59 + c.b * 11; };
    std::array<std::uint8_t, 256> greys{};
    for (int color = 1; color < 256; ++color) {
        int nearest = 25600;
        for (int grey = 1; grey < 256; ++grey) {
            const auto [r, g, b] = palette[grey];
            const auto [low, high] = std::minmax({r, g, b});
            const int distance = std::abs(light(palette[grey]) - light(palette[color]) / 2);
            if (high - low < 28 && distance < nearest) {
                nearest = distance;
                greys[color] = std::uint8_t(grey);
            }
        }
    }
    return greys;
}
}  // namespace

CupPage::CupPage(Context& context, const wrf_state_v2& state)
    : context_(context), map_(load_picture(context.host, "MAP")), background_(load_picture(context.host, "CUPBCK")),
      small_font_(load_small_font(context.host)), large_font_(load_large_font(context.host))
{
    for (int i = 0; i < 4; ++i) {
        cups_[i] = load_picture(context.host, std::format("CUP{}", i + 1));
        flags_[i] = {load_picture(context.host, std::format("FLAG{}A", i + 1)), load_picture(context.host, std::format("FLAG{}B", i + 1))};
    }
    context.palette = menu_palette(map_);
    greys_ = find_greys(context.palette);
    context.palette[marker_color] = {40, 235, 255};
    // What was chosen before going back from the driver, or the stage to repeat after a race.
    if (state.course >= WRF_COURSE_SCOTLAND && state.course <= WRF_COURSE_COUNT) {
        const int chosen = int(state.course) - WRF_COURSE_SCOTLAND;
        cup_ = chosen / stages_per_cup;
        stage_ = chosen % stages_per_cup;
    }
    context.play_track(12);
    context.play(Sound::cups);
    draw();
}

wrf_result_v2 CupPage::update(wrf_state_v2& state)
{
    while (const auto key = context_.next_press())
        if (const auto result = press(*key, state); result.action != WRF_CONTINUE) return result;
    ++context_.ticks;
    draw();
    return stay();
}

wrf_result_v2 CupPage::press(wrf_key key, wrf_state_v2& state)
{
    if (key == WRF_KEY_ESCAPE) {
        state.fade_in_menu = 1;
        return go_to(WRF_SCENE_START);
    }
    if (spell(key)) return stay();
    switch (key) {
    case WRF_KEY_UP:
    case WRF_KEY_DOWN:
        stage_ = (stage_ + (key == WRF_KEY_DOWN ? 1 : stages_per_cup - 1)) % stages_per_cup;
        context_.play(Sound::move);
        break;
    case WRF_KEY_LEFT:
    case WRF_KEY_RIGHT:
        cup_ = (cup_ + (key == WRF_KEY_RIGHT ? 1 : cup_count - 1)) % cup_count;
        stage_ = 0;
        context_.play(Sound::move);
        break;
    case WRF_KEY_ENTER:
    case WRF_KEY_SPACE: {
        const int course = cup_ * stages_per_cup + stage_;
        if (!can_play(stage_)) {
            trace("cup_locked course={}", course + 1);
            context_.play(Sound::knock);
            break;
        }
        state.course = std::uint32_t(WRF_COURSE_SCOTLAND + course);
        state.lap_limit = course_info[course].lap_limit;
        state.grid_ready = 0;
        state.race_result = {};
        context_.play(Sound::accept);
        return go_to(WRF_SCENE_DRIVER);
    }
    default: break;
    }
    return stay();
}

bool CupPage::spell(wrf_key key)
{
    static constexpr std::array<wrf_key, 9> word{WRF_KEY_R, WRF_KEY_F, WRF_KEY_T, WRF_KEY_O, WRF_KEY_S,
                                                 WRF_KEY_C, WRF_KEY_A, WRF_KEY_N, WRF_KEY_A};
    if (key != word[spelled_]) {
        spelled_ = key == word[0] ? 1 : 0;
        return spelled_ > 0;
    }
    if (++spelled_ == word.size()) {
        spelled_ = 0;
        pro_cheat_ = true;
        trace("cup_pro_cheat=1");
        context_.play(Sound::accept);
    }
    return true;
}

bool CupPage::can_play(int stage) const
{
    const Profile& profile = context_.profile;
    return (profile.cup_open(cup_) || (cup_ == cup_count - 1 && pro_cheat_)) && profile.earlier_stages_passed(cup_, stage);
}

void CupPage::draw()
{
    const auto screen = context_.frame.view();
    context_.draw_background(background_);
    wrf::draw(screen, map_.view(), 0, 0);
    wrf::draw(screen, cups_[cup_].view(), 222, 1);
    draw_marker();
    for (int stage = 0; stage < stages_per_cup; ++stage) draw_stage(stage);
    draw_text(screen, large_font_, 40, 14, "select cup");
    if (pro_cheat_) draw_centered(screen, small_font_, 146, "pro cup enabled");
    const int course = cup_ * stages_per_cup + stage_;
    std::string label;
    if (!can_play(0)) label = std::format("win {} cup to unlock", cup_names[cup_ - 1]);
    else if (!can_play(stage_)) label = std::format("finish {} to unlock", course_info[course - 1].caption);
    else if (context_.profile.cup_won(cup_)) label = "winner";
    draw_centered(screen, small_font_, 176, label);
    draw_centered(screen, small_font_, 188, std::format("stage {}  up/down", course_info[course].caption));
    context_.show();
}

// A ring around the red dot of the map where the flag of the chosen stage stands.
void CupPage::draw_marker()
{
    static constexpr std::array<std::string_view, 9> shape{
        "....#######....", "..##ooooooo##..", ".#ooo#####ooo#.", "#oo##.....##oo#", "#oo#.......#oo#",
        "#oo##.....##oo#", ".#ooo#####ooo#.", "..##ooooooo##..", "....#######....",
    };
    const FlagSite& site = sites[cup_][stage_];
    for (int row = 0; row < 9; ++row)
        for (int column = 0; column < 15; ++column)
            if (const char c = shape[row][column]; c != '.')
                context_.frame[site.y + 26 + row, site.x + 1 + column] = c == 'o' ? marker_color : 151;
}

// A flag with its label, in grey if the stage is locked.
void CupPage::draw_stage(int stage)
{
    const FlagSite& site = sites[cup_][stage];
    const PixelView flag = flags_[stage][context_.ticks / 8 % 2].view();
    const std::string_view label = course_info[cup_ * stages_per_cup + stage].label;
    const int x = site.x + site.label_dx, y = site.y + site.label_dy;
    const auto draw_on = [&](Frame& frame) {
        wrf::draw(frame.view(), flag, site.x, site.y);
        draw_text(frame.view(), small_font_, x, y, label);
    };
    if (can_play(stage)) {
        draw_on(context_.frame);
        // Two labels of the last cup have another label beside them.
        const bool below = cup_ == 3 && stage >= 2;
        draw_stars(context_.frame, below ? x : x + int(label.size()) * 8 + 1, below ? y + 9 : y, context_.profile.stars[cup_][stage]);
        return;
    }
    Frame locked;
    draw_on(locked);
    std::ranges::transform(locked.pixels(), context_.frame.pixels(), context_.frame.pixels().begin(),
                           [this](std::uint8_t color, std::uint8_t behind) { return color ? greys_[color] : behind; });
}

}  // namespace wrf::selection
