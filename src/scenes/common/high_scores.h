#pragma once
#include "host.h"
#include <array>
#include <cstdint>
#include <string>

namespace wrf {

struct Score {
    std::uint8_t driver{};
    std::array<char, 3> name{};
    std::uint32_t ticks{}; // 70 per second

    bool operator==(const Score&) const = default;
};

struct CourseScores {
    std::array<Score, 3> fastest;
    Score best_lap;

    bool operator==(const CourseScores&) const = default;
};

// data/HISCORE/HISCORE.DAT
struct HighScores {
    enum class Origin { file, repaired, defaults };

    std::array<CourseScores, WRF_COURSE_COUNT> courses;
    Origin origin = Origin::defaults; // whether the file lacks something that is here

    HighScores(); // the scores of a new game
    // Records that are damaged or missing become those of a new game. Throws if the file cannot be read.
    static HighScores load(const Host& host);
    void save(const Host& host) const;
};

// Minutes, seconds and hundredths with a separator after each of the first two, such as "01[23]45".
std::string race_time(std::uint32_t ticks, char after_minutes, char after_seconds);

}  // namespace wrf
