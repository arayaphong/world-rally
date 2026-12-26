#pragma once
#include "module_abi.h"
#include <optional>

namespace road {

// The choices of the pause menu, from top to bottom.
enum class PauseChoice { resume, lose, quit };

class PauseMenu {
public:
    void open() { choice_ = PauseChoice::resume; }
    bool is_open() const { return choice_.has_value(); }
    // The choice that the menu points at, or nothing while it is closed.
    std::optional<PauseChoice> choice() const { return choice_; }
    // Returns the choice if the key takes one. The menu then closes, but stays in the last picture of a race
    // that the player quits.
    std::optional<PauseChoice> press(wrf_key key);

private:
    std::optional<PauseChoice> choice_;
};

// Whether the key leaves the menu or the result of a race.
bool goes_back(wrf_key key);
bool confirms(wrf_key key);

}  // namespace road
