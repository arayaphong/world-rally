#pragma once
#include "context.h"
#include <array>
#include <cstdint>

namespace wrf::selection {

// The car bounces across a picture of the course before the race.
class PreracePage {
public:
    PreracePage(Context& context, const wrf_state_v2& state);
    wrf_result_v2 update(wrf_state_v2& state);

private:
    void bounce();
    void draw();

    Context& context_;
    int course_;
    Image background_;
    Strip large_font_;
    std::array<Image, 3> cars_; // on its way down, level and on its way up
    std::array<Image, 4> smoke_;
    int car_x_ = -100, car_y_ = 100;
    std::int32_t bounce_peak_ = 0x90000, bounce_position_ = -0x90000; // the height is the square
    int dust_x_ = 0, dust_tick_ = 16; // 16 means no dust
    int caption_x_ = screen_width;
    bool final_frame_reported_ = false;
};

}  // namespace wrf::selection
