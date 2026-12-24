#pragma once

#include <string>

// Let go of the sound device while the game is away. The next sound opens it again.
void suspend_audio();
// How often the sound ran dry since the game started, in the game's queue or in the device.
unsigned audio_underruns();
// The device and how much sound waits for it, for the measurement page.
std::string describe_audio();
