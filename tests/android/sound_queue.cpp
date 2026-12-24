#include "require.h"
#include "sound_queue.h"

#include <atomic>
#include <cmath>
#include <thread>
#include <vector>

static std::vector<float> pull(SoundQueue& queue, int frames, double step = 1)
{
    std::vector<float> out(frames);
    queue.pull(out.data(), frames, 1, step);
    return out;
}
static int sample(float level) { return static_cast<int>(std::lround(level * 128)) + 128; }

int main()
{
    {
        SoundQueue queue;
        const std::vector<std::uint8_t> loud(399, 228);
        queue.push(loud.data(), loud.size());
        require(pull(queue, 64)[63] == 0 && queue.queued() == 399 && queue.underruns() == 0, "waits for a reserve");
        queue.push(loud.data(), 1);
        std::vector<float> stereo(64);
        queue.pull(stereo.data(), 32, 2, 1);
        require(sample(stereo[0]) == 228 && sample(stereo[63]) == 228, "both channels");
        pull(queue, 1000);
        require(queue.underruns() == 1, "running dry counts once");
        require(std::abs(pull(queue, 1000).back()) < .001f, "and fades to silence");
        queue.push(loud.data(), loud.size());
        require(sample(pull(queue, 1)[0]) == 228, "and recovers");
        queue.clear();
        require(queue.queued() == 0 && pull(queue, 1)[0] == 0 && queue.underruns() == 1, "clear");
        const std::vector<std::uint8_t> flood(5000, 128);
        require(queue.push(flood.data(), flood.size()) == 4096 && queue.push(flood.data(), 1) == 0, "a full queue takes no more");
    }
    {
        // A 440 Hz tone keeps its pitch and shape at 48 kHz.
        SoundQueue queue;
        const double from = 22222, to = 48000, turn = 6.283185307179586 * 440;
        std::vector<std::uint8_t> tone(4000);
        for (unsigned i = 0; i < tone.size(); ++i)
            tone[i] = static_cast<std::uint8_t>(std::lround(128 + 100 * std::sin(turn * i / from)));
        queue.push(tone.data(), tone.size());
        double worst = 0;
        const auto out = pull(queue, 8000, from / to);
        for (unsigned i = 0; i < out.size(); ++i)
            worst = std::max(worst, std::abs(out[i] * 128 - 100 * std::sin(turn * i / to)));
        require(worst < 1.5 && queue.underruns() == 0, "resampling");
    }
    {
        // Two threads. Every sample arrives once and in order.
        SoundQueue queue;
        constexpr int total = 400000;
        std::atomic<bool> sent_all{false};
        std::thread game([&] {
            std::uint8_t block[317];
            for (int sent = 0; sent < total;) {
                for (int i = 0; i < 317; ++i) block[i] = static_cast<std::uint8_t>((sent + i) % 251);
                const auto fitted = queue.push(block, 317);
                sent += static_cast<int>(fitted);
                if (fitted < 317) std::this_thread::yield();
            }
            sent_all = true;
        });
        int expected = 0;
        bool in_order = true;
        while (expected < total - 1) {
            if (!sent_all && queue.queued() < 400) {
                std::this_thread::yield();
                continue;
            }
            for (const float level : pull(queue, std::min(96, total - 1 - expected))) {
                in_order &= sample(level) == expected % 251;
                ++expected;
            }
            if (!in_order) break;
        }
        game.join();
        require(in_order && queue.underruns() == 0, "samples in order between threads");
    }
}
