#pragma once

#include <algorithm>
#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>

// Carries mono U8 sound from the game thread to the audio callback without locks and converts
// it to the rate of the device. One thread calls push and one thread calls pull.
class SoundQueue {
public:
    // Returns how many samples fitted.
    std::size_t push(const std::uint8_t* samples, std::size_t count)
    {
        const auto end = written.load(std::memory_order_relaxed);
        const std::uint32_t room = size - (end - taken.load(std::memory_order_acquire));
        count = std::min<std::size_t>(count, room);
        for (std::size_t i = 0; i < count; ++i) ring[(end + i) % size] = samples[i];
        written.store(end + static_cast<std::uint32_t>(count), std::memory_order_release);
        return count;
    }

    // Samples not taken yet. The device holds a few milliseconds more.
    long queued() const
    {
        return static_cast<long>(written.load(std::memory_order_relaxed) - taken.load(std::memory_order_acquire));
    }
    unsigned underruns() const { return dry_spells.load(std::memory_order_relaxed); }

    // Fill frames with the same sound in every channel. step is the number of queued samples per frame.
    void pull(float* out, int frames, int channels, double step)
    {
        auto at = taken.load(std::memory_order_relaxed);
        std::uint32_t left = written.load(std::memory_order_acquire) - at;
        if (!playing && left >= start_level) playing = true;
        for (int i = 0; i < frames; ++i, out += channels) {
            // Two samples to mix, after stepping over the ones that have been played.
            const auto passed = static_cast<std::uint32_t>(position);
            if (playing && left < passed + 2) {
                playing = false;
                dry_spells.fetch_add(1, std::memory_order_relaxed);
            }
            if (playing) {
                at += passed;
                left -= passed;
                position -= passed;
                const float a = level(at), b = level(at + 1);
                last = a + (b - a) * static_cast<float>(position);
                position += step;
            } else {
                last *= .99f; // fade instead of clicking
            }
            std::fill_n(out, channels, last);
        }
        taken.store(at, std::memory_order_release);
    }

    // Forget everything. Neither push nor pull may run meanwhile.
    void clear()
    {
        taken.store(written.load());
        position = 0;
        playing = false;
        last = 0;
    }

private:
    static constexpr std::uint32_t size = 4096;        // 184 ms at 22,222 Hz
    static constexpr std::uint32_t start_level = 400;  // 18 ms, less than the mixer keeps ready

    std::array<std::uint8_t, size> ring{};
    std::atomic<std::uint32_t> written{0}, taken{0};
    std::atomic<unsigned> dry_spells{0};
    // Only pull uses these.
    double position = 0;
    bool playing = false;
    float last = 0;

    float level(std::uint32_t at) const { return (static_cast<int>(ring[at % size]) - 128) / 128.f; }
};
