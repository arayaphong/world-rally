#pragma once
#include "host.h"
#include <array>
#include <cstdint>
#include <optional>
#include <string_view>

namespace wrf::selection {

inline constexpr int cup_count = 4, stages_per_cup = 4;
inline constexpr std::array<std::string_view, cup_count> cup_names{"rookie", "amateur", "pro-am", "pro"};

// Characters of a name, in the order the name page shows them.
inline constexpr std::string_view name_alphabet = "abcdefghijklmnopqrstuvwxyz 0123456789-.!?";
using Name = std::array<char, 3>;

// The player's name and progress, kept as text in data/profile.ini.
struct Profile {
    std::optional<Name> name;
    // The best result by cup and stage: 3, 2, 1 for first to third, 0 when not passed.
    std::array<std::array<std::uint8_t, stages_per_cup>, cup_count> stars{};
    // One bit for each cup won before stars were counted. Only SETUP.CFG stores them.
    std::uint8_t old_wins = 0;

    // Players may edit the file, so anything the game could not have written counts as absent.
    static Profile load(const Host& host, std::uint8_t old_wins);
    void save(const Host& host) const;

    // A cup is won by passing all its stages with enough stars, which opens the next cup.
    bool cup_won(int cup) const;
    bool cup_open(int cup) const;
    // What a stage needs besides an open cup.
    bool earlier_stages_passed(int cup, int stage) const;
};

}  // namespace wrf::selection
