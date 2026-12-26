// The scenes from the start of the game to the main menu, and the pages that open from it.
#include "context.h"
#include "credits.h"
#include "intro.h"
#include "logos.h"
#include "scores.h"
#include "setup_page.h"
#include "start.h"
#include <stdexcept>
#include <utility>
#include <variant>

namespace wrf::front {
namespace {
// The game starts with SETUP. A player who does not want to see it goes on to the logos at once.
class SkippedSetupPage {
public:
    wrf_result_v2 update(Key, wrf_state_v2&) { return go_to(WRF_SCENE_FADE); }
};

using Page = std::variant<SkippedSetupPage, SetupPage, LogosPage, SplitPage, IntroPage, StartPage, ScoresPage, CreditsPage>;

Page open_page(Context& context, wrf_state_v2& state, std::uint32_t id)
{
    switch (id) {
    case WRF_SCENE_SETUP:
        if (std::exchange(state.skip_setup, std::uint8_t{0})) return SkippedSetupPage();
        return SetupPage(context);
    case WRF_SCENE_FADE: return LogosPage(context);
    case WRF_SCENE_SPLIT: return SplitPage(context);
    case WRF_SCENE_BIGI: return IntroPage(context);
    case WRF_SCENE_START: return StartPage(context, state);
    case WRF_SCENE_HISCORE: return ScoresPage(context);
    case WRF_SCENE_CREDITS: return CreditsPage(context);
    default: throw std::invalid_argument("this module does not have the scene");
    }
}

class Front {
public:
    static constexpr const char* name = "front";
    static constexpr std::int32_t failure = 2;
    static bool handles(std::uint32_t id) { return id <= WRF_SCENE_HISCORE || id == WRF_SCENE_CREDITS; }

    Front(const Host& host, wrf_state_v2& state, std::uint32_t id) : context_(host), page_(open_page(context_, state, id)) {}
    wrf_result_v2 update(wrf_state_v2& state)
    {
        const Key key = context_.next_press();
        const auto result = std::visit([&](auto& page) { return page.update(key, state); }, page_);
        ++context_.ticks;
        return result;
    }

private:
    Context context_;
    Page page_; // refers to the context
};
}  // namespace
}  // namespace wrf::front

extern "C" const wrf_scene_v3* wrf_get_scene() { return wrf::SceneModule<wrf::front::Front>::descriptor(); }
