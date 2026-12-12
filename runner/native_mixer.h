#pragma once

#include "audio_output.h"
#include <array>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <vector>

class NativeMixer {
public:
    explicit NativeMixer(const std::filesystem::path& root);
    void track(unsigned number, unsigned volume);
    void engine(unsigned speed, bool throttle);
    void effect(unsigned instrument);
    void pump(AudioOutput& output);

private:
    static constexpr unsigned rate = 22222;
    using Clock = std::chrono::steady_clock;
    struct Sample {
        std::vector<std::int8_t> bytes;
        std::size_t repeat = 0, end = 0;
        unsigned volume = 64;
    };
    struct Voice {
        const Sample* sample = nullptr;
        std::uint64_t phase = 0;
        unsigned hz = 0, gain = 0;
        int next();
    };

    std::filesystem::path root;
    std::ifstream wav;
    std::ofstream capture;
    unsigned current_track = 0, volume = 0, wave_phase = 0;
    std::uint32_t remaining_frames = 0;
    std::array<std::uint8_t, 16384> block{};
    std::size_t block_offset = 0, block_end = 0;
    std::array<Sample, 40> samples{};
    Voice motor, effect_voice;
    Clock::time_point epoch{};
    std::uint64_t produced_since_start = 0, total_samples = 0;

    void start_clock();
    void open_wav(unsigned number);
    void load_instruments(bool menu);
    int next_music();
};
