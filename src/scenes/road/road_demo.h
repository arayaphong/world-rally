#pragma once
#include "image.h"

namespace road {

// The end of a demonstration: it goes on for a moment while the picture turns black.
class DemoEnding {
public:
    // Only the first reason counts. The log names it.
    void begin(const char* reason)
    {
        if (ticks_ > 0) return;
        ticks_ = 1;
        reason_ = reason;
    }
    // Count one tick. Returns whether the demonstration is over.
    bool advance()
    {
        if (ticks_ >= length) return true;
        if (ticks_ > 0) ++ticks_;
        return false;
    }
    bool fades() const { return ticks_ >= fade_start; }
    // From 1 down to 0.
    float light() const { return fades() ? static_cast<float>(length - ticks_) / (length - fade_start) : 1; }
    wrf::Palette faded(wrf::Palette palette) const
    {
        const auto fade = [this](std::uint8_t channel) {
            return static_cast<std::uint8_t>(channel * (length - ticks_) / (length - fade_start));
        };
        for (auto& color : palette) color = {fade(color.r), fade(color.g), fade(color.b)};
        return palette;
    }
    const char* reason() const { return reason_; }

private:
    static constexpr int fade_start = 20, length = 100;
    int ticks_{}; // 0 until it begins
    const char* reason_ = "";
};

}  // namespace road
