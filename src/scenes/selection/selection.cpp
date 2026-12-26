// The menus between START and the race, and the pages after it. One module serves them all.
#include "context.h"
#include "cup.h"
#include "driver.h"
#include "post_race.h"
#include "prerace.h"
#include "scene_ids.h"
#include "scene_module.h"
#include <stdexcept>
#include <variant>

namespace wrf::selection {
namespace {
using Page = std::variant<CupPage, DriverPage, NamePage, PreracePage, ScorePage, ResultPage>;

Page open_page(Context& context, const wrf_state_v2& state, std::uint32_t id)
{
    switch (id) {
    case WRF_SCENE_CUP: return CupPage(context, state);
    case WRF_SCENE_DRIVER: return DriverPage(context, state);
    case WRF_SCENE_NAME: return NamePage(context, state);
    case WRF_SCENE_PRERACE: return PreracePage(context, state);
    case WRF_SCENE_HISORT: return ScorePage(context, state);
    case WRF_SCENE_GOV: return ResultPage(context, state);
    default: throw std::invalid_argument("this module does not have the scene");
    }
}

class Selection {
public:
    static constexpr const char* name = "selection";
    static constexpr std::int32_t failure = 1;
    static bool handles(std::uint32_t id)
    {
        return (id >= WRF_SCENE_CUP && id <= WRF_SCENE_PRERACE) || id == WRF_SCENE_HISORT || id == WRF_SCENE_GOV;
    }

    Selection(const Host& host, const wrf_state_v2& state, std::uint32_t id) : context_(host), page_(open_page(context_, state, id)) {}
    wrf_result_v2 update(wrf_state_v2& state)
    {
        return std::visit([&](auto& page) { return page.update(state); }, page_);
    }

private:
    Context context_;
    Page page_; // refers to the context
};
}  // namespace
}  // namespace wrf::selection

extern "C" const wrf_scene_v3* wrf_get_scene() { return wrf::SceneModule<wrf::selection::Selection>::descriptor(); }
