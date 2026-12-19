#include "require.h"
#include "road_input.h"
#include "road_controller.h"

int main()
{
    wrf_host_v2 host{};
    host.abi_version = WRF_SCENE_ABI_V3;
    host.struct_size = sizeof(host);
    wrf_host_with_keys extended{};
    extended.base.struct_size = sizeof(extended);
    const road::RoadKeyboard::Bindings bindings{
        WRF_KEY_C, WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_RIGHT, WRF_KEY_ENTER, WRF_KEY_RSHIFT
    };
    for (auto key : bindings) extended.held[key] = 1;
    road::RoadKeyboard keyboard;
    keyboard.restore(extended.base, bindings);
    require(keyboard.buttons(bindings) ==
                (3u | road::kAccelerate | road::kBrake | road::kLeft | road::kRight),
            "restore remapped driving keys without inheriting jump or fire");
    require(!keyboard.apply({WRF_KEY_C, 1}), "repeated press is not an edge");
    require(!keyboard.apply({WRF_KEY_C, 0}) && keyboard.apply({WRF_KEY_C, 1}),
            "press after release must be a new edge");
    keyboard.restore(host, bindings);
    require(keyboard.buttons(bindings) == 3u && keyboard.apply({WRF_KEY_ENTER, 1}) &&
            (keyboard.buttons(bindings) & road::kJump), "event-only host fallback");
}
