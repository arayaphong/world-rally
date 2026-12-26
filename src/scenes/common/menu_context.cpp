#include "menu_context.h"

namespace wrf {

MenuContext::MenuContext(const Host& services) : host(services), setup(Setup::load(host))
{
    host.set_effect_volume(setup.effect_level());
}

void MenuContext::play_effect(unsigned instrument) const
{
    if (setup.effects_enabled()) host.play_effect(instrument);
}

Music MenuContext::start_music(unsigned track) const
{
    play_track(track);
    return Music(&host);
}

std::optional<wrf_key> MenuContext::next_press()
{
    while (const auto event = host.poll_key()) {
        const bool wanted = event->key < WRF_KEY_COUNT || (reads_gamepad && wrf_is_pad_key(event->key));
        if (wanted && keys_.press(*event)) return event->key;
    }
    return std::nullopt;
}

}  // namespace wrf
