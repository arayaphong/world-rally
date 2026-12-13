#pragma once

#include <filesystem>
#include <string_view>

struct wrf_state_v2;

void run_native_module(const std::filesystem::path& install_root, std::string_view module_name,
                       const wrf_state_v2* scotland = nullptr);
