// Plays the real mixer into a pretend sound card that runs on the clock.
// The sound must stay close to the game whatever the card or the game does.
#include "require.h"
#include "audio_output.h"
#include "native_mixer.h"

#include <alsa/asoundlib.h>

#include <algorithm>
#include <cerrno>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <thread>
#include <unistd.h>

namespace {
using Clock = std::chrono::steady_clock;

struct Card {
    double speed = 1;     // Against the system clock.
    double bite = 0;      // Seconds of sound taken at once. Zero plays sample by sample.
    unsigned rate = 0;
    long size = 0, start = 0, held = 0;
    double owed = 0;
    bool running = false, dry = false;
    int underruns = 0;
    Clock::time_point last;

    void play()
    {
        const auto now = Clock::now();
        if (running) {
            owed += std::chrono::duration<double>(now - last).count() * rate * speed;
            const long unit = std::max(1l, long(bite * rate));
            while (owed >= unit && !dry) {
                owed -= unit;
                if (held < unit) dry = true, ++underruns;
                held = std::max(0l, held - unit);
            }
        }
        last = now;
    }
} card;
snd_pcm_t* const handle = reinterpret_cast<snd_pcm_t*>(&card);
}

extern "C" {
int snd_pcm_open(snd_pcm_t** pcm, const char*, snd_pcm_stream_t, int) { *pcm = handle; return 0; }
int snd_pcm_set_params(snd_pcm_t*, snd_pcm_format_t, snd_pcm_access_t, unsigned, unsigned rate, int, unsigned latency)
{
    card.rate = rate;
    card.size = long(rate) * latency / 1000000;
    return 0;
}
int snd_pcm_get_params(snd_pcm_t*, snd_pcm_uframes_t* buffer, snd_pcm_uframes_t* period)
{
    *buffer = card.size;
    *period = card.size / 4;
    return 0;
}
int snd_pcm_sw_params_malloc(snd_pcm_sw_params_t** p) { *p = static_cast<snd_pcm_sw_params_t*>(std::malloc(1)); return 0; }
void snd_pcm_sw_params_free(snd_pcm_sw_params_t* p) { std::free(p); }
int snd_pcm_sw_params_current(snd_pcm_t*, snd_pcm_sw_params_t*) { return 0; }
int snd_pcm_sw_params_set_start_threshold(snd_pcm_t*, snd_pcm_sw_params_t*, snd_pcm_uframes_t n) { card.start = n; return 0; }
int snd_pcm_sw_params(snd_pcm_t*, snd_pcm_sw_params_t*) { return 0; }
int snd_pcm_prepare(snd_pcm_t*) { card.running = card.dry = false; card.held = 0; card.owed = 0; return 0; }
int snd_pcm_resume(snd_pcm_t*) { return 0; }
snd_pcm_state_t snd_pcm_state(snd_pcm_t*)
{
    return card.dry ? SND_PCM_STATE_XRUN : card.running ? SND_PCM_STATE_RUNNING : SND_PCM_STATE_PREPARED;
}
int snd_pcm_delay(snd_pcm_t*, snd_pcm_sframes_t* n) { card.play(); *n = card.held; return card.dry ? -EPIPE : 0; }
snd_pcm_sframes_t snd_pcm_avail(snd_pcm_t*) { card.play(); return card.dry ? -EPIPE : card.size - card.held; }
snd_pcm_sframes_t snd_pcm_writei(snd_pcm_t*, const void*, snd_pcm_uframes_t count)
{
    card.play();
    if (card.dry) return -EPIPE;
    const long n = std::min(long(count), card.size - card.held);
    if (n <= 0) return -EAGAIN;
    card.held += n;
    if (card.held >= card.start) card.running = true;
    return n;
}
int snd_pcm_drain(snd_pcm_t*) { return 0; }
int snd_pcm_close(snd_pcm_t*) { return 0; }
const char* snd_strerror(int) { return "pretend card"; }
}

namespace {
constexpr unsigned rate = 22222;

struct Result { double delay_ms; int underruns, late_underruns; };

// delay_ms is the sound mixed but not yet played at the end of the run.
Result play(const std::filesystem::path& root, double speed, double bite, int stall_ms, double seconds)
{
    card = {};
    card.speed = speed;
    card.bite = bite;
    setenv("WRF_AUDIO_DEVICE", "pretend", 1);
    setenv("WRF_NATIVE_PCM_CAPTURE", (root / "out.u8").c_str(), 1);
    const FolderFiles files(root);
    NativeMixer mixer(files);
    AudioOutput output;
    mixer.effect(33);
    const auto begin = Clock::now();
    const auto end = begin + std::chrono::duration<double>(seconds);
    auto next = begin;
    int half_way = 0;
    while (next < end) {
        mixer.pump(output);
        if (next - begin < (end - begin) / 2) half_way = card.underruns;
        if (stall_ms && next - begin > (end - begin) / 3) {
            std::this_thread::sleep_for(std::chrono::milliseconds(stall_ms));
            stall_ms = 0;
        }
        next = std::max(next + std::chrono::nanoseconds(1000000000 / 70), Clock::now());
        std::this_thread::sleep_until(next);
    }
    mixer.pump(output);
    return {double(output.queued()) * 1000 / rate, card.underruns, card.underruns - half_way};
}
}

int main()
{
    const auto root = std::filesystem::temp_directory_path() / ("wrf-audio-queue-" + std::to_string(::getpid()));
    std::filesystem::create_directories(root / "assets/SFX");
    {
        const unsigned char header[] = {'R','I','F','F',40,0,0,0,'W','A','V','E','f','m','t',' ',16,0,0,0,1,0,1,0,
                                        0xce,0x56,0,0,0xce,0x56,0,0,1,0,8,0,'d','a','t','a',4,0,0,0,128,200,56,128};
        std::ofstream(root / "assets/SFX/menu_click.wav", std::ios::binary)
            .write(reinterpret_cast<const char*>(header), sizeof header);
    }
    const auto check = [&](const char* name, double speed, double bite, int stall, double seconds) {
        const auto r = play(root, speed, bite, stall, seconds);
        std::printf("%-22s delay %5.1f ms, %d underruns\n", name, r.delay_ms, r.underruns);
        require(r.delay_ms < 45, std::string(name) + ": the sound falls behind");
        require(r.late_underruns == 0, std::string(name) + ": the sound keeps breaking up");
    };
    check("steady", 1, 0, 0, 1);
    check("game stalls 200 ms", 1, 0, 200, 1.5);
    check("card runs slow", .96, 0, 0, 2);
    check("card runs fast", 1.04, 0, 0, 2);
    check("card takes 30 ms bites", 1, .030, 0, 2);
    std::filesystem::remove_all(root);
}
