#include "intro.h"
#include <algorithm>
#include <string>

namespace wrf::front {
namespace {
constexpr int one = 65536; // a pixel

// The tick at which each part starts.
constexpr int walk_start = 531, zoom_start = walk_start + 320, pair_start = zoom_start + 218, smile_start = pair_start + 205,
              title_start = smile_start + 265, end = title_start + 324;

Image load(const Context& context, const std::string& name) { return load_image(context.host, "assets/BIGI/" + name + ".png"); }
Image load(const Context& context, const std::string& name, int width, int height)
{
    return load_image(context.host, "assets/BIGI/" + name + ".png", width, height);
}

// Move part of the way to the goal, and not faster than the limit.
void approach(int& place, int goal, int divisor, int limit)
{
    place += std::clamp((goal - place) / divisor, -limit, limit);
}

// Fill the screen from this place of a larger picture.
void draw_background(Context& context, const Image& image, int x, int y)
{
    draw_tiled(context.frame.view(), image.view(), x, y);
    context.palette = image.palette;
}

// Keep the center of the width in the middle of the screen.
void draw_zoomed(Context& context, const Image& image, int top, int width, int height)
{
    draw_scaled(context.frame.view(), image.view(), screen_width / 2 - width / 2, top, width, height);
}
}  // namespace

IntroPage::IntroPage(Context& context)
    : context_(context),
      walk_{load(context, "ASIZ1"), load(context, "ASIZ2"), load(context, "ASIZ3"), load(context, "ASIZ4"),
            load(context, "ASIZ5"), load(context, "ASIZ6"), load(context, "ASIZ7")},
      left_driver_(load(context, "KOSHF")), right_driver_(load(context, "MATF")),
      smiles_{load(context, "SMILSZ1"), load(context, "SMILSZ2")}, clouds_{load(context, "INTROP1"), load(context, "INTROP2")},
      opening_(load(context, "INTROP3", 320, 460)), road_(load(context, "INTROBCK", 640, 200)),
      zoomed_driver_(load(context, "ASIZ9", 260, 420)), title_(load(context, "TITLE", 300, 112)),
      title_background_(load(context, "BI_BG1", 320, 200)),
      scroll_(80 * one), walk_x_(77 * one), left_x_(-175 * one), right_x_(320 * one), smile_x_(-360 * one), smile_y_(360 * one),
      music_(context.start_music(19)) {}

wrf_result_v2 IntroPage::update(Key key, wrf_state_v2& state)
{
    const int tick = context_.ticks;
    int darker = 0;
    if (tick < walk_start) darker = draw_opening(tick);
    else if (tick < zoom_start) darker = draw_walk(tick - walk_start);
    else if (tick < pair_start) draw_zoom(tick - zoom_start);
    else if (tick < smile_start) draw_pair(tick - pair_start);
    else if (tick < title_start) draw_smile(tick - smile_start);
    else draw_title(tick - title_start);
    const bool done = key || tick >= end;
    if (done) state.fade_in_menu = key.has_value();
    context_.show(darker);
    return done ? go_to(WRF_SCENE_START) : stay();
}

int IntroPage::draw_opening(int tick)
{
    draw_background(context_, opening_, 0, tick * (32768 - 8000) / one);
    draw(context_.frame.view(), clouds_[1].view(), 0, 5 - tick * (32768 - 4000) / one);
    draw(context_.frame.view(), clouds_[0].view(), 0, 10 - tick / 2);
    return tick < black ? black - tick : std::max(0, tick - 468);
}

void IntroPage::draw_scrolling_road()
{
    draw_background(context_, road_, scroll_ / one, 0);
    approach(scroll_, 320 * one, 32, 0x6666);
}

int IntroPage::draw_walk(int age)
{
    static constexpr std::array last_age{274, 284, 293, 301, 308, 314};
    static constexpr std::array<int, 7> origin{83, 80, 66, 49, 79, 74, 83};
    const auto step = std::size_t(std::ranges::upper_bound(last_age, age) - last_age.begin());
    draw_scrolling_road();
    draw(context_.frame.view(), walk_[step].view(), walk_x_ / one - origin[step], 0);
    approach(walk_x_, 177 * one, 64, one / 2);
    for (int color = 0; color < 256; ++color) {
        if (color >= 32 && color < 52) continue; // the colors of the driver
        auto& [r, g, b] = context_.palette[color];
        for (auto* channel : {&r, &g, &b}) *channel = std::uint8_t(std::max(0, *channel - 120));
    }
    return std::max(0, black - age);
}

void IntroPage::draw_zoom(int age)
{
    constexpr int recede = 78;
    const int distance = age < recede ? std::max(64, 96 - 4 * age) : std::min(2048, 64 + 32 * (age - recede));
    const int width = zoomed_driver_.width * 64 / distance, height = zoomed_driver_.height * 64 / distance;
    draw_scrolling_road();
    if (distance < 2048) draw_zoomed(context_, zoomed_driver_, 100 - height / 2 + height / 8, width, height);
}

void IntroPage::draw_pair(int age)
{
    draw_scrolling_road();
    draw(context_.frame.view(), right_driver_.view(), right_x_ / one, 0);
    draw(context_.frame.view(), left_driver_.view(), left_x_ / one, 0);
    approach(left_x_, 138 * one, 8, 10 * one);
    approach(right_x_, 8 * one, 8, 10 * one);
    if (pair_start + age + 1 == smile_start) last_pair_ = context_.frame;
}

void IntroPage::draw_smile(int age)
{
    context_.frame = last_pair_;
    approach(smile_x_, 0, 32, 7 * one);
    approach(smile_y_, -40 * one, 16, 7 * one);
    draw(context_.frame.view(), smiles_[age > 60].view(), smile_x_ >> 16, smile_y_ >> 16);
}

void IntroPage::draw_title(int age)
{
    const int distance = std::min(256, 2 + age);
    const int width = title_.width * 256 / distance, height = title_.height * 256 / distance;
    draw_background(context_, title_background_, 0, 0);
    draw_zoomed(context_, title_, 60 - height / 2, width, height);
}

}  // namespace wrf::front
