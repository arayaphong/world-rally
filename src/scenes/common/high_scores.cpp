#include "high_scores.h"
#include "little_endian.h"
#include <algorithm>
#include <format>
#include <span>

namespace wrf {
namespace {
constexpr const char* path = "data/HISCORE/HISCORE.DAT";
constexpr std::size_t record_size = 8, records = 4 * std::size_t{WRF_COURSE_COUNT};

constexpr CourseScores new_scores{{{{0, {'g', 'i', 'n'}, 21000}, {1, {'l', 'e', 'm'}, 25200}, {2, {'p', 'a', 't'}, 29400}}},
                                  {3, {'w', 'r', 'f'}, 8400}};

Score& record(HighScores& scores, std::size_t index)
{
    CourseScores& course = scores.courses[index / 4];
    return index % 4 < 3 ? course.fastest[index % 4] : course.best_lap;
}
}  // namespace

HighScores::HighScores() { courses.fill(new_scores); }

HighScores HighScores::load(const Host& host)
{
    HighScores scores;
    const auto file = host.try_read(path);
    if (!file) {
        if (file.error().missing()) return scores;
        throw HostError(file.error().status, std::string("cannot read ") + path);
    }
    scores.origin = Origin::file;
    for (std::size_t i = 0; i < records; ++i) {
        const auto bytes = std::span(*file).subspan(std::min(i * record_size, file->size()));
        if (bytes.size() < record_size || bytes[0] >= WRF_RACER_COUNT) {
            scores.origin = Origin::repaired;
            continue;
        }
        Score& score = record(scores, i);
        score.driver = bytes[0];
        std::ranges::copy(bytes.subspan(1, 3), score.name.begin());
        score.ticks = load_le<std::uint32_t>(bytes, 4);
    }
    return scores;
}

void HighScores::save(const Host& host) const
{
    std::array<std::uint8_t, records * record_size> bytes;
    HighScores copy = *this;
    for (std::size_t i = 0; i < records; ++i) {
        const Score& score = record(copy, i);
        const auto out = std::span(bytes).subspan(i * record_size, record_size);
        out[0] = score.driver;
        std::ranges::copy(score.name, out.begin() + 1);
        store_le(out, 4, score.ticks);
    }
    host.write(path, bytes);
}

std::string race_time(std::uint32_t ticks, char after_minutes, char after_seconds)
{
    return std::format("{:02}{}{:02}{}{:02}", ticks / 4200 % 100, after_minutes, ticks / 70 % 60, after_seconds,
                       ticks % 70 * 100 / 70);
}

}  // namespace wrf
