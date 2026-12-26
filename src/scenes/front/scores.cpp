#include "scores.h"
#include "course_catalog.h"
#include "trace.h"
#include <algorithm>
#include <array>
#include <format>
#include <string_view>

namespace wrf::front {
namespace {
constexpr int cup_count = 4, courses_per_cup = WRF_COURSE_COUNT / cup_count;
constexpr int table_height = cup_count * screen_height;
constexpr int symbol_size = 16, flag_width = 384, flag_height = 64;
constexpr unsigned track = 16;
constexpr int cup_ticks = 700, fade_ticks = 16;

// Places in symbols_ after the faces of the eight drivers.
constexpr int cup_left = 8, cup_right = 9;

// How far the flag moves, by the place along one period. HISCORE object 1 +0x45d8c.
constexpr std::array<std::uint8_t, 630> wave{
    0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2,
    3, 3, 3, 3, 4, 4, 4, 5, 5, 5, 6, 6, 6, 7, 7, 7, 8, 8,
    9, 9, 10, 10, 11, 11, 12, 12, 13, 13, 14, 14, 15, 15, 16, 17, 17, 18,
    18, 19, 20, 20, 21, 22, 23, 23, 24, 25, 25, 26, 27, 28, 28, 29, 30, 31,
    32, 33, 33, 34, 35, 36, 37, 38, 39, 39, 40, 41, 42, 43, 44, 45, 46, 47,
    48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 66,
    67, 68, 69, 70, 71, 72, 73, 74, 76, 77, 78, 79, 80, 81, 82, 84, 85, 86,
    87, 88, 90, 91, 92, 93, 94, 96, 97, 98, 99, 100, 102, 103, 104, 105, 106, 108,
    109, 110, 111, 113, 114, 115, 116, 118, 119, 120, 121, 123, 124, 125, 126, 127, 129, 130,
    131, 132, 134, 135, 136, 137, 139, 140, 141, 142, 144, 145, 146, 147, 148, 150, 151, 152,
    153, 154, 156, 157, 158, 159, 160, 162, 163, 164, 165, 166, 168, 169, 170, 171, 172, 173,
    174, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 187, 188, 189, 190, 191, 192, 193,
    194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 208, 209, 210,
    211, 212, 213, 214, 215, 216, 216, 217, 218, 219, 220, 220, 221, 222, 223, 223, 224, 225,
    226, 226, 227, 228, 228, 229, 230, 230, 231, 232, 232, 233, 234, 234, 235, 235, 236, 236,
    237, 237, 238, 238, 239, 239, 240, 240, 241, 241, 242, 242, 242, 243, 243, 243, 244, 244,
    244, 245, 245, 245, 246, 246, 246, 246, 247, 247, 247, 247, 247, 248, 248, 248, 248, 248,
    248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248,
    248, 248, 248, 247, 247, 247, 247, 247, 246, 246, 246, 246, 245, 245, 245, 245, 244, 244,
    244, 243, 243, 242, 242, 242, 241, 241, 240, 240, 239, 239, 239, 238, 238, 237, 237, 236,
    235, 235, 234, 234, 233, 233, 232, 231, 231, 230, 229, 229, 228, 227, 227, 226, 225, 224,
    224, 223, 222, 221, 221, 220, 219, 218, 217, 217, 216, 215, 214, 213, 212, 211, 211, 210,
    209, 208, 207, 206, 205, 204, 203, 202, 201, 200, 199, 198, 197, 196, 195, 194, 193, 192,
    191, 190, 189, 188, 187, 186, 185, 184, 183, 181, 180, 179, 178, 177, 176, 175, 174, 172,
    171, 170, 169, 168, 167, 166, 164, 163, 162, 161, 160, 158, 157, 156, 155, 154, 152, 151,
    150, 149, 148, 146, 145, 144, 143, 141, 140, 139, 138, 137, 135, 134, 133, 132, 130, 129,
    128, 127, 125, 124, 123, 122, 120, 119, 118, 117, 116, 114, 113, 112, 111, 109, 108, 107,
    106, 104, 103, 102, 101, 100, 98, 97, 96, 95, 94, 92, 91, 90, 89, 88, 86, 85,
    84, 83, 82, 81, 79, 78, 77, 76, 75, 74, 73, 71, 70, 69, 68, 67, 66, 65,
    64, 63, 62, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46,
    45, 44, 43, 42, 42, 41, 40, 39, 38, 37, 36, 35, 34, 34, 33, 32, 31, 30,
    30, 29, 28, 27, 26, 26, 25, 24, 23, 23, 22, 21, 21, 20, 19, 19, 18, 17,
    17, 16, 16, 15, 14, 14, 13, 13, 12, 12, 11, 11, 10, 10, 9, 9, 8, 8,
    8, 7, 7, 6, 6, 6, 5, 5, 5, 4, 4, 4, 3, 3, 3, 3, 2, 2,
    2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1,
};
constexpr int period = int(wave.size());

// Two waves together, from 0 to 62 pixels.
int displacement(int a, int b) { return (wave[a % period] + wave[b % period]) >> 3; }
}  // namespace

ScoresPage::ScoresPage(Context& context)
    : context_(context), small_font_(load_small_font(context.host)), large_font_(load_large_font(context.host)),
      flag_(load_image(context.host, "assets/HISCORE/FLG_TILE.png", 128, flag_height)),
      table_{screen_width, table_height, {}, std::vector<std::uint8_t>(std::size_t{screen_width} * table_height)},
      waving_{flag_width, flag_height, {}, std::vector<std::uint8_t>(std::size_t{flag_width} * flag_height)}, wait_(cup_ticks)
{
    constexpr int symbol_count = 14;
    Image symbols = load_image(context.host, "assets/HISCORE/PORT16.png", symbol_size, symbol_size * symbol_count);
    context.palette = symbols.palette;
    symbols_ = {symbol_size, symbol_size, symbol_count, std::move(symbols.pixels)};
    const HighScores scores = HighScores::load(context.host);
    if (scores.origin == HighScores::Origin::defaults) scores.save(context.host);
    for (int cup = 0; cup < cup_count; ++cup) draw_cup(cup, scores);
    music_ = context.start_music(track);
}

void ScoresPage::draw_cup(int cup, const HighScores& scores)
{
    struct Symbol { int left, index; };
    static constexpr std::array<Symbol, 6> symbols{{{8, cup_left}, {28, 10}, {44, 11}, {296, cup_right}, {260, 12}, {276, 13}}};
    static constexpr std::array<const char*, cup_count> titles{"rookie", "amateur", "pro am", "pro"};
    const auto table = table_.view();
    const int top = cup * screen_height;
    draw_centered(table, large_font_, top + 4, titles[cup]);
    for (const auto [left, index] : symbols) draw(table, symbols_[index], left, top + 4);
    for (int i = 0; i < courses_per_cup; ++i) {
        const int course = cup * courses_per_cup + i;
        draw_course(8 + i % 2 * 160, top + 28 + i / 2 * 88, course_info[course].label, scores.courses[course]);
    }
}

void ScoresPage::draw_course(int left, int top, const char* name, const CourseScores& scores)
{
    draw_text(table_.view(), small_font_, left + 30, top, name);
    for (int place = 0; place < 3; ++place) draw_score(left, top + 16 + place * 16, place, scores.fastest[place]);
    draw_score(left, top + 16 + 3 * 16 + 4, 3, scores.best_lap);
}

void ScoresPage::draw_score(int left, int top, int place, const Score& score)
{
    const auto table = table_.view();
    const std::string_view name(score.name.data(), score.name.size()); // a damaged file can end it early
    draw_text(table, small_font_, left, top, name.substr(0, name.find('\0')));
    draw_text(table, small_font_, left + 56, top, race_time(score.ticks, '[', ']'));
    draw(table, symbols_[score.driver], left + 32, top - 5);
    draw(table, symbols_[place == 3 ? cup_right : cup_left], left + 124, top - 5);
    // Each place has its own color of the text.
    for (int y = top; y < top + 8; ++y)
        for (int x = left; x < left + 128; ++x)
            if (auto& color = table[y, x]; color == 0xfb || color == 0xf5) color = std::uint8_t(0xf0 + place);
}

void ScoresPage::draw_flag()
{
    const int tick = context_.ticks;
    const int along = period - tick % period, back = tick * 3 % period;
    const auto flag = flag_.view();
    const auto waving = waving_.view();
    for (int x = 0; x < flag_width; ++x) {
        const int shift = displacement(along + x, back + x);
        int y = 0;
        for (const auto color : row_of(flag, x % flag_height, shift, flag_height)) waving[y++, x] = color;
    }
}

wrf_result_v2 ScoresPage::update(Key key, wrf_state_v2& state)
{
    const int tick = context_.ticks;
    draw_flag();
    const int forth = tick * 2 % period, against = period - tick * 3 % period;
    const PixelView table = std::as_const(table_).view(), waving = std::as_const(waving_).view();
    for (int y = 0; y < screen_height; ++y) {
        const int shift = displacement(forth + y, against + y * 3);
        std::ranges::transform(row_of(table, top_ + y, 0, screen_width), row_of(waving, y % flag_height, shift, screen_width),
                               &context_.frame[y, 0], [](std::uint8_t text, std::uint8_t back) { return text ? text : back; });
    }

    int darker = std::max(0, black - 4 * tick);
    bool done = false;
    if (key == WRF_KEY_ESCAPE && !end_) end_ = tick;
    if (!end_) {
        scroll(key);
    } else {
        const int age = tick - *end_;
        darker = std::min(black, age * 4);
        if (age >= fade_ticks) {
            const int volume = std::max(0, int(context_.setup.music_level()) - (age - fade_ticks) * 3);
            context_.host.play_track(track, unsigned(volume));
            done = volume == 0;
        }
    }
    const auto result = done ? go_to_start(state) : stay();
    context_.show(darker);
    if (tick == fade_ticks) trace("native_scores_table=1");
    return result;
}

// The table stops at each cup until a key or the time moves it on.
void ScoresPage::scroll(Key key)
{
    if (top_ % screen_height == 0 && !key && --wait_ > 0) return;
    wait_ = cup_ticks;
    if (top_ < table_height - screen_height) top_ += 4;
    else end_ = context_.ticks;
}

}  // namespace wrf::front
