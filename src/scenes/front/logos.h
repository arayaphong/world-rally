#pragma once
#include "context.h"
#include <array>
#include <cstddef>
#include <optional>

namespace wrf::front {

// FADE: shows two logos, one after the other. A key skips one.
class LogosPage {
public:
    explicit LogosPage(Context& context);
    wrf_result_v2 update(Key key, wrf_state_v2& state);

private:
    Context& context_;
    std::array<Image, 2> logos_;
    std::size_t logo_ = 0;
    int start_ = 0; // the tick at which this logo appeared
};

// SPLIT: the last logo before the intro.
class SplitPage {
public:
    explicit SplitPage(Context& context);
    wrf_result_v2 update(Key key, wrf_state_v2& state);

private:
    Context& context_;
    Image picture_;
    std::optional<int> end_; // the tick at which it began to disappear
};

}  // namespace wrf::front
