// Plays the real mixer through android_audio.cpp into a pretend AAudio device that runs on the clock.
#include "android_audio.h"
#include "audio_output.h"
#include "native_mixer.h"
#include "require.h"

#include <aaudio/AAudio.h>
#include <android/log.h>

#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <thread>
#include <unistd.h>
#include <vector>

using Clock = std::chrono::steady_clock;

struct AAudioStreamStruct {
    int rate, channels, burst;
    int buffer = 0;
    std::thread player, reporter;
    std::atomic<bool> stopping{false}, unplugged{false};
    std::atomic<int> xruns{0};
};

namespace {

struct Device {
    int rate = 48000, channels = 2, burst = 96;
    bool present = true;
    int opened = 0, open_now = 0;
    AAudioStream* stream = nullptr;
} device;
std::atomic<double> loudest{0};
AAudioStream_dataCallback play;
AAudioStream_errorCallback report;
void* user;

} // namespace

extern "C" {
int __android_log_print(int, const char*, const char* format, ...)
{
    va_list values;
    va_start(values, format);
    std::vprintf(format, values);
    va_end(values);
    return std::puts("");
}
aaudio_result_t AAudio_createStreamBuilder(AAudioStreamBuilder**) { return AAUDIO_OK; }
aaudio_result_t AAudioStreamBuilder_delete(AAudioStreamBuilder*) { return AAUDIO_OK; }
void AAudioStreamBuilder_setPerformanceMode(AAudioStreamBuilder*, aaudio_performance_mode_t) {}
void AAudioStreamBuilder_setSharingMode(AAudioStreamBuilder*, aaudio_sharing_mode_t) {}
void AAudioStreamBuilder_setUsage(AAudioStreamBuilder*, aaudio_usage_t) {}
void AAudioStreamBuilder_setFormat(AAudioStreamBuilder*, aaudio_format_t) {}
void AAudioStreamBuilder_setDataCallback(AAudioStreamBuilder*, AAudioStream_dataCallback call, void* data)
{
    play = call;
    user = data;
}
void AAudioStreamBuilder_setErrorCallback(AAudioStreamBuilder*, AAudioStream_errorCallback call, void*) { report = call; }
aaudio_result_t AAudioStreamBuilder_openStream(AAudioStreamBuilder*, AAudioStream** stream)
{
    if (!device.present) return AAUDIO_ERROR_UNAVAILABLE;
    ++device.opened;
    ++device.open_now;
    *stream = device.stream = new AAudioStreamStruct{device.rate, device.channels, device.burst};
    return AAUDIO_OK;
}
aaudio_result_t AAudioStream_requestStart(AAudioStream* s)
{
    s->player = std::thread([s] {
        std::vector<float> out(std::size_t(s->burst) * s->channels);
        auto next = Clock::now();
        while (!s->stopping && !s->unplugged) {
            play(s, user, out.data(), s->burst);
            for (const float level : out)
                if (std::abs(level) > loudest) loudest = std::abs(level);
            next += std::chrono::nanoseconds(1000000000ll * s->burst / s->rate);
            std::this_thread::sleep_until(next);
        }
        if (s->unplugged) s->reporter = std::thread([s] { report(s, user, AAUDIO_ERROR_DISCONNECTED); });
    });
    return AAUDIO_OK;
}
aaudio_result_t AAudioStream_requestStop(AAudioStream* s) { s->stopping = true; return AAUDIO_OK; }
aaudio_result_t AAudioStream_close(AAudioStream* s)
{
    s->stopping = true;
    if (s->player.joinable()) s->player.join();
    if (s->reporter.joinable()) s->reporter.join();
    --device.open_now;
    device.stream = nullptr;
    delete s;
    return AAUDIO_OK;
}
int32_t AAudioStream_getChannelCount(AAudioStream* s) { return s->channels; }
int32_t AAudioStream_getFramesPerBurst(AAudioStream* s) { return s->burst; }
int32_t AAudioStream_getSampleRate(AAudioStream* s) { return s->rate; }
int32_t AAudioStream_getXRunCount(AAudioStream* s) { return s->xruns; }
int32_t AAudioStream_getBufferSizeInFrames(AAudioStream* s) { return s->buffer; }
aaudio_result_t AAudioStream_setBufferSizeInFrames(AAudioStream* s, int32_t frames) { return s->buffer = frames; }
aaudio_performance_mode_t AAudioStream_getPerformanceMode(AAudioStream*) { return AAUDIO_PERFORMANCE_MODE_LOW_LATENCY; }
aaudio_sharing_mode_t AAudioStream_getSharingMode(AAudioStream*) { return AAUDIO_SHARING_MODE_EXCLUSIVE; }
const char* AAudio_convertResultToText(aaudio_result_t) { return "unavailable"; }
}

namespace {

struct Player {
    const FolderFiles files;
    NativeMixer mixer{files};
    AudioOutput output;
    int frame = 0;

    explicit Player(const std::filesystem::path& root) : files(root) { mixer.effect(33); }
    // One pump per frame of a 60 Hz screen.
    // Every late_every-th frame arrives one refresh late.
    void run(double seconds, int late_every = 0)
    {
        const auto end = Clock::now() + std::chrono::duration<double>(seconds);
        for (auto next = Clock::now(); next < end; std::this_thread::sleep_until(next)) {
            mixer.pump(output);
            next += std::chrono::microseconds(late_every && ++frame % late_every == 0 ? 33333 : 16667);
        }
    }
    double delay_ms() { return double(output.queued()) * 1000 / 22222; }
};

} // namespace

int main()
{
    const char* temporary = std::getenv("TMPDIR");
    const std::filesystem::path root = std::string(temporary ? temporary : "/tmp") + "/wrf-android-audio-" + std::to_string(::getpid());
    std::filesystem::create_directories(root / "assets/SFX");
    {
        const unsigned char header[] = {'R','I','F','F',40,0,0,0,'W','A','V','E','f','m','t',' ',16,0,0,0,1,0,1,0,
                                        0xce,0x56,0,0,0xce,0x56,0,0,1,0,8,0,'d','a','t','a',4,0,0,0,128,200,56,128};
        std::ofstream(root / "assets/SFX/menu_click.wav", std::ios::binary)
            .write(reinterpret_cast<const char*>(header), sizeof header);
    }
    for (const auto& [rate, channels, burst] : {std::array{48000, 2, 96}, std::array{44100, 1, 441}, std::array{48000, 2, 960}}) {
        device.rate = rate;
        device.channels = channels;
        device.burst = burst;
        loudest = 0;
        Player player(root);
        player.run(.8);
        const auto settled = player.output.underrun_count();
        player.run(1.2);
        std::printf("%d Hz, burst %d: %.1f ms queued, %u underruns\n", rate, burst, player.delay_ms(), player.output.underrun_count());
        require(loudest > .1, "the effect is heard");
        require(player.output.underrun_count() == settled, "no underruns once settled");
        require(player.delay_ms() < 60, "the sound stays close to the game");
    }
    require(device.open_now == 0, "closed at the end");
    device = {};
    {
        Player player(root);
        player.run(.3);
        player.run(1.5, 10);
        std::printf("dropped frames: %u underruns\n", player.output.underrun_count());
        require(player.output.underrun_count() == 0, "a dropped frame does not break the sound");
    }
    device = {};
    {
        Player player(root);
        player.run(.3);
        device.stream->unplugged = true;
        player.run(.3);
        require(device.opened == 2 && device.open_now == 1 && player.output.queued() >= 0, "moves to the next device");
        device.present = false;
        device.stream->unplugged = true;
        player.run(.3);
        require(device.open_now == 0 && player.output.queued() == -1, "goes on without a device");
        device.present = true;
        player.run(1.2);
        require(device.opened == 3 && player.output.queued() >= 0, "and finds the next one");
        suspend_audio();
        require(device.open_now == 0, "lets go of the device while away");
        require(describe_audio().find("Hz") == std::string::npos, "and says so");
        player.mixer.effect(33);
        loudest = 0;
        player.run(.3);
        require(device.opened == 4 && loudest > .1, "and plays again after");
        std::fputs(describe_audio().c_str(), stdout);
        require(describe_audio().find("48000 Hz") != std::string::npos, "describes the device");
        player.output.finish();
        require(device.open_now == 0, "finish");
    }
    suspend_audio(); // nothing left to suspend
    std::filesystem::remove_all(root);
}
