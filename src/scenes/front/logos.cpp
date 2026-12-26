#include "logos.h"
#include <algorithm>
#include <stdexcept>

namespace wrf::front {
namespace {
Image load_logo(const Host& host, const char* path)
{
    Image logo = load_image(host, path);
    if (logo.width != screen_width || logo.height > screen_height) throw std::runtime_error(std::string("unexpected size of ") + path);
    return logo;
}

// The brightness in percent of a logo that appears, stays and disappears.
constexpr int appear = 100, stay_until = 170, gone = 270;
int brightness(int age)
{
    return age < appear ? age : age < stay_until ? 100 : std::max(0, gone - age);
}

Palette dimmed(Palette palette, int percent)
{
    for (auto& [r, g, b] : palette)
        for (auto* channel : {&r, &g, &b}) *channel = std::uint8_t(*channel * percent / 100);
    return palette;
}
}  // namespace

LogosPage::LogosPage(Context& context)
    : context_(context),
      logos_{load_logo(context.host, "assets/LOGO/LOGO0.png"), load_logo(context.host, "assets/LOGO/LOGO1.png")} {}

wrf_result_v2 LogosPage::update(Key key, wrf_state_v2&)
{
    const Image& logo = logos_.at(logo_);
    const int age = context_.ticks - start_, top = (screen_height - logo.height) / 2;
    context_.frame.clear(logo.pixels.front());
    std::ranges::copy(logo.pixels, context_.frame.pixels().subspan(std::size_t(top) * screen_width).begin());
    context_.palette = dimmed(logo.palette, brightness(age));
    context_.show();
    if (is_confirm(key) || key == WRF_KEY_ESCAPE || age >= gone) {
        start_ = context_.ticks + 1;
        if (++logo_ == logos_.size()) return go_to(WRF_SCENE_SPLIT);
    }
    return stay();
}

SplitPage::SplitPage(Context& context)
    : context_(context), picture_(load_image(context.host, "assets/LOGO/SPLIT.png", screen_width, screen_height)) {}

wrf_result_v2 SplitPage::update(Key key, wrf_state_v2&)
{
    const int tick = context_.ticks;
    if (!end_ && (tick >= 210 || key)) end_ = tick;
    const int darker = std::max(0, black - tick) + (end_ ? tick - *end_ : 0);
    std::ranges::copy(picture_.pixels, context_.frame.pixels().begin());
    context_.palette = picture_.palette;
    context_.show(darker);
    return end_ && darker >= black ? go_to(WRF_SCENE_BIGI) : stay();
}

}  // namespace wrf::front
