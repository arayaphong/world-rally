#pragma once
#include "host.h"
#include "image.h"
#include "pressed_keys.h"
#include "profile.h"
#include "setup.h"
#include <array>
#include <cstdint>
#include <optional>
#include <string>

namespace wrf::selection {

// Instruments of the sound bank.
enum class Sound : unsigned { cups = 3, drivers = 4, move = 5, accept = 6, knock = 7 };

// What the pages of this module have in common.
class Context {
public:
    explicit Context(const Host& services);

    void play(Sound sound) const;
    void play_track(unsigned track) const { host.play_track(track, setup.music_level()); }
    // The next key that goes down, or nothing.
    std::optional<wrf_key> next_press();
    // Fill the picture with copies of the image, which drift with time.
    void draw_background(const Image& image, bool reverse = false);
    void show() const { host.present(frame, palette); }

    Host host;
    Setup setup;
    Profile profile;
    Frame frame;
    Palette palette{};
    int ticks = 0;

private:
    PressedKeys keys_;
};

// The pictures of the drivers, in the order of their numbers.
inline constexpr std::array<const char*, WRF_RACER_COUNT> driver_pictures{
    "DEWEYDEL", "KOSHIRO", "HAMADA", "AMBROISE", "MATHIAS", "CHUCKIE", "ROSEMARY", "BANNER"};

std::string picture_path(const std::string& name);
Image load_picture(const Host& host, const std::string& name);
// The colors of the menus, from the picture of the map.
Palette menu_palette(const Image& map);
// One to three stars for a passed stage.
void draw_stars(Frame& frame, int left, int top, int count);

}  // namespace wrf::selection
