#pragma once
#include "menu_context.h"
#include "scene_ids.h"
#include "scene_module.h"
#include <optional>
#include <utility>

namespace wrf::front {

using Key = std::optional<wrf_key>;

// Instruments of the sound bank.
enum class Sound : unsigned { move = 33, accept = 34 };

inline constexpr int black = 63; // as darker levels of the screen

// What the pages of this module have in common. Each page draws one tick in update() and shows it.
class Context : public MenuContext {
public:
    using MenuContext::MenuContext;

    void play(Sound sound) const { play_effect(std::to_underlying(sound)); }
    void show(int darker = 0) const { host.present(frame, vga_palette(palette, darker)); }
};

// Back to START, which then appears slowly.
inline wrf_result_v2 go_to_start(wrf_state_v2& state)
{
    state.fade_in_menu = 1;
    return go_to(WRF_SCENE_START);
}

}  // namespace wrf::front
