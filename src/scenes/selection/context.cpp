#include "context.h"
#include <utility>

namespace wrf::selection {

Context::Context(const Host& services) : host(services), setup(Setup::load(host))
{
    host.set_effect_volume(setup.effect_level());
    profile = Profile::load(host, setup.cups_won);
}

void Context::play(Sound sound) const
{
    if (setup.effects_enabled()) host.play_effect(std::to_underlying(sound));
}

std::optional<wrf_key> Context::next_press()
{
    while (const auto event = host.poll_key())
        if (event->key < WRF_KEY_COUNT && keys_.press(*event)) return event->key;
    return std::nullopt;
}

void Context::draw_background(const Image& image, bool reverse)
{
    const int x = ticks % image.width, y = ticks / 2 % image.height;
    if (reverse) draw_tiled(frame.view(), image.view(), image.width - x, image.height - y);
    else draw_tiled(frame.view(), image.view(), x, y);
}

std::string picture_path(const std::string& name) { return "assets/GO/" + name + ".png"; }
Image load_picture(const Host& host, const std::string& name) { return load_image(host, picture_path(name)); }

Palette menu_palette(const Image& map)
{
    Palette palette = vga_palette(map.palette);
    palette[251] = {255, 255, 255};
    return palette;
}

void draw_stars(Frame& frame, int left, int top, int count)
{
    static constexpr std::array<std::string_view, 8> shape{
        "...#....", "..#o#...", "###o###.", "#ooooo#.", ".#ooo#..", "#oo+oo#.", "#o###o#.", "##...##."};
    for (; count > 0; --count, left += 8)
        for (int row = 0; row < 8; ++row)
            for (int column = 0; column < 8; ++column)
                if (const char c = shape[row][column]; c != '.') // colors of the MAP palette
                    frame[top + row, left + column] = c == 'o' ? 247 : c == '+' ? 246 : 151;
}

}  // namespace wrf::selection
