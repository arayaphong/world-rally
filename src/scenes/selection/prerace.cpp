#include "prerace.h"
#include "course_catalog.h"
#include "scene_ids.h"
#include "scene_module.h"
#include "trace.h"
#include <algorithm>
#include <stdexcept>

namespace wrf::selection {
namespace {
int height(std::int32_t position) { return int(std::int64_t{position} * position >> 32); }

int course_index(const wrf_state_v2& state)
{
    if (state.course < WRF_COURSE_SCOTLAND || state.course > WRF_COURSE_COUNT || !state.grid_ready)
        throw std::invalid_argument("there is no race to prepare");
    return int(state.course) - WRF_COURSE_SCOTLAND;
}
}  // namespace

PreracePage::PreracePage(Context& context, const wrf_state_v2& state)
    : context_(context), course_(course_index(state)),
      background_(load_image(context.host, picture_path(course_info[course_].bg), screen_width, screen_height)),
      large_font_(load_large_font(context.host)),
      cars_{load_picture(context.host, "INTCAR"), load_picture(context.host, "INTCAR2"), load_picture(context.host, "INTCAR3")},
      smoke_{load_picture(context.host, "INTSMK"), load_picture(context.host, "INTSMK2"), load_picture(context.host, "INTSMK3"),
             load_picture(context.host, "INTSMK4")}
{
    Palette colors = cars_[0].palette;
    std::copy_n(background_.palette.begin() + 192, 32, colors.begin() + 192);
    context.palette = vga_palette(colors);
    context.play_track(15);
    draw();
}

wrf_result_v2 PreracePage::update(wrf_state_v2&)
{
    while (context_.next_press()) {} // no key does anything here
    car_x_ += std::min((500 - car_x_) / 48, 4);
    if (car_x_ >= 400) return go_to(WRF_SCENE_ROAD);
    bounce();
    caption_x_ = caption_x_ > 12 ? caption_x_ - 4 : 8;
    draw();
    return stay();
}

void PreracePage::bounce()
{
    bounce_position_ += 0x88b8;
    if (dust_tick_ < 16) ++dust_tick_;
    if (bounce_position_ >= bounce_peak_) {
        bounce_peak_ -= bounce_peak_ / 8;
        bounce_position_ = -bounce_peak_;
        dust_x_ = car_x_ + 10;
        dust_tick_ = 0;
        if (bounce_peak_ >= 0x50000) context_.play(Sound::knock);
    }
    car_y_ = 160 - height(bounce_peak_) + height(bounce_position_);
}

void PreracePage::draw()
{
    const auto screen = context_.frame.view();
    std::ranges::copy(background_.pixels, context_.frame.pixels().begin());
    draw_text(screen, large_font_, caption_x_, 40, course_info[course_].caption);
    const int car = bounce_position_ < 0 ? (-bounce_position_ >= bounce_peak_ / 5 ? 0 : 1)
                                         : (bounce_position_ >= bounce_peak_ / 6 ? 2 : 1);
    const int car_left = car_x_ - 45, dust_left = dust_x_ - 10;
    wrf::draw(screen, cars_[car].view(), car_left, car_y_ - 35);
    if (dust_tick_ < 16) wrf::draw(screen, smoke_[dust_tick_ / 4].view(), dust_left, 150);
    context_.show();
    if (!final_frame_reported_ && car_left >= screen_width && (dust_tick_ >= 16 || dust_left >= screen_width)) {
        trace("native_prerace_final=1");
        final_frame_reported_ = true;
    }
}

}  // namespace wrf::selection
