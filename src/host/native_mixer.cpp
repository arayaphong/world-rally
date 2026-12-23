#include "native_mixer.h"
#include "module_abi.h"
#include <algorithm>
#include <cerrno>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <stdexcept>

namespace {
unsigned le16(const std::uint8_t* p) { return p[0] | (p[1] << 8); }
std::uint32_t le32(const std::uint8_t* p) { return le16(p) | (std::uint32_t(le16(p + 2)) << 16); }

struct Bytes {
    std::vector<std::uint8_t> data;
    std::size_t at = 0;

    const std::uint8_t* take(std::size_t count)
    {
        if (at > data.size() || count > data.size() - at) throw std::runtime_error("short audio resource");
        at += count;
        return data.data() + at - count;
    }
};

struct RoadSfxSpec {
    unsigned id;
    const char* filename;
    unsigned hz;
    unsigned gain;
};

constexpr RoadSfxSpec kRoadSfxSpecs[] = {
    {WRF_ROAD_CAR_IMPACT,     "car_impact.wav",     0x372c00u / 0x1acu, 0x20u * 2},
    {WRF_ROAD_LAP_BEEP,       "lap_beep.wav",       0x372c00u / 0x1acu, 0x1cu * 2},
    {WRF_ROAD_LONG_FALL,      "long_fall.wav",      0x372c00u / 0x1acu, 0x1cu * 2},
    {WRF_ROAD_HIT_WALL,       "hit_wall.wav",       0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_JUMP_UP,        "jump_up.wav",        0x372c00u / 0x1acu, 0x1cu * 2},
    {WRF_ROAD_LANDING,        "landing.wav",        0x372c00u / 0x148u, 0x24u * 2},
    {WRF_ROAD_SKID_TURN,      "skid_turn.wav",      0x372c00u / 0x12cu, 0x30u * 2},
    {WRF_ROAD_SKID_BRAKE,     "skid_brake.wav",     0x372c00u / 0x118u, 0x30u * 2},
    {WRF_ROAD_AI_WEAPON,      "ai_weapon.wav",      0x372c00u / 0x1acu, 0x20u * 2},
    {WRF_ROAD_CRASH_ROCK,     "crash_rock.wav",     0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_CRASH_WOOD,     "crash_wood.wav",     0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_CRASH_TREE,     "crash_tree.wav",     0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_CRASH_POLE,     "crash_pole.wav",     0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_CRASH_BUSH,     "crash_bush.wav",     0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_CRASH_IRON,     "crash_iron.wav",     0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_CRASH_SPECIAL,  "crash_special.wav",  0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_USE_WEAPON,     "use_weapon.wav",     0x372c00u / 0x116u, 0x37u * 2},
    {WRF_ROAD_HIT_CRATE,      "hit_crate.wav",      0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_BOMB_EXPLODE,   "bomb_explode.wav",   0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_REVERSE_HIT,    "reverse_hit.wav",    0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_COLLECT_WEAPON, "collect_weapon.wav", 0x372c00u / 0x168u, 0x20u * 2},
    {WRF_ROAD_FINISH_BOO,     "finish_boo.wav",     0x372c00u / 0x15eu, 0x2cu * 2},
    {WRF_ROAD_FINISH_CHEER,   "finish_cheer.wav",   0x372c00u / 0x15eu, 0x2cu * 2},
};

const RoadSfxSpec* find_road_sfx(unsigned instrument)
{
    for (const auto& spec : kRoadSfxSpecs) {
        if (spec.id == instrument) return &spec;
    }
    return nullptr;
}

void trace_asset(const std::string& name)
{
    if (std::getenv("WRF_TRACE")) std::cout << std::dec << "native_audio_asset=" << name << std::endl;
}

std::string track_path(unsigned number)
{
    return std::string("assets/MUSIC/TRACK") + char('0' + number / 10) + char('0' + number % 10) + ".ogg";
}
} // namespace

NativeMixer::NativeMixer(const GameFiles& files) : files(files)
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
    ogg_file.reset();
}

void NativeMixer::track_ready(unsigned number)
{
    if (!awaiting_track || number != current_track) return;
    awaiting_track = false;
    open_ogg(number);
}

void NativeMixer::open_ogg(unsigned number)
{
    const auto file = track_path(number);
    ogg_file = files.open(file);
    ogg_position = 0;
    // The decoder is C code, so read errors return to it as errno instead of an exception.
    ov_callbacks callbacks{};
    callbacks.read_func = [](void* out, std::size_t size, std::size_t count, void* self) -> std::size_t {
        auto& mixer = *static_cast<NativeMixer*>(self);
        const auto left = static_cast<std::uint64_t>(mixer.ogg_file->size() - mixer.ogg_position);
        const auto bytes = static_cast<std::size_t>(std::min<std::uint64_t>(size * count, left));
        try {
            mixer.ogg_file->read(mixer.ogg_position, out, bytes);
        } catch (const std::exception&) {
            errno = EIO;
            return 0;
        }
        errno = 0;
        mixer.ogg_position += bytes;
        return bytes / size;
    };
    callbacks.seek_func = [](void* self, ogg_int64_t offset, int whence) {
        auto& mixer = *static_cast<NativeMixer*>(self);
        const auto size = static_cast<ogg_int64_t>(mixer.ogg_file->size());
        const auto target = offset + (whence == SEEK_CUR ? mixer.ogg_position : whence == SEEK_END ? size : 0);
        if (target < 0 || target > size) return -1;
        mixer.ogg_position = target;
        return 0;
    };
    callbacks.tell_func = [](void* self) { return static_cast<long>(static_cast<NativeMixer*>(self)->ogg_position); };
    if (!ogg_file || ov_open_callbacks(this, &ogg, nullptr, 0, callbacks) != 0)
        throw std::runtime_error("cannot open " + files.name(file));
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
    trace_asset(files.name(file));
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
    if (number == current_track) {
        // Silence also ends the looping voices when no music was playing.
        if (!number) motor = skid_voice = {};
        return;
    }
    close_ogg();
    remaining_frames = wave_phase = block_offset = block_end = 0;
    motor = {};
    skid_voice = {};
    effect_voices = {};
    awaiting_track = number && track_loader && !files.open(track_path(number));
    if (number && !awaiting_track) open_ogg(number);
    current_track = number;
    if (awaiting_track) track_loader(number);
    start_clock();
    if (std::getenv("WRF_TRACE"))
        std::cout << std::dec << "native_track=" << number << " sample=" << total_samples << std::endl;
}

void NativeMixer::load_sample(unsigned slot, const char* filename)
{
    if (!samples[slot].bytes.empty()) return;
    const auto path = std::string("assets/SFX/") + filename;
    const auto file = files.open(path);
    if (!file) throw std::runtime_error("cannot open " + files.name(path));
    Bytes wav{std::vector<std::uint8_t>(static_cast<std::size_t>(file->size()))};
    file->read(0, wav.data.data(), wav.data.size());
    const auto* header = wav.take(12);
    const auto size = le32(header + 4);
    if (std::memcmp(header, "RIFF", 4) || std::memcmp(header + 8, "WAVE", 4) ||
        size < 4 || std::uint64_t(size) + 8 > wav.data.size())
        throw std::runtime_error("invalid RIFF header in " + std::string(filename));
    bool pcm = false, has_loop = false;
    std::size_t loop_start = 0, loop_end = 0;
    std::vector<std::int8_t> bytes;
    std::uint64_t left = size - 4;
    while (left >= 8) {
        header = wav.take(8);
        const auto length = le32(header + 4);
        const auto padded = std::uint64_t(length) + (length & 1);
        if (padded > left - 8) break;
        left -= 8 + padded;
        if (!std::memcmp(header, "fmt ", 4) && length >= 16) {
            const auto* format = wav.take(padded);
            pcm = le16(format) == 1 && le16(format + 2) == 1 &&
                  le16(format + 12) == 1 && le16(format + 14) == 8;
        } else if (!std::memcmp(header, "data", 4)) {
            const auto* raw = wav.take(padded);
            bytes.resize(length);
            for (std::size_t i = 0; i < length; ++i)
                bytes[i] = static_cast<std::int8_t>(static_cast<int>(raw[i]) - 128);
        } else if (!std::memcmp(header, "smpl", 4) && length >= 60) {
            const auto* smpl = wav.take(padded);
            if (le32(smpl + 28) >= 1) {
                has_loop = true;
                loop_start = le32(smpl + 44);
                loop_end = std::size_t(le32(smpl + 48)) + 1;
            }
        } else {
            wav.take(padded);
        }
    }
    if (!pcm || bytes.empty())
        throw std::runtime_error("missing 8-bit mono PCM in " + std::string(filename));
    if (has_loop && (loop_start >= loop_end || loop_end > bytes.size()))
        throw std::runtime_error("invalid WAV loop bounds in " + std::string(filename));
    samples[slot] = {std::move(bytes), has_loop ? loop_start : 0, has_loop ? loop_end : 0, 64};
    trace_asset(files.name(path));
}

void NativeMixer::engine(unsigned speed, bool throttle)
{
    load_sample(2, "engine.wav");
    motor.sample = &samples[2];
    motor.gain = throttle ? 92 : 62;
    motor.hz = 8250 + std::min(240u, speed) * 35 + (throttle ? 1800 : 0);
}

void NativeMixer::preload_road_sfx()
{
    load_sample(2, "engine.wav");
    load_sample(30, "countdown_red.wav");
    load_sample(31, "countdown_green.wav");
    for (const auto& spec : kRoadSfxSpecs) {
        load_sample(spec.id, spec.filename);
    }
}

void NativeMixer::start_voice(const Sample& sample, unsigned hz, unsigned gain)
{
    Voice* target = nullptr;
    for (auto& v : effect_voices) {
        if (!v.sample) {
            target = &v;
            break;
        }
    }
    if (!target) {
        for (auto& v : effect_voices) {
            if (v.sample == &sample) {
                target = &v;
                break;
            }
        }
    }
    if (!target) {
        target = &effect_voices[0];
        for (auto& v : effect_voices) {
            if (v.phase > target->phase) target = &v;
        }
    }
    *target = {&sample, 0, hz, gain};
}

void NativeMixer::set_effect_volume(unsigned percent)
{
    if (percent > 100) throw std::runtime_error("invalid effect volume");
    effect_volume = percent;
}

void NativeMixer::effect(unsigned instrument)
{
    if (instrument == WRF_ROAD_SKID_STOP) {
        skid_voice = {};
        return;
    }
    if (const RoadSfxSpec* spec = find_road_sfx(instrument)) {
        load_sample(spec->id, spec->filename);
        start_clock();
        const auto& s = samples[spec->id];
        if (instrument == WRF_ROAD_SKID_BRAKE || instrument == WRF_ROAD_SKID_TURN) {
            if (skid_voice.sample != &s) skid_voice = {&s, 0, spec->hz, spec->gain};
        } else {
            start_voice(s, spec->hz, spec->gain);
        }
        if (std::getenv("WRF_TRACE"))
            std::cout << std::dec << "native_effect=" << instrument << " sample=" << total_samples << std::endl;
        return;
    }

    unsigned slot = instrument;
    const char* filename = nullptr;
    switch (instrument) {
    case 33: filename = "menu_click.wav"; break;
    case 34: filename = "menu_select.wav"; break;
    case 3:  filename = "select_appear.wav"; break;
    case 4:  filename = "select_whoosh.wav"; break;
    case 5:  filename = "select_move.wav"; break;
    case 6:  filename = "select_confirm.wav"; break;
    case 7:  filename = "select_bounce.wav"; break;
    case 1:  filename = "engine_startup.wav"; preload_road_sfx(); break;
    case 30: filename = "countdown_red.wav"; break;
    case 31: filename = "countdown_green.wav"; break;
    default: throw std::runtime_error("unknown road sound effect");
    }
    load_sample(slot, filename);
    start_clock();
    const bool selection = instrument >= 3 && instrument <= 7;
    const bool menu = instrument == 33 || instrument == 34 || selection;
    const auto& s = samples[slot];
    unsigned hz = menu ? 10432u : 8363u;
    if (selection) hz = 0x372c00u / (instrument == 7 ? 0x1acu : 0x154u);
    unsigned gain = menu ? s.volume * 2 : 96u;
    start_voice(s, hz, gain);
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
    const auto now = Clock::now();
    const auto gap = now - last_pump;
    last_pump = now;
    const unsigned underruns = output.underrun_count();
    const auto elapsed = std::chrono::duration_cast<std::chrono::microseconds>(now - epoch).count();
    // Keep one 70 Hz game tick available across scene loads and silent menus.
    auto target = static_cast<std::uint64_t>(elapsed) * rate / 1000000 + rate / 70;
    if (target > produced_since_start + rate / 4) {
        // A suspended desktop resumes at the current game state.
        epoch = Clock::now();
        produced_since_start = 0;
        target = rate / 70;
    }
    if (const long queued = output.queued(); queued >= 0) {
        // A real device sets the pace: top its queue up instead of following the wall clock.
        // The sound then stays on time after a stall and however fast the device runs.
        const auto missing = static_cast<std::uint64_t>(std::max(0l, queue_goal - queued));
        produced_since_start = target > missing ? target - missing : 0;
    }
    std::uint8_t pcm[1024];
    while (produced_since_start < target) {
        const auto count = std::min<std::uint64_t>(sizeof pcm, target - produced_since_start);
        for (unsigned i = 0; i < count; ++i) {
            int effects = motor.next() + skid_voice.next();
            for (auto& voice : effect_voices) effects += voice.next();
            const int mixed = 128 + next_music() + effects * static_cast<int>(effect_volume) / 100;
            pcm[i] = std::clamp(mixed, 0, 255);
        }
        if (capture.is_open()) capture.write(reinterpret_cast<char*>(pcm), count);
        output.submit(rate, pcm, count);
        produced_since_start += count;
        total_samples += count;
    }
    // Running dry without a stall in the game means the device takes larger bites. Hold more.
    if (output.underrun_count() != underruns && gap < std::chrono::milliseconds(25))
        queue_goal = std::min<long>(queue_goal + rate / 200, std::max<long>(queue_goal, output.capacity()));
}
