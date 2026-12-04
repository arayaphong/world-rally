#include "audio_output.h"

#include <alsa/asoundlib.h>

#include <algorithm>
#include <chrono>
#include <ostream>
#include <stdexcept>
#include <string>
#include <thread>

namespace {

constexpr unsigned device_latency_us = 100'000;
constexpr auto finish_timeout = std::chrono::milliseconds(400);
constexpr auto wait_interval = std::chrono::milliseconds(5);

void check_alsa(int result, const char* action)
{
    if (result < 0) {
        throw std::runtime_error(std::string("ALSA ") + action + ": " + snd_strerror(result));
    }
}

} // namespace

struct AudioOutput::Device {
    snd_pcm_t* pcm = nullptr;

    explicit Device(unsigned rate)
    {
        check_alsa(snd_pcm_open(&pcm, "default", SND_PCM_STREAM_PLAYBACK, SND_PCM_NONBLOCK),
                   "open default playback");
        const auto params = snd_pcm_set_params(pcm, SND_PCM_FORMAT_U8, SND_PCM_ACCESS_RW_INTERLEAVED,
                                               1, rate, 1, device_latency_us);
        if (params < 0) {
            snd_pcm_close(pcm);
            check_alsa(params, "set mono U8 playback parameters");
        }
    }

    ~Device() { snd_pcm_close(pcm); }
};

AudioOutput::AudioOutput() = default;
AudioOutput::~AudioOutput() = default;

void AudioOutput::submit(unsigned rate, const std::uint8_t* samples, std::size_t count)
{
    if (!count) {
        return;
    }
    if (!device || rate != sample_rate) {
        finish();
        device = std::make_unique<Device>(rate);
        sample_rate = rate;
    }

    // Keep a quarter-second backlog at most if the device or guest falls behind.
    write_pending();
    const auto queued = std::min(count, std::size_t{rate / 4} - pending.size());
    pending.insert(pending.end(), samples, samples + queued);
    submitted += count;
    dropped += count - queued;
    write_pending();
}

void AudioOutput::write_pending()
{
    bool recovered = false;
    while (!pending.empty()) {
        const auto frames = snd_pcm_writei(device->pcm, pending.data(), pending.size());
        if (frames == -EAGAIN || frames == -EINTR || frames == 0) {
            return;
        }
        if (frames == -EPIPE || frames == -ESTRPIPE) {
            if (recovered) {
                return;
            }
            recovered = true;
            if (frames == -EPIPE) {
                ++underruns;
                check_alsa(snd_pcm_prepare(device->pcm), "recover from underrun");
            } else {
                const auto resume = snd_pcm_resume(device->pcm);
                if (resume == -EAGAIN) {
                    return;
                }
                if (resume < 0) {
                    check_alsa(snd_pcm_prepare(device->pcm), "recover from suspend");
                }
            }
            continue;
        }
        check_alsa(static_cast<int>(frames), "write playback frames");
        for (const auto* sample = pending.data(); sample != pending.data() + frames; ++sample) {
            sample_hash = (sample_hash ^ *sample) * 16777619u;
        }
        accepted += frames;
        pending.erase(pending.begin(), pending.begin() + frames);
    }
}

void AudioOutput::finish()
{
    if (!device) {
        return;
    }
    const auto deadline = std::chrono::steady_clock::now() + finish_timeout;
    while (!pending.empty() && std::chrono::steady_clock::now() < deadline) {
        write_pending();
        if (!pending.empty()) {
            std::this_thread::sleep_for(wait_interval);
        }
    }
    dropped += pending.size();
    pending.clear();
    do {
        const auto result = snd_pcm_drain(device->pcm);
        if (result != -EAGAIN && result != -EINTR) {
            check_alsa(result, "drain playback");
            break;
        }
        std::this_thread::sleep_for(wait_interval);
    } while (std::chrono::steady_clock::now() < deadline);
    device.reset();
}

void AudioOutput::print_trace(std::ostream& output) const
{
    output << std::dec << "alsa_output=device=default format=U8 channels=1 rate=" << sample_rate
           << " submitted=" << submitted << " accepted=" << accepted
           << " sample_hash=" << std::hex << sample_hash << std::dec << " underruns=" << underruns
           << " dropped=" << dropped << '\n';
}
