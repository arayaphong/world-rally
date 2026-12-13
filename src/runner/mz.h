#pragma once

#include "real_mode.h"

#include <filesystem>

constexpr std::uint16_t psp_paragraphs = 0x10;

struct LoadedMz {
    std::uint16_t paragraphs;
    std::size_t image_size;
    std::optional<std::size_t> first_relocation;
};

LoadedMz load_mz(RealMode& machine, const std::filesystem::path& path,
                 std::uint16_t psp_segment, std::uint16_t memory_end,
                 std::uint16_t parent_psp);
