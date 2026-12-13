#pragma once

#include "module_abi.h"

#include <array>
#include <filesystem>
#include <fstream>
#include <stdexcept>

/* Read an older RALLY checkpoint for the --scotland command. The scene modules
   share only the decoded race state. */
inline wrf_state_v2 read_scotland_checkpoint(const std::filesystem::path& path)
{
    std::array<uint8_t, 219> bytes{};
    std::ifstream input(path, std::ios::binary);
    if (!input.read(reinterpret_cast<char*>(bytes.data()), bytes.size()) ||
        input.peek() != std::ifstream::traits_type::eof()) {
        throw std::runtime_error("expected a 219-byte Scotland handoff file");
    }
    const auto read32 = [&bytes](std::size_t at) {
        return uint32_t(bytes[at]) | uint32_t(bytes[at + 1]) << 8 |
               uint32_t(bytes[at + 2]) << 16 | uint32_t(bytes[at + 3]) << 24;
    };
    if (read32(0xc7) != UINT32_MAX || read32(0xd3) != 0x12345678) {
        throw std::runtime_error("expected a Scotland race handoff");
    }

    wrf_state_v2 state{};
    for (std::size_t i = 0; i < WRF_RACER_COUNT; ++i) {
        const auto flags = read32(i * 24 + 4);
        state.grid[i] = {read32(i * 24), uint8_t((flags & 2) != 0), uint8_t((flags & 1) != 0)};
    }
    state.course = WRF_COURSE_SCOTLAND;
    state.credits = bytes[0xc3] ^ 0xff;
    state.lap_limit = bytes[0xcf] == 0xff ? 3 : 4;
    for (std::size_t i = 0; i < sizeof(state.driver_name); ++i) {
        state.driver_name[i] = static_cast<char>(bytes[0xc0 + i]);
    }
    state.grid_ready = 1;
    return state;
}
