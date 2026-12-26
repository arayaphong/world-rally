#pragma once
#include "context.h"
#include "high_scores.h"
#include <optional>

namespace wrf::front {

// HISCORE: the best times of the four cups, one below the other in front of a waving flag.
class ScoresPage {
public:
    explicit ScoresPage(Context& context);
    wrf_result_v2 update(Key key, wrf_state_v2& state);

private:
    void draw_cup(int cup, const HighScores& scores);
    void draw_course(int left, int top, const char* name, const CourseScores& scores);
    void draw_score(int left, int top, int place, const Score& score);
    void draw_flag();
    void scroll(Key key);

    Context& context_;
    Strip small_font_, large_font_;
    Image flag_;
    Strip symbols_;    // faces of the drivers and cups
    Image table_;      // all cups
    Image waving_;     // the flag at this tick
    int top_ = 0;      // the row of the table at the top of the screen
    int wait_;         // ticks until the next cup
    std::optional<int> end_; // the tick at which the page began to disappear
    Music music_;
};

}  // namespace wrf::front
