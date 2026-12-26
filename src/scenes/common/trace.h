#pragma once
#include <cstdio>
#include <cstdlib>
#include <format>
#include <print>
#include <string>
#include <utility>

namespace wrf {

// The browser has no environment variables, so its build leaves these lines out.
#ifdef __EMSCRIPTEN__
inline constexpr bool trace_built = false;
#else
inline constexpr bool trace_built = true;
#endif

inline bool tracing()
{
    static const bool on = trace_built && std::getenv("WRF_TRACE") != nullptr;
    return on;
}

// Print one line for the tests when WRF_TRACE is set. They read it while the game runs.
template <class... Values>
void trace(std::format_string<Values...> format, Values&&... values)
{
    if constexpr (trace_built) {
        if (!tracing()) return;
        std::println(stderr, format, std::forward<Values>(values)...);
        std::fflush(stderr);
    }
}

// For the lines of trace(). 0 has no 0x in front, which {:#x} would add.
inline std::string hex(unsigned value) { return value ? std::format("{:#x}", value) : "0"; }

}  // namespace wrf
