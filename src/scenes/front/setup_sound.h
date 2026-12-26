#pragma once
#include "setup.h"

namespace wrf::front {

// The two sounds that the player can switch off and set from one to ten bars.
enum class Channel { effects, music };

inline constexpr int max_bars = 10;

bool is_on(const Setup& setup, Channel channel);
void toggle(Setup& setup, Channel channel);
// The stored volume, which survives switching the sound off.
int bars(const Setup& setup, Channel channel);
void set_bars(Setup& setup, Channel channel, int bars);

}  // namespace wrf::front
