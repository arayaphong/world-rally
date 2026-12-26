#include "start.h"
#include "course_catalog.h"
#include "trace.h"
#include <algorithm>
#include <array>
#include <string_view>

namespace wrf::front {
namespace {
struct Row { const char* label; int x, y; std::uint32_t scene; };
constexpr std::array<Row, 4> rows{{{"start", 140, 120, WRF_SCENE_CUP},
                                   {"setup", 140, 130, WRF_SCENE_SETUP},
                                   {"high scores", 116, 140, WRF_SCENE_HISCORE},
                                   {"quit", 144, 160, 0}}};
constexpr int row_count = int(rows.size()), quit_row = row_count - 1;
constexpr int max_idle_ticks = 700;

// ROLLING drives this course by itself.
void prepare_demonstration(wrf_state_v2& state)
{
    static constexpr std::array courses{WRF_COURSE_FRANCE, WRF_COURSE_NEW_YORK, WRF_COURSE_HAWAII};
    const std::uint32_t course = courses[state.rolling_index % courses.size()];
    state.rolling_index = std::uint8_t((state.rolling_index + 1) % courses.size());
    state.course = course;
    state.lap_limit = course_info[course - 1].lap_limit;
    std::ranges::copy(std::string_view("wrf"), state.driver_name);
    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) state.grid[i] = {i, i == WRF_RACER_COUNT - 1, 0};
    state.grid_ready = 1;
}

wrf_result_v2 demonstrate(wrf_state_v2& state)
{
    static constexpr std::array<std::uint32_t, 3> scenes{WRF_SCENE_ROLLING, WRF_SCENE_HISCORE, WRF_SCENE_BIGI};
    const std::uint32_t scene = scenes[state.attract_index % scenes.size()];
    state.attract_index = std::uint8_t((state.attract_index + 1) % scenes.size());
    if (scene == WRF_SCENE_ROLLING) prepare_demonstration(state);
    trace("native_start_attract next_scene={} attract_index={} rolling_course={}", scene, state.attract_index,
          scene == WRF_SCENE_ROLLING ? state.course : 0);
    return go_to(scene);
}
}  // namespace

StartPage::StartPage(Context& context, wrf_state_v2& state) : context_(context), fades_in_(state.fade_in_menu)
{
    state.fade_in_menu = 0;
    context.host.play_track(0, 0);
    font_ = load_small_font(context.host);
    background_ = load_image(context.host, "assets/START/BG_LOGO.png", screen_width, screen_height);
}

wrf_result_v2 StartPage::update(Key key, wrf_state_v2& state)
{
    const int tick = context_.ticks;
    if (!end_ && key) press(*key);
    if (!end_ && ++idle_ticks_ >= max_idle_ticks) {
        demonstrates_ = true;
        end_ = tick;
    }
    draw();
    // The sound of the last key can be heard before the picture disappears.
    const int fade_out = end_ ? (tick - *end_ - 10) * 4 : -1;
    const int darker = fade_out >= 0 ? fade_out : fades_in_ ? std::max(0, black - tick * 4) : 0;
    const auto result = fade_out >= black ? leave(state) : stay();
    context_.show(darker);
    if (!darker && row_ != traced_row_) {
        trace("native_start_selection={}", row_);
        traced_row_ = row_;
    }
    return result;
}

void StartPage::press(wrf_key key)
{
    if (key == WRF_KEY_UP || key == WRF_KEY_DOWN) {
        row_ = (row_ + (key == WRF_KEY_UP ? row_count - 1 : 1)) % row_count;
        idle_ticks_ = 0;
        context_.play(Sound::move);
    } else if (key == WRF_KEY_ESCAPE) {
        row_ = quit_row;
        end_ = context_.ticks;
    } else if (is_confirm(key)) {
        context_.play(Sound::accept);
        end_ = context_.ticks;
    }
}

void StartPage::draw()
{
    Frame& frame = context_.frame;
    std::ranges::copy(background_.pixels, frame.pixels().begin());
    context_.palette = background_.palette;
    for (int i = 0; i < row_count; ++i) {
        const Row& row = rows[i];
        draw_text(frame.view(), font_, row.x, row.y, row.label);
        if (i == row_) std::ranges::replace(frame.pixels().subspan(row.y * screen_width + row.x, 8 * screen_width), 0xfb, 0xeb);
    }
    draw_text(frame.view(), font_, 48, 190, "(c) team17 software ltd 1996");
}

wrf_result_v2 StartPage::leave(wrf_state_v2& state) const
{
    if (demonstrates_) return demonstrate(state);
    if (row_ == quit_row) return quit_game();
    // SELECT CUP and the driver page keep these only when the player comes back to them.
    state.course = 0;
    std::ranges::fill(state.grid, wrf_grid_entry_v2{});
    return go_to(rows[row_].scene);
}

}  // namespace wrf::front
