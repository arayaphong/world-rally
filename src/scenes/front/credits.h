#pragma once
#include "context.h"

namespace wrf::front {

// CREDITS: the end of the game, after the player won the last cup.
class CreditsPage {
public:
    explicit CreditsPage(Context& context);
    wrf_result_v2 update(Key key, wrf_state_v2& state);

private:
    enum class Phase { scroll, turn_gray, the_end, fade_out };

    void advance(Key key);
    void enter(Phase phase);
    void draw();

    Context& context_;
    Strip small_font_, large_font_;
    Image background_;
    Palette gray_;
    Phase phase_ = Phase::scroll;
    int phase_ticks_ = 0;
    Music music_;
};

}  // namespace wrf::front
