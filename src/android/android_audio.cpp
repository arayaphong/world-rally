// Android implementation of AudioOutput with a low-latency AAudio stream.
#include "android_audio.h"
#include "audio_output.h"
#include "sound_queue.h"

#include <aaudio/AAudio.h>
#include <android/log.h>

#include <chrono>
#include <cstdio>
#include <ostream>

namespace {

constexpr auto retry_interval = std::chrono::seconds(1);

// Everything here runs on the game thread except the two callbacks.
struct Stream {
    using Clock = std::chrono::steady_clock;

    static Stream* current;

    SoundQueue queue;
    AAudioStream* stream = nullptr;
    unsigned rate = 0;
    Clock::time_point retry_at{};
    // Set before the stream starts, then used by the data callback.
    int channels = 0, burst = 0, device_underruns = 0;
    int earlier_underruns = 0; // in devices closed since
    double step = 0;
    std::atomic<bool> lost{false}; // set when headphones are unplugged or the route changes

    Stream() { current = this; }
    ~Stream()
    {
        close();
        current = nullptr;
    }

    // The game goes on in silence without a device, and asks again every second.
    bool ready()
    {
        if (stream && !lost) return true;
        const bool moved = stream != nullptr;
        close();
        const auto now = Clock::now();
        if (!rate || (!moved && now < retry_at)) return false;
        retry_at = now + retry_interval;
        return open();
    }

    bool open()
    {
        AAudioStreamBuilder* builder = nullptr;
        auto result = AAudio_createStreamBuilder(&builder);
        if (result != AAUDIO_OK) return failed("create", result);
        AAudioStreamBuilder_setPerformanceMode(builder, AAUDIO_PERFORMANCE_MODE_LOW_LATENCY);
        AAudioStreamBuilder_setSharingMode(builder, AAUDIO_SHARING_MODE_EXCLUSIVE); // or shared if that is all there is
        AAudioStreamBuilder_setUsage(builder, AAUDIO_USAGE_GAME);
        AAudioStreamBuilder_setFormat(builder, AAUDIO_FORMAT_PCM_FLOAT);
        AAudioStreamBuilder_setDataCallback(builder, fill, this);
        AAudioStreamBuilder_setErrorCallback(builder, disconnected, this);
        result = AAudioStreamBuilder_openStream(builder, &stream);
        AAudioStreamBuilder_delete(builder);
        if (result != AAUDIO_OK) {
            stream = nullptr;
            return failed("open", result);
        }
        queue.clear();
        lost = false;
        channels = AAudioStream_getChannelCount(stream);
        burst = AAudioStream_getFramesPerBurst(stream);
        step = double(rate) / AAudioStream_getSampleRate(stream);
        device_underruns = 0;
        AAudioStream_setBufferSizeInFrames(stream, burst * 2);
        result = AAudioStream_requestStart(stream);
        if (result != AAUDIO_OK) {
            close();
            return failed("start", result);
        }
        __android_log_print(ANDROID_LOG_INFO, "rally", "audio open: %d Hz, %d channels, burst %d, mode %d, sharing %d",
                            AAudioStream_getSampleRate(stream), channels, burst,
                            AAudioStream_getPerformanceMode(stream), AAudioStream_getSharingMode(stream));
        return true;
    }

    void close()
    {
        if (!stream) return;
        AAudioStream_requestStop(stream);
        __android_log_print(ANDROID_LOG_INFO, "rally", "audio close: %u underruns so far, %d in the device",
                            queue.underruns(), AAudioStream_getXRunCount(stream));
        earlier_underruns += std::max(0, AAudioStream_getXRunCount(stream));
        AAudioStream_close(stream);
        stream = nullptr;
    }

    static bool failed(const char* action, aaudio_result_t result)
    {
        __android_log_print(ANDROID_LOG_WARN, "rally", "audio %s: %s", action, AAudio_convertResultToText(result));
        return false;
    }

    static aaudio_data_callback_result_t fill(AAudioStream* stream, void* self, void* out, std::int32_t frames)
    {
        auto& device = *static_cast<Stream*>(self);
        device.queue.pull(static_cast<float*>(out), frames, device.channels, device.step);
        // Give the device one more burst when it could not wait for this callback.
        const int underruns = AAudioStream_getXRunCount(stream);
        if (underruns > device.device_underruns)
            AAudioStream_setBufferSizeInFrames(stream, AAudioStream_getBufferSizeInFrames(stream) + device.burst);
        device.device_underruns = underruns;
        return AAUDIO_CALLBACK_RESULT_CONTINUE;
    }
    // The stream must not be closed from here.
    static void disconnected(AAudioStream*, void* self, aaudio_result_t) { static_cast<Stream*>(self)->lost = true; }
};

Stream* Stream::current = nullptr;

} // namespace

struct AudioOutput::Device : Stream {};

AudioOutput::AudioOutput() : device(std::make_unique<Device>()) {}
AudioOutput::~AudioOutput() = default;

void AudioOutput::submit(unsigned rate, const std::uint8_t* samples, std::size_t count)
{
    if (!count) return;
    submitted += count;
    if (rate != device->rate) {
        device->close();
        device->rate = sample_rate = rate;
        device->retry_at = {};
        buffer_frames = rate / 10; // the mixer never keeps more than this ready
    }
    const auto fitted = device->ready() ? device->queue.push(samples, count) : 0;
    accepted += fitted;
    dropped += count - fitted;
}

long AudioOutput::queued()
{
    if (!device->ready()) return -1;
    underruns = device->queue.underruns();
    // Hold back one frame of a 60 Hz screen, so that the sound survives a dropped frame.
    return std::max(0l, device->queue.queued() - static_cast<long>(sample_rate / 60));
}

void AudioOutput::finish() { device->close(); }

void AudioOutput::print_trace(std::ostream& output) const
{
    output << "android_audio submitted=" << submitted << " accepted=" << accepted << " dropped=" << dropped
           << " underruns=" << underruns << '\n';
}

void suspend_audio()
{
    if (auto* stream = Stream::current) {
        stream->close();
        stream->retry_at = {};
    }
}

unsigned audio_underruns()
{
    const auto* device = Stream::current;
    if (!device) return 0;
    const int here = device->stream ? std::max(0, AAudioStream_getXRunCount(device->stream)) : 0;
    return device->queue.underruns() + device->earlier_underruns + here;
}

std::string describe_audio()
{
    const auto* device = Stream::current;
    if (!device || !device->stream) return "ไม่ได้เปิดอุปกรณ์เสียง\n";
    auto* stream = device->stream;
    const int rate = AAudioStream_getSampleRate(stream);
    char text[512];
    std::snprintf(text, sizeof text, "เสียง %d Hz %d ช่อง burst %d %s, %s\nคิวเกม %.1f ms คิวเครื่อง %.1f ms\n", rate,
                  device->channels, device->burst,
                  AAudioStream_getPerformanceMode(stream) == AAUDIO_PERFORMANCE_MODE_LOW_LATENCY ? "low latency" : "ปกติ",
                  AAudioStream_getSharingMode(stream) == AAUDIO_SHARING_MODE_EXCLUSIVE ? "exclusive" : "shared",
                  device->queue.queued() * 1000. / device->rate,
                  AAudioStream_getBufferSizeInFrames(stream) * 1000. / rate);
    return text;
}
