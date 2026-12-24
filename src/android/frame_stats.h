#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <string>

// Counts times in steps of 0.01 ms, so that a long session needs no more memory than a short one.
class TimeTable {
public:
    void add(std::int64_t nanoseconds)
    {
        nanoseconds = std::max<std::int64_t>(nanoseconds, 0);
        ++total;
        longest = std::max(longest, nanoseconds);
        sum_ms += nanoseconds / 1e6;
        const auto step = nanoseconds / step_ns;
        if (step < static_cast<std::int64_t>(steps.size())) ++steps[step];
        else beyond_ms += nanoseconds / 1e6;
    }
    std::uint32_t count() const { return total; }
    double total_ms() const { return sum_ms; }
    double longest_ms() const { return longest / 1e6; }
    // The time that this share of the entries does not exceed.
    double percentile(double share) const
    {
        const auto wanted = static_cast<std::uint32_t>(std::ceil(total * share));
        std::uint32_t seen = 0;
        for (std::size_t i = 0; i < steps.size(); ++i)
            if ((seen += steps[i]) >= wanted && seen) return middle_ms(i);
        return longest_ms();
    }
    // How many whole periods passed beyond the one that each entry should take.
    double skipped(double period_ms) const
    {
        std::uint32_t outside = total;
        double result = 0;
        for (std::size_t i = 0; i < steps.size(); ++i) {
            outside -= steps[i];
            result += steps[i] * std::max(0., std::round(middle_ms(i) / period_ms) - 1);
        }
        return result + std::round(beyond_ms / period_ms) - outside;
    }

private:
    static constexpr std::int64_t step_ns = 10'000;
    static constexpr double middle_ms(std::size_t i) { return (i + .5) * step_ns / 1e6; }

    std::array<std::uint32_t, 10'000> steps{}; // up to 100 ms
    std::uint32_t total = 0;
    std::int64_t longest = 0;
    double sum_ms = 0, beyond_ms = 0; // of all, and of the ones that steps cannot hold
};

// What the player's phone made of the game. Times are in nanoseconds.
class FrameStats {
public:
    // vsync is the display refresh that the frame belongs to, work the time to run and draw it,
    // and handover the time to give the picture to the display, which waits when the GPU is behind.
    void add(std::int64_t vsync, std::int64_t work, std::int64_t handover)
    {
        if (last_vsync) gaps.add(vsync - last_vsync);
        last_vsync = vsync;
        works.add(work);
        handovers.add(handover);
    }
    // The time until the next frame does not count, because the game was away.
    void interrupt() { last_vsync = 0; }

    double frames_per_second() const { return gaps.count() ? 1000 * gaps.count() / gaps.total_ms() : 0; }
    // Against the 60 Hz that the game asks for. The usual gap would hide a phone that is always late.
    double missed() const { return gaps.skipped(1000 / 60.); }
    double work_ms(double share) const { return works.percentile(share); }

    std::string text(unsigned silences) const
    {
        if (!gaps.count()) return "ยังไม่มีข้อมูล\n";
        const double lost = missed(), refreshes = gaps.count() + lost;
        char line[1024];
        std::snprintf(line, sizeof line,
                      "เฉลี่ย %.1f เฟรมต่อวินาที นาน %.0f วินาที\n"
                      "พลาด vsync %.0f จาก %.0f (%.2f%%) นานสุด %.0f ms\n"
                      "งานต่อเฟรม กลาง %.1f p99 %.1f นานสุด %.0f ms\n"
                      "ส่งภาพให้จอ กลาง %.1f p99 %.1f ms\n"
                      "เสียงขาดช่วง %u ครั้ง\n",
                      frames_per_second(), gaps.total_ms() / 1000, lost, refreshes, 100 * lost / refreshes,
                      gaps.longest_ms(), works.percentile(.5), works.percentile(.99), works.longest_ms(),
                      handovers.percentile(.5), handovers.percentile(.99), silences);
        return line;
    }

private:
    TimeTable gaps, works, handovers;
    std::int64_t last_vsync = 0;
};
