#pragma once
#include "context.h"
#include <array>

namespace wrf::front {

// BIGI: the cartoon before the menu. Any key ends it.
class IntroPage {
public:
    explicit IntroPage(Context& context);
    wrf_result_v2 update(Key key, wrf_state_v2& state);

private:
    // Each draws one part. The first two return how much darker the screen is.
    int draw_opening(int tick);
    int draw_walk(int age);
    void draw_zoom(int age);
    void draw_pair(int age);
    void draw_smile(int age);
    void draw_title(int age);
    void draw_scrolling_road();

    Context& context_;
    std::array<Image, 7> walk_;
    Image left_driver_, right_driver_;
    std::array<Image, 2> smiles_;
    std::array<Image, 2> clouds_;
    Image opening_, road_, zoomed_driver_, title_, title_background_;
    Frame last_pair_;
    // Places on the screen in 1/65536 pixel.
    int scroll_, walk_x_, left_x_, right_x_, smile_x_, smile_y_;
    Music music_;
};

}  // namespace wrf::front
