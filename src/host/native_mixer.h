#pragma once

#include "audio_output.h"
#include "game_files.h"
#include <array>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <fstream>
#include <functional>
#include <memory>
#include <string>
#include <vector>
#define OV_EXCLUDE_STATIC_CALLBACKS
#include <vorbis/vorbisfile.h>

class NativeMixer {
public:
    // The files must outlive the mixer.
    explicit NativeMixer(const GameFiles& files);
    ~NativeMixer();
    NativeMixer(const NativeMixer&) = delete;
    NativeMixer& operator=(const NativeMixer&) = delete;
    void track(unsigned number, unsigned volume);
    void engine(unsigned speed, bool throttle);
    void effect(unsigned instrument);
    void set_effect_volume(unsigned percent);
    // Hosts that download music supply a loader. Playback then waits for track_ready.
    void set_track_loader(std::function<void(unsigned)> loader) { track_loader = std::move(loader); }
    void track_ready(unsigned number);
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

    const GameFiles& files;
    std::unique_ptr<GameFile> ogg_file;
    ogg_int64_t ogg_position = 0;
    OggVorbis_File ogg{};
    std::function<void(unsigned)> track_loader;
    bool ogg_open = false, awaiting_track = false;
    std::ofstream capture;
    unsigned current_track = 0, volume = 0, wave_phase = 0, effect_volume = 100;
    std::uint64_t remaining_frames = 0;
    std::array<std::uint8_t, 16384> block{};
    std::size_t block_offset = 0, block_end = 0;
    std::array<Sample, 64> samples{};
    Voice motor{}, skid_voice{};
    std::array<Voice, 8> effect_voices{};
    Clock::time_point epoch{}, last_pump{};
    // Samples kept queued on a real device, see pump.
    long queue_goal = rate * 2 / 70;
    std::uint64_t produced_since_start = 0, total_samples = 0;

    void start_clock();
    void close_ogg();
    void open_ogg(unsigned number);
    void refill_music();
    void load_sample(unsigned slot, const char* filename);
    void preload_road_sfx();
    void start_voice(const Sample& sample, unsigned hz, unsigned gain);
    int next_music();
};
