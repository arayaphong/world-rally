#pragma once
#include "host.h"
#include "setup_config.h"
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>

namespace wrf {

// data/SETUP/SETUP.CFG, version 11. The members lie in the order of the file, and their values here are
// the defaults of a new player. Bytes without a known meaning must stay as they are when saving.
struct Setup {
    using PadButtons = std::array<wrf_key, SETUP_PAD_COUNT>; // indexed by SETUP_PAD_*

    std::uint8_t version = SETUP_VERSION;
    // Sound Blaster Pro and eight voices: effects and music both start on.
    std::uint8_t card = 33;
    std::array<std::uint8_t, 2> port{32, 2};
    std::uint8_t irq = 7;
    std::uint8_t dma = 1;
    std::array<std::uint8_t, 4> rate{34, 86, 0, 64};
    std::uint8_t music_volume = 255;
    std::uint8_t voices = 8;
    std::uint8_t effect_volume = 100; // percent
    std::array<std::uint8_t, 6> bindings{72, 80, 75, 77, 28, 54}; // Set 1 codes, see setup_keys.h
    std::array<std::uint8_t, 2> unknown_19{};
    std::array<std::uint8_t, 8> control_map{72, 80, 75, 77, 28, 54};
    // Only this port writes these buttons. DOS keeps scan codes here, so read them with pad_buttons().
    PadButtons stored_pad_buttons{};
    std::array<std::uint8_t, 10> unknown_33{};
    std::uint8_t music_muted = 0;     // only in this port; 0 in the retail file
    std::uint8_t rumble_disabled = 0; // only in this port
    std::array<std::uint8_t, 12> action_masks{4, 0, 8, 0, 1, 0, 2, 0, 16, 0, 32, 0}; // six 16-bit numbers
    std::uint8_t cups_won = 0; // one bit for each cup won before stars were counted
    std::uint8_t unknown_58 = 0;
    std::uint8_t rotation = 0;
    std::uint8_t camera = 2;
    std::uint8_t depth = 3;
    std::uint8_t object_mapping = 1;
    std::uint8_t road_mapping = 1;
    std::uint8_t dust = 1;
    std::uint8_t unknown_65 = 1;
    std::uint8_t language = 0;
    std::uint8_t keyboard = 0;

    bool operator==(const Setup&) const = default;

    bool effects_enabled() const { return card && voices && effect_volume; }
    unsigned effect_level() const { return std::min<unsigned>(effect_volume, 100); }
    // From 0 to 255. The stored volume survives switching the music off.
    unsigned music_level() const { return music_muted ? 0 : music_volume; }
    PadButtons pad_buttons() const;

    // Throws if the file is damaged. Saves the defaults if there is no file yet.
    static Setup load(const Host& host);
    void save(const Host& host) const;
};

static_assert(sizeof(Setup) == SETUP_SIZE && alignof(Setup) == 1);
static_assert(offsetof(Setup, bindings) == SETUP_BINDINGS && offsetof(Setup, control_map) == SETUP_CONTROL_MAP);
static_assert(offsetof(Setup, stored_pad_buttons) == SETUP_PAD_BINDINGS);
static_assert(offsetof(Setup, music_muted) == SETUP_MUSIC_MUTED);
static_assert(offsetof(Setup, action_masks) == SETUP_ACTION_MASKS && offsetof(Setup, cups_won) == SETUP_CUP_UNLOCK);
static_assert(offsetof(Setup, rotation) == SETUP_ROTATION && offsetof(Setup, keyboard) == SETUP_KEYBOARD);

}  // namespace wrf
