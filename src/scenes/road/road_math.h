#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>

// The numbers of the DOS game: whole numbers, and 32 bits with 16 of them after the point.
namespace road {

constexpr std::int32_t fixed_one = 0x10000;
constexpr std::int32_t to_fixed(double value) { return static_cast<std::int32_t>(value * fixed_one); }
constexpr double from_fixed(std::int64_t value) { return static_cast<double>(value) / fixed_one; }
// The product keeps its low 32 bits, as in the DOS game.
constexpr std::int32_t fixed_mul(std::int32_t a, std::int32_t b)
{
    return static_cast<std::int32_t>(std::int64_t{a} * b >> 16);
}

inline int floor_to_int(double value) { return static_cast<int>(std::floor(value)); }
// The place in a circle of this size, from 0 on. The value can be negative.
constexpr int wrap(int value, int size) { return (value % size + size) % size; }

constexpr std::int32_t toward_zero(std::int32_t value, std::int32_t step)
{
    return value - std::clamp(value, -step, step);
}

}  // namespace road
