#pragma once
#include <concepts>
#include <cstddef>
#include <cstdint>
#include <span>
#include <stdexcept>

namespace wrf {

// Numbers in the files of the game have their lowest byte first.
template <std::unsigned_integral Number>
constexpr Number load_le(std::span<const std::uint8_t> bytes, std::size_t at = 0)
{
    if (at > bytes.size() || bytes.size() - at < sizeof(Number)) throw std::out_of_range("a number ends outside its file");
    Number number = 0;
    for (std::size_t i = 0; i < sizeof(Number); ++i)
        number = static_cast<Number>(number | static_cast<Number>(bytes[at + i]) << (8 * i));
    return number;
}

template <std::unsigned_integral Number>
constexpr void store_le(std::span<std::uint8_t> bytes, std::size_t at, Number number)
{
    if (at > bytes.size() || bytes.size() - at < sizeof(Number)) throw std::out_of_range("a number ends outside its file");
    for (std::size_t i = 0; i < sizeof(Number); ++i)
        bytes[at + i] = static_cast<std::uint8_t>(number >> (8 * i));
}

}  // namespace wrf
