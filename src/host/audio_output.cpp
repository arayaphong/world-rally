#include "audio_output.h"

#include <alsa/asoundlib.h>

#include <algorithm>
#include <chrono>
#include <cstdlib>
#include <iomanip>
#include <ostream>
#include <stdexcept>
#include <string>
#include <thread>

namespace {

constexpr unsigned device_latency_us = 40'000;
constexpr auto finish_timeout = std::chrono::milliseconds(400);
constexpr auto wait_interval = std::chrono::milliseconds(5);

std::string selected_audio_device()
{
    if (const char* dev = std::getenv("WRF_AUDIO_DEVICE"); dev && *dev) {
        return dev;
    }
    if (const char* headless = std::getenv("WRF_HEADLESS");
        headless && *headless && std::string(headless) != "0") {
        return "null";
    }
    return "default";
}

bool is_silent_device(const std::string& name)
{
    return name == "null" || name == "none" || name == "silent";
}

void check_alsa(int result, const char* action)
{
    if (result < 0) {
        throw std::runtime_error(std::string("ALSA ") + action + ": " + snd_strerror(result));
    }
}

} // namespace

struct AudioOutput::Device {
    snd_pcm_t* pcm = nullptr;
    bool silent = false;
    unsigned long buffer_frames = 0;
    unsigned long period_frames = 0;
    unsigned long start_threshold = 0;

    Device(unsigned rate, const std::string& name)
    {
        if (is_silent_device(name)) {
            silent = true;
            buffer_frames = std::max<unsigned long>(1, rate * 40 / 1000);
            period_frames = std::max<unsigned long>(1, buffer_frames / 4);
            start_threshold = std::min(buffer_frames, period_frames * 2);
            return;
        }
        check_alsa(snd_pcm_open(&pcm, name.c_str(), SND_PCM_STREAM_PLAYBACK, SND_PCM_NONBLOCK),
                   "open playback device");
        const auto params = snd_pcm_set_params(pcm, SND_PCM_FORMAT_U8, SND_PCM_ACCESS_RW_INTERLEAVED,
                                               1, rate, 1, device_latency_us);
        if (params < 0) {
            snd_pcm_close(pcm);
            check_alsa(params, "set mono U8 playback parameters");
        }
        snd_pcm_uframes_t buf = 0, per = 0;
        const auto get_rc = snd_pcm_get_params(pcm, &buf, &per);
        if (get_rc < 0) {
            snd_pcm_close(pcm);
            check_alsa(get_rc, "query playback parameters");
        }
        buffer_frames = buf;
        period_frames = per;
        start_threshold = std::min<unsigned long>(buf, per * 2);

        snd_pcm_sw_params_t* sw = nullptr;
        const auto sw_alloc = snd_pcm_sw_params_malloc(&sw);
        if (sw_alloc < 0) {
            snd_pcm_close(pcm);
            check_alsa(sw_alloc, "allocate software parameters");
        }
        int sw_rc = snd_pcm_sw_params_current(pcm, sw);
        if (sw_rc >= 0) sw_rc = snd_pcm_sw_params_set_start_threshold(pcm, sw, start_threshold);
        if (sw_rc >= 0) sw_rc = snd_pcm_sw_params(pcm, sw);
        snd_pcm_sw_params_free(sw);
        if (sw_rc < 0) {
            snd_pcm_close(pcm);
            check_alsa(sw_rc, "set playback start threshold");
        }
    }

    ~Device()
    {
        if (pcm) {
            snd_pcm_close(pcm);
        }
    }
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
        device_name = selected_audio_device();
        device = std::make_unique<Device>(rate, device_name);
        sample_rate = rate;
        buffer_frames = device->buffer_frames;
        period_frames = device->period_frames;
        start_threshold = device->start_threshold;
    }

    // Keep a quarter-second backlog at most if the device or guest falls behind.
    write_pending();
    const auto queued = std::min(count, std::size_t{rate / 4} - pending.size());
    pending.insert(pending.end(), samples, samples + queued);
    submitted += count;
    dropped += count - queued;
    write_pending();
}

long AudioOutput::queued()
{
    if (!device || device->silent) return -1;
    write_pending();
    // Count the buffer itself. snd_pcm_delay may add a sound server's own latency,
    // which cannot be reduced by writing less. An error means that the buffer ran dry.
    const auto free_frames = snd_pcm_avail(device->pcm);
    const long held = free_frames < 0 ? 0 : std::max(0l, static_cast<long>(buffer_frames) - static_cast<long>(free_frames));
    return static_cast<long>(pending.size()) + held;
}

void AudioOutput::write_pending()
{
    if (device && device->silent) {
        for (const auto sample : pending) {
            sample_hash = (sample_hash ^ sample) * 16777619u;
        }
        accepted += pending.size();
        pending.clear();
        return;
    }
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
        if (snd_pcm_state(device->pcm) == SND_PCM_STATE_RUNNING) {
            snd_pcm_sframes_t delay = 0;
            if (snd_pcm_delay(device->pcm, &delay) == 0 && delay >= 0) {
                delay_sum += static_cast<std::uint64_t>(delay);
                ++delay_samples;
            }
        }
    }
}

void AudioOutput::finish()
{
    if (!device) {
        return;
    }
    if (device->silent) {
        write_pending();
        device.reset();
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
    const double avg_delay_ms = (delay_samples && sample_rate)
        ? (static_cast<double>(delay_sum) * 1000.0 /
           (static_cast<double>(delay_samples) * static_cast<double>(sample_rate)))
        : 0.0;
    output << std::dec << "alsa_output=device=" << device_name << " format=U8 channels=1 rate=" << sample_rate
           << " submitted=" << submitted << " accepted=" << accepted
           << " sample_hash=" << std::hex << sample_hash << std::dec << " underruns=" << underruns
           << " dropped=" << dropped << '\n'
           << "alsa_latency=buffer_frames=" << buffer_frames
           << " period_frames=" << period_frames
           << " start_threshold=" << start_threshold
           << " avg_delay_ms=" << std::fixed << std::setprecision(2) << avg_delay_ms << '\n';
}
