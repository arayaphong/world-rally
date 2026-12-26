#pragma once
#include "host.h"
#include "image.h"
#include "pressed_keys.h"
#include "setup.h"
#include <memory>
#include <optional>

namespace wrf {

struct StopTrack {
    void operator()(const Host* host) const noexcept { host->stop_track(); }
};
// Stops the music when it goes away. The host must outlive it.
using Music = std::unique_ptr<const Host, StopTrack>;

// What the pages of the menu modules have in common.
class MenuContext {
public:
    explicit MenuContext(const Host& services);

    // Does nothing if the player switched the effects off.
    void play_effect(unsigned instrument) const;
    void play_track(unsigned track) const { host.play_track(track, setup.music_level()); }
    [[nodiscard]] Music start_music(unsigned track) const;
    // The next key that goes down, or nothing.
    std::optional<wrf_key> next_press();

    Host host;
    Setup setup;
    Frame frame;
    Palette palette{};
    int ticks = 0;
    bool reads_gamepad = false; // next_press() also returns the buttons that no menu key stands for

private:
    PressedKeys keys_;
};

constexpr bool is_confirm(std::optional<wrf_key> key) { return key == WRF_KEY_ENTER || key == WRF_KEY_SPACE; }

}  // namespace wrf
