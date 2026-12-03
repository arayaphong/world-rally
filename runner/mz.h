#pragma once

#include "real_mode.h"

#include <filesystem>

constexpr std::uint16_t psp_paragraphs = 0x10;

std::uint16_t load_mz(RealMode& machine, const std::filesystem::path& path,
                      std::uint16_t psp_segment, std::uint16_t memory_end,
                      std::uint16_t parent_psp);
