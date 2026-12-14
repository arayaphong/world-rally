#include "native_mixer.h"
#include "module_abi.h"
#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <stdexcept>

namespace {
unsigned le16(const std::uint8_t* p) { return p[0] | (p[1] << 8); }
std::uint32_t le32(const std::uint8_t* p) { return le16(p) | (std::uint32_t(le16(p + 2)) << 16); }
unsigned be16(const std::uint8_t* p) { return (p[0] << 8) | p[1]; }

void read_exact(std::ifstream& input, void* target, std::size_t count)
{
    if (!input.read(static_cast<char*>(target), count)) throw std::runtime_error("short audio resource");
}

void trace_asset(const std::filesystem::path& path)
{
    if (std::getenv("WRF_TRACE")) std::cout << std::dec << "native_audio_asset=" << path.string() << std::endl;
}
} // namespace

NativeMixer::NativeMixer(const std::filesystem::path& root) : root(root)
{
    if (const char* path = std::getenv("WRF_NATIVE_PCM_CAPTURE")) {
        capture.open(path, std::ios::binary);
        if (!capture) throw std::runtime_error("cannot create native PCM capture");
        capture.exceptions(std::ios::badbit | std::ios::failbit);
    }
}

void NativeMixer::open_wav(unsigned number)
{
    auto file = std::string("TRACK") + char('0' + number / 10) + char('0' + number % 10) + ".WAV";
    const auto path = root / "assets/MUSIC" / file;
    wav.open(path, std::ios::binary | std::ios::ate);
    if (!wav) throw std::runtime_error("cannot open " + path.string());
    auto file_size = wav.tellg();
    wav.seekg(0);
    std::uint8_t header[16];
    read_exact(wav, header, 12);
    const auto size = le32(header + 4);
    if (std::memcmp(header, "RIFF", 4) || std::memcmp(header + 8, "WAVE", 4) ||
        size < 4 || std::uint64_t(size) + 8 > static_cast<std::uint64_t>(file_size))
        throw std::runtime_error("invalid RIFF header in " + file);
    bool pcm = false;
    std::uint64_t left = size - 4;
    while (left >= 8) {
        read_exact(wav, header, 8);
        const auto length = le32(header + 4);
        const auto padded = std::uint64_t(length) + (length & 1);
        if (padded > left - 8) break;
        left -= 8 + padded;
        if (!std::memcmp(header, "fmt ", 4) && length >= 16) {
            read_exact(wav, header, 16);
            pcm = le16(header) == 1 && le16(header + 2) == 2 && le32(header + 4) == 44100 &&
                  le16(header + 12) == 4 && le16(header + 14) == 16;
            wav.seekg(padded - 16, std::ios::cur);
        } else if (!std::memcmp(header, "data", 4) && pcm && !(length & 3)) {
            unsigned trim = number == 19 ? 0 : 88200;
            if (length / 4 <= trim) break;
            remaining_frames = length / 4 - trim;
            trace_asset(path);
            return;
        } else wav.seekg(padded, std::ios::cur);
    }
    throw std::runtime_error("missing stereo 44100 Hz PCM16 in " + file);
}

void NativeMixer::start_clock()
{
    if (epoch == Clock::time_point{}) epoch = Clock::now();
}

void NativeMixer::track(unsigned number, unsigned gain)
{
    if ((number && (number < 2 || number > 19)) || gain > 255)
        throw std::runtime_error("invalid CD track or volume");
    volume = gain;
    if (number == current_track) return;
    wav = {};
    remaining_frames = wave_phase = block_offset = block_end = 0;
    motor = {};
    effect_voice = {};
    if (number) open_wav(number);
    current_track = number;
    start_clock();
    if (std::getenv("WRF_TRACE"))
        std::cout << std::dec << "native_track=" << number << " sample=" << total_samples << std::endl;
}

void NativeMixer::load_instruments(bool menu)
{
    if (!samples[menu ? 33 : 2].bytes.empty()) return;
    const auto path = root / "assets/SPL" / (menu ? "EXTRA.MOD" : "ENGLAND.MOD");
    std::ifstream mod(path, std::ios::binary | std::ios::ate);
    if (!mod) throw std::runtime_error("cannot open " + path.string());
    auto size = mod.tellg();
    mod.seekg(0);
    std::uint8_t h[1084];
    read_exact(mod, h, sizeof h);
    if (std::memcmp(h + 1080, "M.K.", 4) || !h[950] || h[950] > 128)
        throw std::runtime_error("invalid order table in " + path.string());
    unsigned patterns = 1 + *std::max_element(h + 952, h + 952 + h[950]);
    mod.seekg(1084 + 1024 * patterns);
    for (unsigned n = 1; n <= 31; ++n) {
        const auto* desc = h + 20 + (n - 1) * 30;
        unsigned length = be16(desc + 22) * 2;
        if (mod.tellg() + std::streamoff(length) > size) throw std::runtime_error("truncated MOD sample");
        if (n < 3 || (menu && n <= 7) || (!menu && (n >= 30 || n == WRF_ROAD_CAR_IMPACT))) {
            auto& s = samples[menu ? n + 32 : n];
            s.volume = desc[25];
            s.bytes.resize(length);
            read_exact(mod, s.bytes.data(), length);
            if (be16(desc + 28) > 1) {
                s.repeat = be16(desc + 26) * 2;
                s.end = s.repeat + be16(desc + 28) * 2;
                if (s.end > length) throw std::runtime_error("invalid MOD loop bounds");
            }
        } else mod.seekg(length, std::ios::cur);
    }
    trace_asset(path);
}

void NativeMixer::engine(unsigned speed, bool throttle)
{
    load_instruments(false);
    motor.sample = &samples[2];
    motor.gain = throttle ? 92 : 62;
    motor.hz = 8250 + std::min(240u, speed) * 35 + (throttle ? 1800 : 0);
}

void NativeMixer::effect(unsigned instrument)
{
    const bool selection = instrument >= 3 && instrument <= 7;
    const bool menu = instrument == 33 || instrument == 34 || selection;
    const bool car_impact = instrument == WRF_ROAD_CAR_IMPACT;
    if (!menu && !car_impact && instrument != 1 && instrument != 30 && instrument != 31)
        throw std::runtime_error("unknown road sound effect");
    load_instruments(menu);
    start_clock();
    const auto& s = samples[selection ? 32 + instrument : instrument];
    unsigned hz = menu ? 10432u : 8363u;
    if (selection) hz = 0x372c00u / (instrument == 7 ? 0x1acu : 0x154u);
    unsigned gain = menu ? s.volume * 2 : 96u;
    if (car_impact) {
        hz = 0x372c00u / 0x1acu;
        gain = 0x20u * 2;
        if (std::getenv("WRF_TRACE"))
            std::cout << std::dec << "native_effect=" << instrument << " sample=" << total_samples << std::endl;
    }
    effect_voice = {&s, 0, hz, gain};
}

int NativeMixer::Voice::next()
{
    if (!sample) return 0;
    if (sample->end && phase >= sample->end * rate) {
        const auto loop = (sample->end - sample->repeat) * rate;
        phase = sample->repeat * rate + (phase - sample->end * rate) % loop;
    }
    if (phase / rate >= sample->bytes.size()) {
        sample = nullptr;
        return 0;
    }
    int value = sample->bytes[phase / rate] * static_cast<int>(gain) / 256;
    phase += hz;
    return value;
}

int NativeMixer::next_music()
{
    int value = 0;
    if (remaining_frames) {
        if (block_offset == block_end) {
            block_end = std::min<std::size_t>(remaining_frames, block.size() / 4) * 4;
            read_exact(wav, block.data(), block_end);
            block_offset = 0;
        }
        const auto* p = block.data() + block_offset;
        const int sum = static_cast<std::int16_t>(le16(p)) + static_cast<std::int16_t>(le16(p + 2));
        value = (sum * static_cast<int>(volume) / 1024) >> 8;
        wave_phase += 44100;
        while (wave_phase >= rate && remaining_frames) {
            wave_phase -= rate;
            --remaining_frames;
            block_offset += 4;
            if (block_offset == block_end && remaining_frames) {
                block_end = std::min<std::size_t>(remaining_frames, block.size() / 4) * 4;
                read_exact(wav, block.data(), block_end);
                block_offset = 0;
            }
        }
    }
    return value;
}

void NativeMixer::pump(AudioOutput& output)
{
    if (epoch == Clock::time_point{}) return;
    const auto elapsed = std::chrono::duration_cast<std::chrono::microseconds>(Clock::now() - epoch).count();
    // Keep one 70 Hz game tick available across scene loads and silent menus.
    auto target = static_cast<std::uint64_t>(elapsed) * rate / 1000000 + rate / 70;
    if (target > produced_since_start + rate / 4) {
        // A suspended desktop resumes at the current game state.
        epoch = Clock::now();
        produced_since_start = 0;
        target = rate / 70;
    }
    std::uint8_t pcm[1024];
    while (produced_since_start < target) {
        const auto count = std::min<std::uint64_t>(sizeof pcm, target - produced_since_start);
        for (unsigned i = 0; i < count; ++i)
            pcm[i] = std::clamp(128 + next_music() + motor.next() + effect_voice.next(), 0, 255);
        if (capture.is_open()) capture.write(reinterpret_cast<char*>(pcm), count);
        output.submit(rate, pcm, count);
        produced_since_start += count;
        total_samples += count;
    }
}
