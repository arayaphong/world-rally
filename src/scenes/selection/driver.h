#pragma once
#include "context.h"
#include <array>

namespace wrf::selection {

// The eight drivers in a circle that turns.
class Carousel {
public:
    explicit Carousel(Context& context);
    // The driver whose number times 45 is the angle below zero stands in front.
    void draw(Context& context, int angle) const;

private:
    Image background_;
    std::array<Image, WRF_RACER_COUNT> drivers_;
};

// SELECT DRIVER.
class DriverPage {
public:
    DriverPage(Context& context, const wrf_state_v2& state);
    wrf_result_v2 update(wrf_state_v2& state);

private:
    wrf_result_v2 press(wrf_key key, wrf_state_v2& state);
    void turn();
    void draw();

    Context& context_;
    Carousel carousel_;
    Strip large_font_;
    int driver_, angle_, target_angle_;
};

// ENTER YOUR NAME, for a player without one.
class NamePage {
public:
    NamePage(Context& context, const wrf_state_v2& state);
    wrf_result_v2 update(wrf_state_v2& state);

private:
    wrf_result_v2 press(wrf_key key, wrf_state_v2& state);
    void draw();

    Context& context_;
    Carousel carousel_;
    Strip small_font_, large_font_;
    int angle_;
    Name name_{'a', '-', '-'};
    std::size_t slot_ = 0, letter_ = 0; // the character to choose, and its place in the alphabet
};

}  // namespace wrf::selection
