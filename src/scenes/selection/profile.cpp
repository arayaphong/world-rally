#include "profile.h"
#include "setup_config.h"
#include <algorithm>
#include <format>
#include <iterator>
#include <numeric>
#include <span>
#include <string>

namespace wrf::selection {
namespace {
// The text after "key=" at the start of a line. The first line is a heading.
std::string_view value_of(std::string_view text, std::string_view key)
{
    const std::string start = std::format("\n{}=", key);
    const auto at = text.find(start);
    if (at == std::string_view::npos) return {};
    const auto value = text.substr(at + start.size());
    return value.substr(0, value.find_first_of("\r\n"));
}

std::optional<Name> parse_name(std::string_view value)
{
    Name name{' ', ' ', ' '}; // editors may strip the spaces at the end
    if (value.empty() || value.size() > name.size()) return std::nullopt;
    std::ranges::transform(value, name.begin(), [](char c) { return c >= 'A' && c <= 'Z' ? char(c - 'A' + 'a') : c; });
    if (std::string_view(name).find_first_not_of(name_alphabet) != std::string_view::npos) return std::nullopt;
    return name;
}
}  // namespace

Profile Profile::load(const Host& host, std::uint8_t old_wins)
{
    const Bytes file = host.read_save(WRF_PROFILE_PATH).value_or(Bytes{});
    const std::string text(file.begin(), file.end());
    Profile profile{.name = parse_name(value_of(text, "name")), .old_wins = old_wins};
    for (int cup = 0; cup < cup_count; ++cup) {
        const auto value = value_of(text, cup_names[cup]);
        if (value.size() != 2 * stages_per_cup - 1 || value.find_first_not_of("0123 ") != std::string_view::npos) continue;
        for (int stage = 0; stage < stages_per_cup; ++stage)
            if (const char digit = value[2 * stage]; digit != ' ') profile.stars[cup][stage] = std::uint8_t(digit - '0');
    }
    return profile;
}

void Profile::save(const Host& host) const
{
    std::string text = "[player]\n";
    if (name) text += std::format("name={}\n", std::string_view(*name));
    for (int cup = 0; cup < cup_count; ++cup) {
        const auto& [first, second, third, fourth] = stars[cup];
        std::format_to(std::back_inserter(text), "{}={} {} {} {}\n", cup_names[cup], first, second, third, fourth);
    }
    host.write(WRF_PROFILE_PATH, Bytes(text.begin(), text.end()));
}

bool Profile::cup_won(int cup) const
{
    // An average of 2.00, 1.50 and 1.00 stars: the harder the cup, the less it asks.
    static constexpr std::array needed{8, 6, 4, 4};
    if (old_wins & 1 << cup) return true;
    return !std::ranges::contains(stars[cup], 0) && std::reduce(stars[cup].begin(), stars[cup].end(), 0) >= needed[cup];
}

bool Profile::cup_open(int cup) const { return cup == 0 || cup_won(cup - 1) || cup_won(cup); }

bool Profile::earlier_stages_passed(int cup, int stage) const
{
    return cup_won(cup) || !std::ranges::contains(std::span(stars[cup]).first(stage), 0);
}

}  // namespace wrf::selection
