#include "road_pause.h"
#include <utility>

namespace road {
namespace {
constexpr int choices = 3;
}

bool goes_back(wrf_key key) { return key == WRF_KEY_ESCAPE || key == WRF_PAD_START || key == WRF_PAD_BACK; }
bool confirms(wrf_key key) { return key == WRF_KEY_ENTER || key == WRF_PAD_A; }

std::optional<PauseChoice> PauseMenu::press(wrf_key key)
{
    if (!choice_) return std::nullopt;
    if (goes_back(key)) {
        choice_.reset();
        return PauseChoice::resume;
    }
    if (confirms(key)) return choice_ == PauseChoice::quit ? choice_ : std::exchange(choice_, std::nullopt);
    const auto move = [this](int rows) {
        choice_ = static_cast<PauseChoice>((static_cast<int>(*choice_) + rows + choices) % choices);
    };
    if (key == WRF_KEY_UP || key == WRF_PAD_UP) move(-1);
    if (key == WRF_KEY_DOWN || key == WRF_PAD_DOWN) move(1);
    return std::nullopt;
}

}  // namespace road
