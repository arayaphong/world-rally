#include "credits.h"
#include "trace.h"
#include <algorithm>
#include <array>
#include <string_view>

namespace wrf::front {
namespace {
constexpr int gray_ticks = 33, end_ticks = 700, fade_ticks = 64;

constexpr std::array<std::string_view, 28> lines{
    "congratulations!",
    "you won the pro cup!",
    "",
    "world rally fever",
    "born on the road",
    "",
    "thank you for playing!",
    "",
    "original dos version",
    "(c) 1996 team17 software ltd",
    "",
    "programming",
    "graphics & track design",
    "music & sound effects",
    "car & opponent physics",
    "",
    "drivers",
    "deweydel",
    "koshiro",
    "hamada",
    "ambroise",
    "mathias",
    "chuckie",
    "rosemary",
    "banner",
    "",
    "native os port",
    "see you on the road!",
};
constexpr int line_height = 12, scroll_end = int(lines.size()) * line_height + screen_height;

// Without the last 16 colors, which are those of the text.
Palette grayed(Palette palette)
{
    for (Color& color : std::span(palette).first<240>()) {
        const auto level = std::uint8_t((color.r + color.g + color.b) / 3);
        color = {level, level, level};
    }
    return palette;
}

Palette blend(const Palette& from, const Palette& to, int step, int steps)
{
    const auto mix = [=](int a, int b) { return std::uint8_t((a * (steps - step) + b * step) / steps); };
    Palette mixed;
    std::ranges::transform(from, to, mixed.begin(),
                           [&](Color a, Color b) { return Color{mix(a.r, b.r), mix(a.g, b.g), mix(a.b, b.b)}; });
    return mixed;
}
}  // namespace

CreditsPage::CreditsPage(Context& context)
    : context_(context), small_font_(load_small_font(context.host)), large_font_(load_large_font(context.host)),
      background_(load_image(context.host, "assets/START/BG_LOGO.png", screen_width, screen_height)), gray_(grayed(background_.palette))
{
    trace("credits_enter=1");
    enter(Phase::scroll);
    music_ = context.start_music(16);
}

wrf_result_v2 CreditsPage::update(Key key, wrf_state_v2& state)
{
    advance(key);
    const bool fading = phase_ == Phase::fade_out;
    const bool done = fading && phase_ticks_ >= fade_ticks;
    if (done) trace("credits_exit=1");
    draw();
    const auto result = done ? go_to_start(state) : stay();
    context_.show(fading ? phase_ticks_ * black / fade_ticks : 0);
    return result;
}

void CreditsPage::advance(Key key)
{
    const bool skips = is_confirm(key);
    if (phase_ == Phase::scroll && skips) return enter(Phase::turn_gray);
    ++phase_ticks_;
    switch (phase_) {
    case Phase::scroll:
        if (phase_ticks_ / 4 >= scroll_end) enter(Phase::turn_gray);
        break;
    case Phase::turn_gray:
        if (phase_ticks_ >= gray_ticks) enter(Phase::the_end);
        break;
    case Phase::the_end:
        if (skips || phase_ticks_ >= end_ticks) enter(Phase::fade_out);
        break;
    case Phase::fade_out: break;
    }
}

void CreditsPage::enter(Phase phase)
{
    phase_ = phase;
    phase_ticks_ = 0;
    trace("credits_phase={}", std::to_underlying(phase));
}

void CreditsPage::draw()
{
    const auto screen = context_.frame.view();
    std::ranges::copy(background_.pixels, context_.frame.pixels().begin());
    switch (phase_) {
    case Phase::scroll: {
        context_.palette = background_.palette;
        int y = screen_height - phase_ticks_ / 4;
        for (const auto line : lines) {
            draw_centered(screen, small_font_, y, line);
            y += line_height;
        }
        break;
    }
    case Phase::turn_gray:
        context_.palette = blend(background_.palette, gray_, phase_ticks_, gray_ticks);
        break;
    case Phase::the_end:
    case Phase::fade_out:
        context_.palette = gray_;
        draw_centered(screen, large_font_, 92, "the end");
        break;
    }
}

}  // namespace wrf::front
