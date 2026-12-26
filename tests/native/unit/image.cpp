// The shared drawing code, compared with a simple version that looks at one pixel at a time.
#include "image.h"
#include "make_png.h"
#include "require.h"
#include <algorithm>
#include <functional>
#include <random>
#ifdef _GLIBCXX_ASSERTIONS
#include <cstdio>
#include <sys/wait.h>
#include <unistd.h>
#endif

namespace {
using wrf::Frame, wrf::PixelView;
std::mt19937 random_numbers(1996);
int random_number(int low, int high) { return std::uniform_int_distribution(low, high)(random_numbers); }

Frame noise()
{
    Frame frame;
    for (auto& pixel : frame.pixels()) pixel = std::uint8_t(random_number(1, 255));
    return frame;
}

wrf::Image random_image(int width, int height)
{
    wrf::Image image{width, height, {}, Bytes(std::size_t(width) * height)};
    for (auto& pixel : image.pixels) pixel = std::uint8_t(random_number(0, 1) * random_number(1, 255));
    return image;
}

bool same(const Frame& a, const Frame& b) { return std::ranges::equal(a.pixels(), b.pixels()); }

// Ask for the color at every place of the screen. 0 keeps what is there.
void paint(Frame& frame, const std::function<int(int, int)>& color)
{
    for (int y = 0; y < 200; ++y)
        for (int x = 0; x < 320; ++x)
            if (const int c = color(y, x)) frame[y, x] = std::uint8_t(c);
}

void check_drawing()
{
    for (int i = 0; i < 100; ++i) {
        const auto image = random_image(random_number(1, 400), random_number(1, 250));
        const int left = random_number(-450, 350), top = random_number(-300, 220);
        const int w = random_number(-2, 500), h = random_number(-2, 300);
        const PixelView view = image.view();
        Frame drawn = noise();
        Frame expected = drawn;
        wrf::draw(drawn.view(), view, left, top);
        paint(expected, [&](int y, int x) {
            const bool inside = y >= top && y < top + image.height && x >= left && x < left + image.width;
            return inside ? int(view[y - top, x - left]) : 0;
        });
        require(same(drawn, expected), "draw");

        wrf::draw_scaled(drawn.view(), view, left, top, w, h);
        paint(expected, [&](int y, int x) {
            const bool inside = y >= top && y < top + h && x >= left && x < left + w;
            return inside ? int(view[(y - top) * image.height / h, (x - left) * image.width / w]) : 0;
        });
        require(same(drawn, expected), "draw_scaled");

        const auto color = std::uint8_t(random_number(1, 255));
        wrf::fill(drawn.view(), left, top, w, h, color);
        paint(expected, [&](int y, int x) { return y >= top && y < top + h && x >= left && x < left + w ? color : 0; });
        require(same(drawn, expected), "fill");

        const int from_x = random_number(0, 900), from_y = random_number(0, 900);
        wrf::draw_tiled(drawn.view(), view, from_x, from_y);
        for (int y = 0; y < 200; ++y)
            for (int x = 0; x < 320; ++x)
                expected[y, x] = view[(from_y + y) % image.height, (from_x + x) % image.width];
        require(same(drawn, expected), "draw_tiled");
    }
    Frame frame;
    for (const auto& [x, y] : {std::pair{-1, 0}, {0, -1}}) {
        bool refused = false;
        try { wrf::draw_tiled(frame.view(), random_image(4, 4).view(), x, y); } catch (const std::invalid_argument&) { refused = true; }
        require(refused, "a negative start of a tiled image is refused");
    }
    bool refused = false;
    try { wrf::draw_tiled(frame.view(), wrf::Image{}.view(), 0, 0); } catch (const std::invalid_argument&) { refused = true; }
    require(refused, "an empty tile is refused");
}

// The place of each character in the fonts of the game.
constexpr std::string_view order = "0123456789abcdefghijklmnopqrstuvwxyz .,':!?()-+[]/%"
                                   "\234<>\357`|$;ABCDEFGHIJKLMNOPQRSTUVWXYZ_&@#^{}*=~\1\2\3\4";

void check_text()
{
    for (const auto& [size, count] : {std::pair{8, 99}, {16, 43}}) {
        const wrf::Strip font{size, size, count, random_image(size, size * count).pixels};
        std::string every;
        for (int c = 1; c < 256; ++c) every += char(c);
        for (int i = 0; i < 300; ++i) {
            const auto text = every.substr(std::size_t(random_number(0, 254)), std::size_t(random_number(0, 60)));
            const int x = random_number(-100, 330), y = random_number(-20, 210);
            Frame drawn = noise();
            Frame expected = drawn;
            wrf::draw_text(drawn.view(), font, x, y, text);
            paint(expected, [&](int row, int column) {
                if (column < x || column >= x + size * int(text.size()) || row < y || row >= y + size) return 0;
                const auto glyph = order.find(text[std::size_t((column - x) / size)]);
                return glyph < std::size_t(count) ? int(font[int(glyph)][row - y, (column - x) % size]) : 0;
            });
            require(same(drawn, expected), "draw_text");
        }
        Frame drawn, expected;
        wrf::draw_centered(drawn.view(), font, 20, "abc");
        wrf::draw_text(expected.view(), font, 160 - 3 * size / 2, 20, "abc");
        require(same(drawn, expected), "draw_centered");
    }
}

void check_palette()
{
    wrf::Palette palette;
    for (int i = 0; i < 256; ++i) palette[std::size_t(i)] = {std::uint8_t(i), std::uint8_t(255 - i), std::uint8_t(i * 7)};
    for (int darker = 0; darker < 70; ++darker) {
        const auto shown = wrf::vga_palette(palette, darker);
        for (std::size_t i = 0; i < 256; ++i) {
            const auto expected = [&](unsigned c) {
                unsigned dac = c >> 2;
                dac = dac > unsigned(darker) ? dac - unsigned(darker) : 0;
                return std::uint8_t((dac << 2) | (dac >> 4));
            };
            require(shown[i] == wrf::Color{expected(palette[i].r), expected(palette[i].g), expected(palette[i].b)}, "vga_palette");
        }
    }
}

void check_png()
{
    const auto image = wrf::decode_png(make_png(PNG_COLOR_TYPE_PALETTE, 8, 7, 5));
    require(image && image->width == 7 && image->height == 5, "a PNG decodes");
    require(image->palette[1] == wrf::Color{40, 50, 60}, "its colors");
    require(image->view()[2, 3] == 1 && image->view()[4, 6] == 0, "its pixels by row and column");
    require(!wrf::decode_png({}) && !wrf::decode_png(make_png(PNG_COLOR_TYPE_RGB, 8, 7, 5)), "other files are refused");
}

// AddressSanitizer cannot see a write past the picture that lands in the member after it.
void check_bounds()
{
#ifdef _GLIBCXX_ASSERTIONS
    const auto stops = [](auto action) {
        const pid_t child = fork();
        if (child == 0) {
            std::fclose(stderr);
            action();
            _exit(0);
        }
        int status = 0;
        require(waitpid(child, &status, 0) == child, "the child ends");
        return WIFSIGNALED(status) && WTERMSIG(status) == SIGABRT;
    };
    static Frame frame;
    static const wrf::Strip strip{8, 8, 2, Bytes(128)};
    static volatile int row = 200, column = 320, negative = -1;
    require(!stops([] { frame[row - 1, column - 1] = 1; }), "the last pixel is inside");
    require(stops([] { frame[row, 0] = 1; }), "a row below the picture stops the test");
    require(stops([] { frame[0, column] = 1; }), "a column beside the picture stops the test");
    require(stops([] { frame[negative, 5] = 1; }), "a negative row stops the test");
    require(stops([] { static_cast<void>(strip[row]); }), "a picture outside the strip stops the test");
#endif
}
}  // namespace

int main()
{
    check_drawing();
    check_text();
    check_palette();
    check_png();
    check_bounds();
}
