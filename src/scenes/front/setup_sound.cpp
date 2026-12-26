#include "setup_sound.h"
#include <algorithm>

namespace wrf::front {
namespace {
auto& volume(auto& setup, Channel channel) { return channel == Channel::music ? setup.music_volume : setup.effect_volume; }
constexpr int full(Channel channel) { return channel == Channel::music ? 255 : 100; }
}  // namespace

bool is_on(const Setup& setup, Channel channel)
{
    return channel == Channel::music ? setup.music_level() != 0 : setup.effects_enabled();
}

void toggle(Setup& setup, Channel channel)
{
    const bool on = !is_on(setup, channel);
    if (channel == Channel::music) {
        setup.music_muted = !on;
    } else {
        setup.voices = on ? 8 : 0;
        if (on && !setup.card) setup.card = Setup{}.card;
    }
    // Files from the old menu can hold a volume of zero.
    if (on && !volume(setup, channel)) set_bars(setup, channel, 1);
}

int bars(const Setup& setup, Channel channel)
{
    return std::clamp((volume(setup, channel) * max_bars + full(channel) / 2) / full(channel), 1, max_bars);
}

void set_bars(Setup& setup, Channel channel, int bars)
{
    volume(setup, channel) = std::uint8_t((bars * full(channel) + max_bars / 2) / max_bars);
}

}  // namespace wrf::front
