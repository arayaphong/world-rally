#pragma once
#include "context.h"
#include <array>
#include <cstddef>
#include <cstdint>

namespace wrf::selection {

// SELECT CUP: a map with the four stages of a cup.
class CupPage {
public:
    CupPage(Context& context, const wrf_state_v2& state);
    wrf_result_v2 update(wrf_state_v2& state);

private:
    wrf_result_v2 press(wrf_key key, wrf_state_v2& state);
    // Returns whether the key belongs to the secret word, which opens the last cup.
    bool spell(wrf_key key);
    bool can_play(int stage) const;
    void draw();
    void draw_marker();
    void draw_stage(int stage);

    Context& context_;
    Image map_, background_;
    Strip small_font_, large_font_;
    std::array<Image, cup_count> cups_;
    std::array<std::array<Image, 2>, stages_per_cup> flags_;
    std::array<std::uint8_t, 256> greys_{}; // what stands for each color on a locked stage
    int cup_ = 0, stage_ = 0;
    std::size_t spelled_ = 0; // letters of the secret word
    bool pro_cheat_ = false;
};

}  // namespace wrf::selection
