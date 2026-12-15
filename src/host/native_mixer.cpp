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

NativeMixer::~NativeMixer()
{
    close_ogg();
}

void NativeMixer::close_ogg()
{
    if (ogg_open) {
        ov_clear(&ogg);
        ogg_open = false;
    }
}

void NativeMixer::open_ogg(unsigned number)
{
    const auto file = std::string("TRACK") + char('0' + number / 10) + char('0' + number % 10) + ".ogg";
    const auto path = root / "assets/MUSIC" / file;
    if (ov_fopen(path.c_str(), &ogg) != 0) throw std::runtime_error("cannot open " + path.string());
    ogg_open = true;
    vorbis_info* info = ov_info(&ogg, -1);
    if (!info || info->channels != 2 || info->rate != 44100) {
        close_ogg();
        throw std::runtime_error("expected 44100 Hz stereo Ogg Vorbis in " + file);
    }
    const ogg_int64_t total = ov_pcm_total(&ogg, -1);
    const ogg_int64_t trim = number == 19 ? 0 : 88200;
    if (total <= trim) {
        close_ogg();
        throw std::runtime_error("Ogg Vorbis track too short in " + file);
    }
    remaining_frames = static_cast<std::uint64_t>(total - trim);
    trace_asset(path);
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
    close_ogg();
    remaining_frames = wave_phase = block_offset = block_end = 0;
    motor = {};
    effect_voice = {};
    if (number) open_ogg(number);
    current_track = number;
    start_clock();
    if (std::getenv("WRF_TRACE"))
        std::cout << std::dec << "native_track=" << number << " sample=" << total_samples << std::endl;
}

void NativeMixer::load_sample(unsigned slot, const char* filename)
{
    if (!samples[slot].bytes.empty()) return;
    const auto path = root / "assets/SFX" / filename;
    std::ifstream wav(path, std::ios::binary | std::ios::ate);
    if (!wav) throw std::runtime_error("cannot open " + path.string());
    const auto file_size = wav.tellg();
    wav.seekg(0);
    std::uint8_t header[16];
    read_exact(wav, header, 12);
    const auto size = le32(header + 4);
    if (std::memcmp(header, "RIFF", 4) || std::memcmp(header + 8, "WAVE", 4) ||
        size < 4 || std::uint64_t(size) + 8 > static_cast<std::uint64_t>(file_size))
        throw std::runtime_error("invalid RIFF header in " + std::string(filename));
    bool pcm = false, has_loop = false;
    std::size_t loop_start = 0, loop_end = 0;
    std::vector<std::int8_t> bytes;
    std::uint64_t left = size - 4;
    while (left >= 8) {
        read_exact(wav, header, 8);
        const auto length = le32(header + 4);
        const auto padded = std::uint64_t(length) + (length & 1);
        if (padded > left - 8) break;
        left -= 8 + padded;
        if (!std::memcmp(header, "fmt ", 4) && length >= 16) {
            read_exact(wav, header, 16);
            pcm = le16(header) == 1 && le16(header + 2) == 1 &&
                  le16(header + 12) == 1 && le16(header + 14) == 8;
            wav.seekg(padded - 16, std::ios::cur);
        } else if (!std::memcmp(header, "data", 4)) {
            if (length > 0) {
                std::vector<std::uint8_t> raw(length);
                read_exact(wav, raw.data(), length);
                bytes.resize(length);
                for (std::size_t i = 0; i < length; ++i)
                    bytes[i] = static_cast<std::int8_t>(static_cast<int>(raw[i]) - 128);
            }
            if (length & 1) wav.seekg(1, std::ios::cur);
        } else if (!std::memcmp(header, "smpl", 4) && length >= 60) {
            std::uint8_t smpl[60];
            read_exact(wav, smpl, 60);
            if (le32(smpl + 28) >= 1) {
                has_loop = true;
                loop_start = le32(smpl + 44);
                loop_end = std::size_t(le32(smpl + 48)) + 1;
            }
            wav.seekg(padded - 60, std::ios::cur);
        } else {
            wav.seekg(padded, std::ios::cur);
        }
    }
    if (!pcm || bytes.empty())
        throw std::runtime_error("missing 8-bit mono PCM in " + std::string(filename));
    if (has_loop && (loop_start >= loop_end || loop_end > bytes.size()))
        throw std::runtime_error("invalid WAV loop bounds in " + std::string(filename));
    samples[slot] = {std::move(bytes), has_loop ? loop_start : 0, has_loop ? loop_end : 0, 64};
    trace_asset(path);
}

void NativeMixer::engine(unsigned speed, bool throttle)
{
    load_sample(2, "engine.wav");
    motor.sample = &samples[2];
    motor.gain = throttle ? 92 : 62;
    motor.hz = 8250 + std::min(240u, speed) * 35 + (throttle ? 1800 : 0);
}

void NativeMixer::effect(unsigned instrument)
{
    unsigned slot = instrument;
    const char* filename = nullptr;
    switch (instrument) {
    case 33: filename = "menu_click.wav"; break;
    case 34: filename = "menu_select.wav"; break;
    case 3:  slot = 35; filename = "select_appear.wav"; break;
    case 4:  slot = 36; filename = "select_whoosh.wav"; break;
    case 5:  slot = 37; filename = "select_move.wav"; break;
    case 6:  slot = 38; filename = "select_confirm.wav"; break;
    case 7:  slot = 39; filename = "select_bounce.wav"; break;
    case 1:  filename = "engine_startup.wav"; break;
    case WRF_ROAD_CAR_IMPACT: filename = "car_impact.wav"; break;
    case 30: filename = "countdown_red.wav"; break;
    case 31: filename = "countdown_green.wav"; break;
    default: throw std::runtime_error("unknown road sound effect");
    }
    load_sample(slot, filename);
    start_clock();
    const bool selection = instrument >= 3 && instrument <= 7;
    const bool menu = instrument == 33 || instrument == 34 || selection;
    const bool car_impact = instrument == WRF_ROAD_CAR_IMPACT;
    const auto& s = samples[slot];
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

void NativeMixer::refill_music()
{
    const std::size_t want = std::min<std::size_t>(remaining_frames, block.size() / 4) * 4;
    std::size_t got = 0;
    while (got < want) {
        int section = 0;
        const long n = ov_read(&ogg, reinterpret_cast<char*>(block.data() + got),
                               static_cast<int>(want - got), 0, 2, 1, &section);
        if (n == OV_HOLE) continue;
        if (n <= 0) throw std::runtime_error("unexpected end of Ogg Vorbis stream");
        got += static_cast<std::size_t>(n);
    }
    block_end = want;
    block_offset = 0;
}

int NativeMixer::next_music()
{
    int value = 0;
    if (remaining_frames) {
        if (block_offset == block_end) refill_music();
        const auto* p = block.data() + block_offset;
        const int sum = static_cast<std::int16_t>(le16(p)) + static_cast<std::int16_t>(le16(p + 2));
        value = (sum * static_cast<int>(volume) / 1024) >> 8;
        wave_phase += 44100;
        while (wave_phase >= rate && remaining_frames) {
            wave_phase -= rate;
            --remaining_frames;
            block_offset += 4;
            if (block_offset == block_end && remaining_frames) refill_music();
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
