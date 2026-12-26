#pragma once
#include "context.h"
#include <optional>

namespace wrf::front {

// START: the main menu. A player who does nothing sees a demonstration, the high scores or the intro.
class StartPage {
public:
    StartPage(Context& context, wrf_state_v2& state);
    wrf_result_v2 update(Key key, wrf_state_v2& state);

private:
    void press(wrf_key key);
    void draw();
    wrf_result_v2 leave(wrf_state_v2& state) const;

    Context& context_;
    Strip font_;
    Image background_;
    bool fades_in_;
    int row_ = 0, idle_ticks_ = 0;
    int traced_row_ = -1;
    bool demonstrates_ = false;
    std::optional<int> end_; // the tick at which the player or the wait ended the menu
};

}  // namespace wrf::front
