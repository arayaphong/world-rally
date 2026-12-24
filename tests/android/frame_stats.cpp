#include "frame_stats.h"
#include "require.h"

int main()
{
    constexpr std::int64_t ms = 1'000'000, refresh = 16'666'667;
    const auto near = [](double a, double b, double slack) { return std::abs(a - b) <= slack; };
    {
        FrameStats stats;
        require(stats.text(0) == "ยังไม่มีข้อมูล\n", "nothing measured yet");
        // 15 minutes with one frame in 50 slow, 27 frames one refresh late and one load of half a second.
        std::int64_t vsync = 5'000 * ms;
        for (int i = 0; i < 54'000; ++i) {
            vsync += refresh + (i % 2 ? 40'000 : -40'000); // the clock of a display is not perfect
            if (i % 2'000 == 999) vsync += refresh;
            if (i == 30'000) vsync += refresh * 30;
            stats.add(vsync, i % 50 ? 2 * ms : 9 * ms, ms / 2);
        }
        require(near(stats.frames_per_second(), 59.94, .02), "frames per second");
        require(near(stats.missed(), 27 + 30, 0), "missed refreshes: " + std::to_string(stats.missed()));
        require(near(stats.work_ms(.5), 2, .01) && near(stats.work_ms(.98), 2, .01), "usual work");
        require(near(stats.work_ms(.99), 9, .01), "slow work");
        const auto text = stats.text(3);
        std::fputs(text.c_str(), stdout);
        require(text.find("(0.11%)") != std::string::npos && text.find("3 ครั้ง") != std::string::npos, "text");
    }
    {
        FrameStats stats;
        for (int i = 0; i < 100; ++i) stats.add(1 + i * refresh, ms, ms);
        stats.interrupt();
        for (int i = 0; i < 100; ++i) stats.add(3'600'000 * ms + i * refresh, ms, ms);
        require(stats.missed() == 0, "time away does not count");
    }
    {
        // A display that starts at 120 Hz and settles at 60.
        FrameStats stats;
        std::int64_t vsync = 1;
        for (int i = 0; i < 1000; ++i) stats.add(vsync += i < 100 ? refresh / 2 : refresh, ms, ms);
        require(stats.missed() == 0, "a faster start is not a miss");
    }
    for (const int late : {2, 10}) {
        // Every frame takes too long. 10 refreshes are more than a step can hold.
        FrameStats stats;
        for (int i = 0; i <= 100; ++i) stats.add(1 + i * late * refresh, late * refresh, ms);
        require(stats.missed() == 100 * (late - 1), "a phone that is always late: " + std::to_string(stats.missed()));
        require(near(stats.frames_per_second(), 60. / late, .1), "and slow");
    }
}
