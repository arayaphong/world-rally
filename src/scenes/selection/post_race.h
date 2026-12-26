#pragma once
#include "context.h"
#include <array>
#include <optional>

namespace wrf::selection {

// HISORT: puts the race into the high scores. It shows nothing.
class ScorePage {
public:
    ScorePage(Context& context, const wrf_state_v2& state);
    wrf_result_v2 update(wrf_state_v2& state);
};

// GOV: keeps the best result of the stage and shows the ranks, then the winner of a cup.
class ResultPage {
public:
    ResultPage(Context& context, const wrf_state_v2& state);
    wrf_result_v2 update(wrf_state_v2& state);

private:
    void record_result();
    void sort_ranks();
    void load_faces();
    // What follows each of the two pages.
    wrf_result_v2 leave(wrf_state_v2& state);
    wrf_result_v2 leave_ranks(wrf_state_v2& state);
    wrf_result_v2 leave_winner(wrf_state_v2& state);
    void draw(const wrf_state_v2& state);
    void draw_ranks(const wrf_state_v2& state);
    void draw_entry(const wrf_race_entry_v2& entry, const wrf_state_v2& state, int x, int y);
    void draw_winner(const wrf_state_v2& state);

    Context& context_;
    int cup_, stage_;
    Image map_, background_;
    Strip small_font_, large_font_;
    Strip faces_; // in the colors of the map
    std::optional<Image> cup_picture_, driver_picture_;
    std::array<wrf_race_entry_v2, WRF_RACER_COUNT> entries_{};
    int driver_ = 0, rank_ = -1; // of the player
    bool passed_ = false;
    bool won_ = false;    // this result won the cup
    bool winner_ = false; // the winner page is open, which follows the ranks
    int timer_ = 0;
};

}  // namespace wrf::selection
