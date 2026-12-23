#pragma once

#include <cstddef>
#include <cstdint>
#include <iosfwd>
#include <memory>
#include <string>
#include <vector>

class AudioOutput {
public:
    AudioOutput();
    ~AudioOutput();

    void submit(unsigned rate, const std::uint8_t* samples, std::size_t count);
    // Samples waiting to be heard, or -1 when there is no device to ask.
    long queued();
    unsigned underrun_count() const { return underruns; }
    unsigned long capacity() const { return buffer_frames; }
    void finish();
    void print_trace(std::ostream& output) const;

private:
    struct Device;
    std::unique_ptr<Device> device;
    std::vector<std::uint8_t> pending;
    std::string device_name = "default";
    unsigned sample_rate = 0;
    std::uint64_t submitted = 0;
    std::uint64_t accepted = 0;
    std::uint64_t dropped = 0;
    unsigned underruns = 0;
    std::uint32_t sample_hash = 2166136261u;
    unsigned long buffer_frames = 0;
    unsigned long period_frames = 0;
    unsigned long start_threshold = 0;
    std::uint64_t delay_sum = 0;
    std::uint64_t delay_samples = 0;

    void write_pending();
};
