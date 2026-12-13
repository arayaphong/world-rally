#include "protected_mode.h"
#include "audio_output.h"
#include "frontend.h"
#include "mz.h"
#include "sound_blaster.h"

#include <x86emu.h>

#include <algorithm>
#include <cstdlib>
#include <deque>
#include <exception>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <limits>
#include <memory>
#include <numeric>
#include <sstream>
#include <stdexcept>
#include <utility>

namespace {

constexpr std::uint16_t dos_vector_segment = 0xf000;
constexpr std::uint16_t dos_vector_offset = 0x0100;
constexpr std::uint8_t dos_bridge_interrupt = 0xf1;
constexpr std::uint16_t timer_vector_offset = 0x0110;
constexpr std::uint8_t timer_bridge_interrupt = 0xf2;
constexpr unsigned vga_frame_ticks = 17'045;
constexpr std::uint64_t pit_ticks_per_second = 1'193'182;
constexpr unsigned timer_irq = 1u;
constexpr unsigned keyboard_irq = 1u << 1;
constexpr unsigned sound_irq = 1u << 7; // The patched game's SETUP.CFG selects IRQ7.

struct ControlWrite {
    std::uint16_t cs;
    std::uint32_t ip;
    std::uint32_t instruction;
};

struct LeTrace {
    struct OffsetFixup {
        std::uint32_t source;
        std::uint32_t target;
    };
    std::uint32_t header_offset = 0;
    bool signature_read = false;
    std::uint32_t entry_object = 0;
    std::uint32_t entry_offset = 0;
    std::uint32_t stack_object = 0;
    std::uint32_t stack_offset = 0;
    std::uint32_t data_offset = 0;
    std::uint32_t fixup_records = 0;
    std::optional<OffsetFixup> first_fixup;
    std::optional<std::uint32_t> page_buffer;
    std::optional<std::uint32_t> copy_instruction;
    std::optional<std::uint32_t> object_base;
};

struct PitChannel0 {
    std::uint64_t programmed_at = 0;
    std::uint16_t reload = 0;
    unsigned mode = 3;
    std::uint8_t low_byte = 0;
    bool write_high = false;
    bool read_high = false;
    std::optional<std::uint16_t> latched;
    std::optional<std::uint64_t> irq_at;

    unsigned period() const { return reload ? static_cast<unsigned>(reload) : 0x10000u; }

    std::uint16_t count(std::uint64_t now) const
    {
        const auto elapsed = now - programmed_at;
        return static_cast<std::uint16_t>(mode == 0 ? period() - elapsed : period() - elapsed % period());
    }

    void command(std::uint8_t value, std::uint64_t now)
    {
        if (value == 0) {
            if (!latched) {
                latched = count(now);
            }
        } else if (value == 0x30 || value == 0x36) {
            mode = (value >> 1) & 7;
            write_high = false;
            read_high = false;
            latched.reset();
            irq_at.reset();
        } else {
            throw std::runtime_error("unsupported PIT channel 0 control word " + std::to_string(value));
        }
    }

    void write(std::uint8_t value, std::uint64_t now)
    {
        if (write_high) {
            reload = word(low_byte, value);
            programmed_at = now;
            irq_at = now + period();
        } else {
            low_byte = value;
        }
        write_high = !write_high;
    }

    void interrupt_delivered(std::uint64_t now)
    {
        if (mode == 0) {
            irq_at.reset();
        } else {
            irq_at = now + period() - (now - programmed_at) % period();
        }
    }

    std::uint8_t read(std::uint64_t now)
    {
        if (read_high) {
            const auto value = *latched >> 8;
            latched.reset();
            read_high = false;
            return value;
        }
        if (!latched) {
            latched = count(now);
        }
        read_high = true;
        return *latched & 0xff;
    }
};

struct ConfigTrace {
    unsigned read = 0;
    unsigned written = 0;
    bool rewriting = false;
    bool closed = false;
    std::uint16_t close_cs = 0;
    std::uint32_t close_ip = 0;
};

struct SetupScene {
    struct Scan {
        std::uint64_t tick;
        unsigned byte;
    };

    std::uint16_t code_segment;
    std::uint32_t object_base;
    const char* capture_prefix;
    std::deque<Scan> replay{};
    std::optional<std::uint64_t> keyboard_tick = std::nullopt;
    std::optional<std::uint32_t> last_frame = std::nullopt;
    unsigned frames = 0;
};

struct FadeScene {
    struct Frame {
        std::optional<std::uint32_t> palette;
        bool palette_changed = false;
    };
    FadeCheckpoint checkpoint;
    std::vector<std::uint8_t> logo_file;
    std::array<Frame, 2> frames{};
    std::optional<unsigned> open_error = std::nullopt;
    bool logo_open = false;
    bool retrace = false;
    unsigned retrace_cycles = 0;

    bool frames_complete() const
    {
        return frames[0].palette_changed && frames[1].palette_changed;
    }
};

struct SplitScene {
    std::vector<std::uint8_t> raw;
    std::uint64_t next_frame_probe = 0;
    std::vector<std::uint8_t> captured;
    std::uint32_t brightness = 0;
    std::uint32_t pixel_hash = 0;
    std::uint32_t palette_hash = 0;
};

struct VgaTimeline {
    std::ofstream output;
    std::uint64_t next_tick = 0;
    std::vector<std::uint8_t> last_video;
    unsigned last_pixel_mask = 0;
};

struct BigiScene {
    bool stop_at_music = false;
    bool music_requested = false;
    unsigned background_bytes = 0;
    unsigned title_bytes = 0;
    unsigned wav_bytes = 0;
    std::uint32_t inherited_frame = 0;
    std::uint64_t next_frame_probe = 0;
    std::optional<std::uint32_t> first_frame;
    bool vga_written = false;
    bool displayed = false;
    const char* frame_path = nullptr;
    std::vector<std::uint8_t> frame;
    std::uint32_t frame_brightness = 0;
    std::uint32_t capture_pixels = 0;
    std::uint32_t capture_palette = 0;
    std::uint16_t code_segment = 0;
    std::uint32_t object_base = 0;
    bool neutral_keyboard = false;
    VgaTimeline timeline{};
};

struct StartScene {
    StartCheckpoint checkpoint;
    std::uint16_t code_segment;
    std::uint32_t object_base;
    std::vector<std::uint8_t> background;
    bool reference_layout = true;
    bool rebuilt_tick = false;
    bool activation_reported = false;
    bool blit_complete = false;
    const char* capture_prefix = nullptr;
    std::optional<std::uint32_t> last_captured_rgb = std::nullopt;
    unsigned captures = 0;
    bool menu_drawn = false;
    bool idle_poll = false;
    bool idle_back_edge = false;
    unsigned idle_rounds = 0;
    unsigned menu_turn = 0;
};

struct HiscoreLayout {
    std::uint32_t escape_branch;
    std::uint32_t frame_ready;
};
constexpr HiscoreLayout reference_hiscore{0x45b21, 0x4e5d7};
constexpr HiscoreLayout rebuilt_hiscore{0x150cd5, 0x150fcb};

struct ProtectedScene {
    SceneProgram program;
    const char* name;
    unsigned score_bytes = 0;
    std::uint16_t code_segment = 0;
    std::uint32_t object_base = 0;
    bool displayed = false;
    bool escape_seen = false;
    const HiscoreLayout* hiscore_layout = nullptr;
    bool escape_pending = false;
    unsigned escape_polls = 0;
    std::string_view previous_page{};
    std::string_view displayed_page{};
    std::optional<std::uint32_t> first_frame = std::nullopt;
    unsigned name_ready_slot = 0;
    const char* capture_prefix = nullptr;
    unsigned captures = 0;
    VgaTimeline timeline{};
    std::ofstream blits{};
    std::optional<std::uint32_t> rebuilt_blit_return = std::nullopt;
};

struct RoadScene {
    RoadCheckpoint checkpoint;
    std::uint16_t code_segment = 0;
    std::uint32_t object_base = 0;
    bool countdown_seen = false;
    bool ready = false;
    bool stop = false;
    unsigned player = 0;
    std::int32_t start_distance = 0;
    std::int32_t lane_before_turn = 0;
    bool accelerated = false;
    bool steered = false;
    bool released = false;
    bool long_drive_seen = false;
    bool up_break_seen = false;
    unsigned mixers = 0;
    std::uint64_t ready_samples = 0;
    std::uint64_t ready_tick = 0;

    bool checks_audio() const
    {
        return checkpoint == RoadCheckpoint::audio_capture || checkpoint == RoadCheckpoint::audio_playback ||
               checkpoint == RoadCheckpoint::acceptance;
    }
};

struct SoundClock {
    std::uint16_t code_segment;
    std::uint32_t irq_return_address;
    std::optional<std::uint64_t> enter_tick = std::nullopt;
    std::uint64_t work_ticks = 0;
    unsigned interrupts = 0;
};

constexpr std::uint32_t road_car_table = 0x4f698;
constexpr std::uint32_t road_car_size = 0x148;
constexpr std::uint32_t road_car_control = 0xcc;

struct Context {
    RealMode& machine;
    Dos& dos;
    VideoBios& video;
    x86emu_memio_handler_t memory_io;
    std::exception_ptr failure;
    std::optional<ControlWrite> cr0_write;
    bool descriptor_loaded = false;
    unsigned pushed_flags = 0;
    std::uint8_t primary_pic_mask = 0xff;
    std::uint8_t secondary_pic_mask = 0xff;
    std::optional<LeTrace> le = std::nullopt;
    PitChannel0 pit{};
    unsigned pic_in_service = 0;
    unsigned pic_dispatch = 0;
    bool pic_read_isr = false;
    unsigned timer_interrupts = 0;
    std::optional<ConfigTrace> config = std::nullopt;
    std::optional<SetupScene> setup = std::nullopt;
    std::optional<unsigned> exit_status = std::nullopt;
    std::optional<FadeScene> fade_scene = std::nullopt;
    std::optional<SplitScene> split = std::nullopt;
    std::optional<BigiScene> bigi = std::nullopt;
    std::optional<StartScene> start = std::nullopt;
    std::optional<ProtectedScene> scene = std::nullopt;
    std::optional<RoadScene> road = std::nullopt;
    std::optional<SoundBlaster> audio = std::nullopt;
    std::optional<SoundClock> sound_clock = std::nullopt;
    Frontend* frontend = nullptr;
    std::uint64_t next_frontend_tick = 0;
    AudioOutput* audio_output = nullptr;
    std::ofstream* audio_capture = nullptr;
};

Context& context(x86emu_t* emu)
{
    return *static_cast<Context*>(emu->_private);
}

std::uint64_t device_tick(const Context& ctx, std::uint64_t cpu_tick)
{
    if (!ctx.sound_clock) {
        return cpu_tick;
    }
    const auto& clock = *ctx.sound_clock;
    return clock.enter_tick.value_or(cpu_tick) - clock.work_ticks;
}

std::uint32_t byte_hash(const std::uint8_t* bytes, std::size_t count)
{
    std::uint32_t hash = 2166136261u;
    for (std::size_t i = 0; i < count; ++i) {
        hash = (hash ^ bytes[i]) * 16777619u;
    }
    return hash;
}

void drain_audio(Context& ctx, std::uint64_t now)
{
    auto& audio = *ctx.audio;
    audio.finish(device_tick(ctx, now), ctx.machine);
    const auto& pcm = audio.output();
    if (pcm.empty()) {
        return;
    }
    if (ctx.audio_capture) {
        ctx.audio_capture->write(reinterpret_cast<const char*>(pcm.data()), pcm.size());
    }
    if (ctx.audio_output) {
        ctx.audio_output->submit(audio.sample_rate(), pcm.data(), pcm.size());
    }
    audio.clear_output();
}

unsigned run_guest(x86emu_t* emu, Context& ctx)
{
    if (!ctx.frontend || !ctx.frontend->has_window()) {
        return x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
    }
    const auto deadline = emu->max_instr;
    for (;;) {
        const auto cpu_tick = emu->x86.R_TSC;
        const auto now = device_tick(ctx, cpu_tick);
        if (now >= ctx.next_frontend_tick) {
            if (ctx.road || ctx.audio_output) {
                drain_audio(ctx, cpu_tick);
            }
            ctx.frontend->refresh(ctx.machine, ctx.video, ctx.audio_output && ctx.audio->sample_rate());
            ctx.next_frontend_tick = now + vga_frame_ticks;
        }
        emu->max_instr = std::min(deadline, cpu_tick + ctx.next_frontend_tick - now);
        const auto stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
        emu->max_instr = deadline;
        if (stop != X86EMU_RUN_MAX_INSTR || emu->x86.R_TSC >= deadline) {
            return stop;
        }
    }
}

struct LogoRecord {
    unsigned width;
    unsigned height;
    std::size_t pixels;
    std::size_t size() const { return width * height; }
};

std::optional<LogoRecord> logo_record(const FadeScene& scene, std::size_t offset)
{
    constexpr auto record_header = 4 + 256 * 3;
    const auto& bytes = scene.logo_file;
    if (offset + record_header > bytes.size()) {
        return {};
    }
    const LogoRecord record{word(bytes[offset], bytes[offset + 1]),
                            word(bytes[offset + 2], bytes[offset + 3]), offset + record_header};
    if (record.width != 320 || record.height == 0 || record.height > 200 ||
        record.size() > bytes.size() - record.pixels) {
        return {};
    }
    return record;
}

std::string dos_path_key(std::string path)
{
    for (auto& ch : path) {
        if (ch == '\\') {
            ch = '/';
        } else if (ch >= 'a' && ch <= 'z') {
            ch = static_cast<char>(ch - 'a' + 'A');
        }
    }
    return path;
}

void append_file_read(std::vector<std::uint8_t>& file, const Dos::FileRead& read, const std::uint8_t* bytes)
{
    if (read.file_offset <= file.size() && std::size_t{read.file_offset} + read.bytes > file.size()) {
        const auto skip = file.size() - read.file_offset;
        file.insert(file.end(), bytes + skip, bytes + read.bytes);
    }
}

void observe_logo_dos(Context& ctx, unsigned service, const x86emu_regs_t& x)
{
    auto& scene = *ctx.fade_scene;
    const auto& event = ctx.dos.last_file_event;
    if (service == 0x3d && (x.R_EFLG & 1)) {
        const auto name = dos_path_key(guest_string(ctx.machine, x.R_DX, '\0'));
        if (name == "LOGO/LOGO.DAT" || name == "C:/WORLDRAL/LOGO/LOGO.DAT") {
            scene.open_error = x.R_AX;
            std::cout << std::hex << "logo_open_error=ax=" << x.R_AX << " cf=1 path=" << name << '\n';
        }
        return;
    }
    if (scene.logo_open && service == 0x42 && !(x.R_EFLG & 1)) {
        std::cout << std::hex << "logo_seek=offset=" << ((std::uint32_t{x.R_DX} << 16) | x.R_AX) << '\n';
    }
    if (!event || dos_path_key(event->path.generic_string()) != "WORLDRAL/LOGO/LOGO.DAT") {
        return;
    }
    switch (event->operation) {
    case Dos::FileOperation::open:
        scene.logo_open = true;
        std::cout << std::dec << "logo_open=handle=" << event->handle << " path=" << event->path.generic_string() << '\n';
        break;
    case Dos::FileOperation::read: {
        const auto& read = ctx.dos.last_read;
        const auto* bytes = ctx.machine.memory.data() + read.destination;
        append_file_read(scene.logo_file, read, bytes);
        std::cout << std::hex << "logo_read=offset=" << read.file_offset << " bytes=" << read.bytes
                  << " buffer=" << read.destination << " hash=" << byte_hash(bytes, read.bytes) << '\n';
        break;
    }
    case Dos::FileOperation::close:
        scene.logo_open = false;
        std::cout << std::dec << "logo_close=handle=" << event->handle << '\n';
        break;
    default: break;
    }
}

void observe_split_dos(Context& ctx, const Dos::FileEvent& event)
{
    if (dos_path_key(event.path.generic_string()) != "WRF/LOGO/SPLIT.RAW") {
        return;
    }
    if (event.operation == Dos::FileOperation::open) {
        std::cout << "split_open=path=" << event.path.generic_string() << '\n';
    } else if (event.operation == Dos::FileOperation::read) {
        const auto& read = ctx.dos.last_read;
        const auto* bytes = ctx.machine.memory.data() + read.destination;
        append_file_read(ctx.split->raw, read, bytes);
        std::cout << std::hex << "split_read=offset=" << read.file_offset << " bytes=" << read.bytes
                  << " hash=" << byte_hash(bytes, read.bytes) << '\n';
    }
}

void observe_split_frame(Context& ctx, std::uint64_t now, bool palette_boundary = false)
{
    constexpr unsigned pixel_offset = 800;
    constexpr auto pixels = screen_width * screen_height;
    auto& scene = *ctx.split;
    if ((!palette_boundary && now < scene.next_frame_probe) ||
        scene.raw.size() < pixel_offset + pixels || ctx.video.mode != 0x13) {
        return;
    }
    if (!palette_boundary) {
        scene.next_frame_probe = now + vga_frame_ticks;
    }
    const auto* vga = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    if (!std::equal(vga, vga + pixels, scene.raw.data() + pixel_offset)) {
        return;
    }
    const auto palette = byte_hash(ctx.video.palette.data(), ctx.video.palette.size());
    if (scene.captured.empty()) {
        scene.pixel_hash = byte_hash(vga, pixels);
        std::cout << "split_frame=width=320 height=200 pixels=" << std::hex << scene.pixel_hash
                  << " palette=" << palette << '\n';
    }
    // SPLIT fades back to black before returning. Keep the brightest complete
    // rendered frame actually observed at a sample or a DAC update boundary.
    const auto rgb = vga_rgb(ctx.machine, ctx.video);
    const auto brightness = std::accumulate(rgb.begin(), rgb.end(), std::uint32_t{0});
    if (scene.captured.empty() || brightness >= scene.brightness) {
        scene.captured.assign(rgb.begin(), rgb.end());
        scene.brightness = brightness;
        scene.palette_hash = palette;
    }
}

void write_rgb_capture(const char* path, const std::vector<std::uint8_t>& rgb)
{
    std::ofstream output;
    output.exceptions(std::ios::failbit | std::ios::badbit);
    output.open(path, std::ios::binary);
    output << "P6\n" << screen_width << ' ' << screen_height << "\n255\n";
    output.write(reinterpret_cast<const char*>(rgb.data()), rgb.size());
    output.close();
}

void observe_setup_frame(Context& ctx, const x86emu_regs_t& x)
{
    auto& scene = *ctx.setup;
    if (x.R_CS != scene.code_segment || !(x.R_CR0 & 1) || !ACC_D(x.R_CS_ACC) ||
        x.R_CS_BASE + x.R_EIP - scene.object_base != 0x33206 || x.R_ECX != 0 || ctx.video.mode != 0x13) {
        return;
    }
    if (scene.last_frame && !scene.capture_prefix) {
        return;
    }
    const auto rgb = vga_rgb(ctx.machine, ctx.video);
    if (!scene.last_frame && std::all_of(rgb.begin(), rgb.end(), [](auto byte) { return byte == 0; })) {
        return;
    }
    const auto hash = byte_hash(rgb.data(), rgb.size());
    if (hash == scene.last_frame) {
        return;
    }
    if (!scene.last_frame) {
        ctx.frontend->scene_ready("setup");
    }
    scene.last_frame = hash;
    if (scene.capture_prefix) {
        const auto path = std::string(scene.capture_prefix) + '-' + std::to_string(scene.frames) + ".ppm";
        write_rgb_capture(path.c_str(), {rgb.begin(), rgb.end()});
        std::cout << std::dec << "setup_capture=frame=" << scene.frames++
                  << std::hex << " rgb=" << hash << std::endl;
    }
}

void report_split_frame(const Context& ctx)
{
    const auto& scene = *ctx.split;
    const auto& rgb = scene.captured;
    std::cout << std::hex << "split_capture=width=320 height=200 pixels=" << scene.pixel_hash
              << " palette=" << scene.palette_hash << '\n'
              << "split_rgb=frame=" << byte_hash(rgb.data(), rgb.size()) << '\n';
    const auto final_rgb = vga_rgb(ctx.machine, ctx.video);
    const auto* vga = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    std::cout << "split_handoff=mode=" << ctx.video.mode
              << " pixels=" << byte_hash(vga, screen_width * screen_height)
              << " palette=" << byte_hash(ctx.video.palette.data(), ctx.video.palette.size())
              << " rgb=" << byte_hash(final_rgb.data(), final_rgb.size()) << '\n';
    if (const auto* path = std::getenv("WRF_SPLIT_FRAME")) {
        write_rgb_capture(path, rgb);
    }
}

void observe_bigi_read(Context& ctx, const Dos::FileEvent& event)
{
    const auto path = dos_path_key(event.path.generic_string());
    auto& scene = *ctx.bigi;
    if (event.operation == Dos::FileOperation::open && path == "WRF/MUSIC/TRACK19.WAV") {
        std::cout << "bigi_wav_open=path=" << event.path.generic_string() << '\n';
    }
    if (event.operation != Dos::FileOperation::read) {
        return;
    }
    if (path == "WRF/BIGI/INTROBCK.RAW") {
        scene.background_bytes += event.bytes;
    } else if (path == "WRF/BIGI/TITLE.RAW") {
        scene.title_bytes += event.bytes;
    } else if (path == "WRF/MUSIC/TRACK19.WAV") {
        scene.wav_bytes += event.bytes;
    } else {
        return;
    }
    const auto& read = ctx.dos.last_read;
    std::cout << "bigi_read=path=" << event.path.generic_string()
              << std::hex << " offset=" << read.file_offset << " bytes=" << read.bytes
              << " hash=" << byte_hash(ctx.machine.memory.data() + read.destination, read.bytes) << '\n';
}

void observe_bigi_frame(Context& ctx, std::uint64_t now)
{
    auto& scene = *ctx.bigi;
    if (scene.stop_at_music || (scene.displayed && !scene.frame_path) || !scene.title_bytes || !scene.vga_written ||
        ctx.video.mode != 0x13 || now < scene.next_frame_probe) {
        return;
    }
    scene.next_frame_probe = now + vga_frame_ticks;
    constexpr unsigned screen_size = 320 * 200;
    const auto* vga = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    if (std::all_of(vga + 1, vga + screen_size, [vga](auto pixel) { return pixel == vga[0]; })) {
        return;
    }
    const auto digest = byte_hash(vga, screen_size);
    if (digest == scene.inherited_frame) {
        return;
    }
    const auto palette = byte_hash(ctx.video.palette.data(), ctx.video.palette.size());
    if (!scene.displayed && digest != scene.first_frame) {
        std::cout << std::hex << "bigi_frame=width=320 height=200 pixels=" << digest
                  << " palette=" << palette << '\n';
        scene.displayed = scene.first_frame.has_value();
        if (!scene.first_frame) {
            scene.first_frame = digest;
        }
    }
    if (scene.frame_path) {
        const auto rgb = vga_rgb(ctx.machine, ctx.video);
        const auto brightness = std::accumulate(rgb.begin(), rgb.end(), std::uint32_t{0});
        if (scene.frame.empty() || brightness > scene.frame_brightness) {
            scene.frame.assign(rgb.begin(), rgb.end());
            scene.frame_brightness = brightness;
            scene.capture_pixels = digest;
            scene.capture_palette = palette;
        }
    }
}

void open_output(std::ofstream& output, const char* variable)
{
    if (const auto* path = std::getenv(variable)) {
        output.exceptions(std::ios::failbit | std::ios::badbit);
        output.open(path, std::ios::binary);
    }
}

void close_vga_timeline(VgaTimeline& timeline, const char* name, std::uint64_t tick,
                        const SoundBlaster& audio)
{
    if (timeline.output.is_open()) {
        timeline.output.close();
        std::cout << std::dec << name << "_video_end=tick=" << tick
                  << " samples=" << audio.presented_samples() << '\n';
    }
}

void write_vga_sample(std::ofstream& output, const Context& ctx, std::uint64_t now)
{
    const auto* vga = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    const auto& palette = ctx.video.palette;
    const std::uint64_t header[] = {now, ctx.audio->presented_samples_at(now), ctx.video.pixel_mask};
    output.write(reinterpret_cast<const char*>(header), sizeof(header));
    output.write(reinterpret_cast<const char*>(vga), screen_width * screen_height);
    output.write(reinterpret_cast<const char*>(palette.data()), palette.size());
}

void observe_vga_timeline(VgaTimeline& scene, const Context& ctx, std::uint64_t now)
{
    if (now < scene.next_tick || ctx.video.mode != 0x13) {
        return;
    }
    scene.next_tick = now - now % vga_frame_ticks + vga_frame_ticks;
    constexpr auto pixels = screen_width * screen_height;
    const auto* vga = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    const auto& palette = ctx.video.palette;
    if (!scene.last_video.empty() && scene.last_pixel_mask == ctx.video.pixel_mask &&
        std::equal(vga, vga + pixels, scene.last_video.begin()) &&
        std::equal(palette.begin(), palette.end(), scene.last_video.begin() + pixels)) {
        return;
    }
    write_vga_sample(scene.output, ctx, now);
    scene.last_video.assign(vga, vga + pixels);
    scene.last_video.insert(scene.last_video.end(), palette.begin(), palette.end());
    scene.last_pixel_mask = ctx.video.pixel_mask;
}

void observe_start_read(Context& ctx, const Dos::FileEvent& event)
{
    const auto path = dos_path_key(event.path.generic_string());
    const bool background = path == "WRF/START/BG_LOGO.RAW";
    if (!background && path != "WRF/SPL/EXTRA.MOD" && path != "WORLDRAL/SETUP/SETUP.CFG") {
        return;
    }
    if (event.operation == Dos::FileOperation::open) {
        std::cout << "start_open=path=" << event.path.generic_string() << '\n';
    } else if (event.operation == Dos::FileOperation::read) {
        const auto& read = ctx.dos.last_read;
        const auto* bytes = ctx.machine.memory.data() + read.destination;
        if (background) {
            append_file_read(ctx.start->background, read, bytes);
        }
        std::cout << "start_read=path=" << event.path.generic_string()
                  << std::hex << " offset=" << read.file_offset << " bytes=" << read.bytes
                  << " hash=" << byte_hash(bytes, read.bytes) << '\n';
    }
}

void observe_hiscore_read(Context& ctx, const Dos::FileEvent& event)
{
    if (event.operation != Dos::FileOperation::read) {
        return;
    }
    const auto path = dos_path_key(event.path.generic_string());
    if (path == "WORLDRAL/HISCORE/HISCORE.DAT") {
        ctx.scene->score_bytes += event.bytes;
    } else if (path != "WRF/HISCORE/FLG_TILE.RAW" && path != "WRF/HISCORE/PORT16.RAW" &&
               path != "WRF/MUSIC/TRACK16.WAV") {
        return;
    }
    const auto& read = ctx.dos.last_read;
    std::cout << "hiscore_read=path=" << event.path.generic_string()
              << std::hex << " offset=" << read.file_offset << " bytes=" << read.bytes
              << " hash=" << byte_hash(ctx.machine.memory.data() + read.destination, read.bytes) << '\n';
}

void observe_prerace_read(Context& ctx, const Dos::FileEvent& event)
{
    const auto path = dos_path_key(event.path.generic_string());
    if (event.operation != Dos::FileOperation::read || event.bytes == 0 ||
        (path.rfind("WRF/GO/", 0) != 0 && path != "WRF/MUSIC/TRACK12.WAV" && path != "WRF/MUSIC/TRACK15.WAV")) {
        return;
    }
    const auto& read = ctx.dos.last_read;
    std::cout << ctx.scene->name << "_read=path=" << event.path.generic_string()
              << std::hex << " offset=" << read.file_offset << " bytes=" << read.bytes
              << " hash=" << byte_hash(ctx.machine.memory.data() + read.destination, read.bytes) << '\n';
}

void observe_road_read(Context& ctx, const Dos::FileEvent& event)
{
    if (event.operation != Dos::FileOperation::read) {
        return;
    }
    const auto path = dos_path_key(event.path.generic_string());
    if (path.rfind("WRF/MAP/LEVEL00.", 0) != 0 && path != "WRF/DATA/CARS.MAW" &&
        path != "WRF/SPL/ENGLAND.MOD" && path != "WRF/MUSIC/TRACK05.WAV") {
        return;
    }
    const auto& read = ctx.dos.last_read;
    std::cout << "road_read=path=" << event.path.generic_string()
              << std::hex << " offset=" << read.file_offset << " bytes=" << read.bytes
              << " hash=" << byte_hash(ctx.machine.memory.data() + read.destination, read.bytes) << '\n';
}

bool observe_road_progress(x86emu_t* emu, Context& ctx)
{
    auto& road = *ctx.road;
    const auto& x = emu->x86;
    if (x.R_CS != road.code_segment || !(x.R_CR0 & 1) || !ACC_D(x.R_CS_ACC)) {
        return false;
    }
    const auto offset = x.R_CS_BASE + x.R_EIP - road.object_base;
    if (offset == 0x59427) {
        std::cout << std::hex << "road_circuit=" << x86emu_read_dword(emu, road.object_base + 0x593da)
                  << std::endl;
    } else if (offset == 0x59461) {
        std::cout << std::dec << "road_countdown=" << x86emu_read_dword(emu, road.object_base + 0x593de)
                  << std::endl;
    }
    if (offset == 0x88eb8 && road.checks_audio()) {
        if (++road.mixers <= 3) {
            std::cout << "road_mixer=" << std::dec << road.mixers << " object_offset=88eb8"
                      << " blocks=" << ctx.audio->completed_blocks()
                      << std::hex << " buffer=" << x86emu_read_dword(emu, road.object_base + 0x81d38)
                      << " frames=" << x86emu_read_dword(emu, road.object_base + 0x81d3c)
                      << " dma=" << ctx.audio->dma_address() << '\n';
        }
    }
    if (road.ready && (road.checkpoint == RoadCheckpoint::controls || road.checks_audio()) &&
        offset == 0x6469b) {
        // The guest has just returned from its per-car input and physics update.
        const auto car = road.object_base + road_car_table + road.player * road_car_size;
        const auto bits = x86emu_read_dword(emu, car + road_car_control) & 0xf0000000u;
        const auto distance = static_cast<std::int32_t>(x86emu_read_dword(emu, car + 0xc8));
        const auto lane = static_cast<std::int32_t>(x86emu_read_dword(emu, car + 0x44));
        const bool accelerate = (bits & 0x20000000u) != 0;
        const bool steering = (bits & 0xc0000000u) != 0;
        const char* event = nullptr;
        if (!road.accelerated && accelerate && !steering && distance > road.start_distance) {
            road.accelerated = true;
            event = "accelerate";
        } else if (road.accelerated && !road.steered && accelerate && steering && lane != road.lane_before_turn) {
            road.steered = true;
            event = "steer";
        } else if (road.steered && !road.released && bits == 0 &&
                   (road.checkpoint != RoadCheckpoint::acceptance || road.up_break_seen)) {
            road.released = true;
            road.stop = road.checkpoint == RoadCheckpoint::controls;
            event = "release";
        }
        if (!steering && !road.steered) {
            road.lane_before_turn = lane;
        }
        if (event) {
            std::cout << "road_control=" << event << std::dec << " player=" << road.player
                      << std::hex << " bits=" << bits << std::dec << " distance=" << distance
                      << " lane=" << lane << " lane_before_turn=" << road.lane_before_turn
                      << " timer_irqs=" << ctx.timer_interrupts << std::endl;
        }
        if (road.checkpoint == RoadCheckpoint::acceptance) {
            const auto elapsed = device_tick(ctx, x.R_TSC) - road.ready_tick;
            if (!road.long_drive_seen && road.steered && bits == 0x20000000u &&
                elapsed >= 27 * pit_ticks_per_second) {
                road.long_drive_seen = true;
                std::cout << "road_audio_driving=pit_ticks=" << std::dec << elapsed
                          << " distance=" << distance << " timer_irqs=" << ctx.timer_interrupts << std::endl;
            }
            if (road.long_drive_seen && road.released && elapsed >= 30 * pit_ticks_per_second) {
                std::cout << "road_acceptance=pit_ticks=" << std::dec << elapsed
                          << " timer_irqs=" << ctx.timer_interrupts
                          << " distance=" << distance << " bits=" << std::hex << bits << std::endl;
                road.stop = true;
            }
            return road.stop;
        }
        const auto elapsed = ctx.audio->presented_samples() - road.ready_samples;
        if (road.checks_audio() && !road.long_drive_seen && road.steered &&
            elapsed >= 4 * ctx.audio->sample_rate()) {
            road.long_drive_seen = true;
            std::cout << "road_audio_driving=samples=" << std::dec << ctx.audio->presented_samples()
                      << " distance=" << distance << std::endl;
        }
        constexpr unsigned capture_seconds = 12;
        return road.stop |= road.checks_audio() && road.released &&
                            elapsed >= capture_seconds * ctx.audio->sample_rate();
    }
    if (offset != 0x22af0) {
        return false;
    }
    const auto countdown = static_cast<std::int32_t>(x86emu_read_dword(emu, road.object_base + 0x593de));
    road.countdown_seen |= countdown > 0;
    if (!road.ready && road.countdown_seen && countdown <= 0 && ctx.video.mode == 0x13) {
        const auto rgb = vga_rgb(ctx.machine, ctx.video);
        if (std::all_of(rgb.begin(), rgb.end(), [](auto value) { return value == 0; })) {
            return false;
        }
        for (; road.player < 8; ++road.player) {
            const auto car = road.object_base + road_car_table + road.player * road_car_size;
            if ((x86emu_read_dword(emu, car + road_car_control) & 3) == 3) {
                road.start_distance = static_cast<std::int32_t>(x86emu_read_dword(emu, car + 0xc8));
                road.lane_before_turn = static_cast<std::int32_t>(x86emu_read_dword(emu, car + 0x44));
                break;
            }
        }
        if (road.player == 8) {
            road.player = 0;
            return false;
        }
        road.ready = true;
        road.ready_tick = device_tick(ctx, x.R_TSC);
        road.ready_samples = ctx.audio->presented_samples();
        if (road.checks_audio()) {
            std::cout << "road_audio_start=samples=" << std::dec << road.ready_samples << std::endl;
        }
        std::cout << std::hex << "road_keys="
                  << unsigned(x86emu_read_byte(emu, road.object_base + 0x52914)) << ','
                  << unsigned(x86emu_read_byte(emu, road.object_base + 0x52915)) << ','
                  << unsigned(x86emu_read_byte(emu, road.object_base + 0x52916)) << ','
                  << unsigned(x86emu_read_byte(emu, road.object_base + 0x52917)) << '\n';
        std::cout << "road_ready=object_offset=22af0 countdown=" << std::dec << countdown
                  << " frame_ticks=" << x86emu_read_dword(emu, road.object_base + 0x14200)
                  << " player=" << road.player << " distance=" << road.start_distance
                  << " lane=" << road.lane_before_turn << " timer_irqs=" << ctx.timer_interrupts
                  << std::hex << " rgb=" << byte_hash(rgb.data(), rgb.size()) << std::endl;
        if (ctx.frontend) {
            ctx.frontend->scene_ready("road");
        }
        road.stop = road.checkpoint == RoadCheckpoint::ready;
    }
    return road.stop;
}

std::string_view intro2_page(x86emu_t* emu, std::uint32_t base)
{
    if (x86emu_read_dword(emu, base) == 0) {
        return x86emu_read_dword(emu, base + 0x2d8c8) == 1 ? "cup" : "";
    }
    if (x86emu_read_dword(emu, base + 0x2cc53) == 1) {
        return "name";
    }
    if (x86emu_read_dword(emu, base + 0x25eba) == 0 && x86emu_read_dword(emu, base + 0x2c4ea) == 0) {
        return "driver";
    }
    return {};
}

void observe_hiscore_progress(Context& ctx, x86emu_regs_t& x)
{
    auto& scene = *ctx.scene;
    const auto* layout = scene.hiscore_layout;
    if (!layout || x.R_CS != scene.code_segment || !(x.R_CR0 & 1) || !ACC_D(x.R_CS_ACC)) {
        return;
    }
    const auto offset = x.R_CS_BASE + x.R_EIP - scene.object_base;
    if (offset == layout->escape_branch && scene.displayed && !scene.escape_seen) {
        // JE immediately follows CMP KEY_DOWN[Esc],0. Preserve the physical key
        // state and let this one comparison also report a make between polls.
        if (ctx.frontend && ctx.frontend->tracing()) {
            std::cout << std::dec << "hiscore_poll=tick=" << ++scene.escape_polls
                      << " pending=" << scene.escape_pending << " held=" << ((x.R_EFLG & 0x40) == 0)
                      << std::endl;
        }
        if (scene.escape_pending) {
            x.R_EFLG &= ~0x40u;
            scene.escape_pending = false;
        }
    }
    if (offset == layout->escape_branch + 2 && !scene.escape_seen) {
        scene.escape_seen = true;
        if (ctx.frontend && ctx.frontend->tracing()) {
            std::cout << "hiscore_dismiss=key=escape object_offset=" << std::hex << offset << std::endl;
        }
    }
    // The reference has completed REP MOVSD. The C scene has returned from hiscore_present().
    if (scene.displayed || offset != layout->frame_ready || ctx.video.mode != 0x13 ||
        (layout == &reference_hiscore && x.R_ECX != 0)) {
        return;
    }
    constexpr auto screen_size = screen_width * screen_height;
    const auto* pixels = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    if (std::all_of(pixels + 1, pixels + screen_size, [pixels](auto pixel) { return pixel == pixels[0]; })) {
        return;
    }
    const auto rgb = vga_rgb(ctx.machine, ctx.video);
    if (std::all_of(rgb.begin(), rgb.end(), [](auto value) { return value == 0; })) {
        return;
    }
    scene.displayed = true;
    std::cout << "hiscore_frame=width=320 height=200 blit_return=" << std::hex << offset
              << " pixels=" << byte_hash(pixels, screen_size)
              << " rgb=" << byte_hash(rgb.data(), rgb.size()) << std::endl;
    if (ctx.frontend) {
        ctx.frontend->scene_ready("hiscore");
    }
}

void capture_intro2_frame(ProtectedScene& scene, const RgbFrame& rgb)
{
    if (scene.capture_prefix) {
        const auto path = std::string(scene.capture_prefix) + '-' + std::to_string(scene.captures) + ".ppm";
        write_rgb_capture(path.c_str(), {rgb.begin(), rgb.end()});
        std::cout << std::dec << "intro2_capture=frame=" << scene.captures++
                  << std::hex << " rgb=" << byte_hash(rgb.data(), rgb.size()) << std::endl;
    }
}

void observe_prerace_progress(x86emu_t* emu, Context& ctx)
{
    auto& scene = *ctx.scene;
    const auto& x = emu->x86;
    if (x.R_CS != scene.code_segment || !(x.R_CR0 & 1) || !ACC_D(x.R_CS_ACC)) {
        return;
    }
    const auto offset = x.R_CS_BASE + x.R_EIP - scene.object_base;
    const bool intro2 = scene.program == SceneProgram::intro2;
    if (!intro2 && !scene.rebuilt_blit_return && scene.timeline.output.is_open() &&
        (offset == 0x238ee || offset == 0x23914) &&
        x86emu_read_word(emu, scene.object_base + offset) == 0xdbb9) {
        std::cout << "boink_copy_c=" << (offset == 0x238ee ? "in" : "out") << '\n';
    }
    if (intro2 && ctx.frontend && ctx.frontend->tracing()) {
        if (offset == 0x2d7a6 || offset == 0x2c470) {
            std::cout << "intro2_confirm=" << (offset == 0x2d7a6 ? "cup" : "driver") << std::endl;
        } else if (offset == 0x2cb7b) {
            const auto count = x86emu_read_dword(emu, scene.object_base + 0x2cc67);
            if (count == 3 && scene.capture_prefix) {
                capture_intro2_frame(scene, vga_rgb(ctx.machine, ctx.video));
            }
            std::cout << std::dec << "intro2_name_chars=" << count << std::endl;
        } else if (offset == 0x2cb33) {
            const auto count = x86emu_read_dword(emu, scene.object_base + 0x2cc67);
            if (count != scene.name_ready_slot) {
                scene.name_ready_slot = count;
                std::cout << std::dec << "intro2_name_ready=" << count << std::endl;
            }
        } else if (offset == 0x2ee75 && x86emu_read_word(emu, scene.object_base + 0x2ee68) == 0xba60) {
            std::cout << std::dec << "intro2_lineup_c=player=" << x.R_EAX << std::endl;
        }
    }
    const auto blit_return = scene.rebuilt_blit_return.value_or(intro2 ? 0x2eda2u : 0x3dbcfu);
    if (offset != blit_return || (!scene.rebuilt_blit_return && x.R_ECX != 0) || ctx.video.mode != 0x13) {
        return;
    }
    if (scene.blits.is_open()) {
        write_vga_sample(scene.blits, ctx, device_tick(ctx, x.R_TSC));
    }
    if (!intro2 && scene.displayed) {
        return;
    }
    std::string_view page;
    if (intro2) {
        page = intro2_page(emu, scene.object_base);
        const auto previous_page = std::exchange(scene.previous_page, page);
        // INTRO2 blits the back buffer before drawing the next frame.
        if (page.empty() || page != previous_page || page == scene.displayed_page) {
            return;
        }
    }
    const auto rgb = vga_rgb(ctx.machine, ctx.video);
    if (std::all_of(rgb.begin(), rgb.end(), [](auto value) { return value == 0; })) {
        return;
    }
    const auto digest = byte_hash(rgb.data(), rgb.size());
    if (!intro2 && scene.first_frame == digest) {
        return;
    }
    if (intro2) {
        scene.displayed_page = page;
        std::cout << "intro2_frame=page=" << page << ' ';
    } else {
        std::cout << "boink_frame=";
    }
    std::cout << "width=320 height=200 blit_return=" << std::hex << blit_return
              << " rgb=" << digest << std::endl;
    if (intro2) {
        capture_intro2_frame(scene, rgb);
    }
    if (ctx.frontend) {
        if (intro2) {
            ctx.frontend->scene_ready(page);
        } else if (!scene.first_frame) {
            ctx.frontend->scene_ready(scene.name);
        }
    }
    if (!intro2) {
        scene.displayed = scene.first_frame.has_value();
        scene.first_frame = digest;
    }
}

bool observe_start_frame(Context& ctx, std::uint32_t blit_return)
{
    constexpr unsigned width = 320;
    constexpr unsigned height = 200;
    constexpr unsigned pixel_offset = 800;
    constexpr unsigned background_rows = 120; // The menu puts text below these rows.
    constexpr auto screen_size = width * height;
    constexpr auto background_size = width * background_rows;
    const auto& raw = ctx.start->background;
    if (ctx.video.mode != 0x13 || raw.size() < pixel_offset + screen_size) {
        return false;
    }
    const auto* pixels = raw.data() + pixel_offset;
    const auto* vga = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    const auto& palette = ctx.video.palette;
    if (!std::equal(pixels, pixels + background_size, vga) ||
        std::equal(pixels + background_size, pixels + screen_size, vga + background_size) ||
        !std::equal(palette.begin(), palette.end(), raw.begin() + 32,
                    [](auto vga_component, auto file_component) { return vga_component == file_component >> 2; })) {
        return false;
    }
    std::cout << std::hex << "start_menu_frame=width=320 height=200 blit_return=" << blit_return
              << " background_rows=" << std::dec << background_rows
              << std::hex << " background=" << byte_hash(vga, background_size)
              << " pixels=" << byte_hash(vga, screen_size)
              << " palette=" << byte_hash(palette.data(), palette.size()) << '\n';
    if (ctx.frontend) {
        ctx.frontend->scene_ready("menu");
        if (ctx.frontend->tracing()) {
            const auto rgb = vga_rgb(ctx.machine, ctx.video);
            std::cout << std::hex << "start_rgb=background=" << byte_hash(rgb.data(), background_size * 3)
                      << " frame=" << byte_hash(rgb.data(), rgb.size()) << std::endl;
        }
    }
    return true;
}

void capture_start_frame(Context& ctx)
{
    auto& scene = *ctx.start;
    if (!scene.capture_prefix) {
        return;
    }
    const auto rgb = vga_rgb(ctx.machine, ctx.video);
    const auto hash = byte_hash(rgb.data(), rgb.size());
    if (hash != scene.last_captured_rgb) {
        auto path = std::string(scene.capture_prefix) + '-' + std::to_string(scene.captures) + ".ppm";
        write_rgb_capture(path.c_str(), {rgb.begin(), rgb.end()});
        scene.last_captured_rgb = hash;
        std::cout << std::dec << "start_capture=frame=" << scene.captures++
                  << std::hex << " rgb=" << hash << std::endl;
    }
}

bool observe_start_progress(x86emu_t* emu, Context& ctx)
{
    auto& scene = *ctx.start;
    const auto& x = emu->x86;
    if (x.R_CS != scene.code_segment || !(x.R_CR0 & 1) || !ACC_D(x.R_CS_ACC)) {
        return false;
    }
    const auto offset = x.R_CS_BASE + x.R_EIP - scene.object_base;
    const bool completed = scene.reference_layout ? offset == 0x2494f && x.R_ECX == 0 : scene.blit_complete;
    if (completed) {
        scene.blit_complete = false;
        if (!scene.menu_drawn) {
            scene.menu_drawn = observe_start_frame(ctx, offset);
        }
        if (scene.menu_drawn) {
            capture_start_frame(ctx);
        }
    }
    if (!scene.reference_layout && !scene.rebuilt_tick) {
        return (scene.menu_drawn && scene.checkpoint == StartCheckpoint::menu) || scene.idle_rounds == 2;
    }
    if (!scene.menu_drawn || scene.checkpoint == StartCheckpoint::menu) {
        return scene.menu_drawn && scene.checkpoint == StartCheckpoint::menu;
    }
    if (scene.checkpoint == StartCheckpoint::interactive) {
        if (offset == (scene.rebuilt_tick ? 0x4fe70u : 0x231e1u) && ctx.frontend->tracing()) {
            const auto base = scene.object_base;
            const auto rgb = vga_rgb(ctx.machine, ctx.video);
            const auto selected = x86emu_read_dword(emu, base + 0x69b);
            std::cout << std::dec << "menu_turn=" << ++scene.menu_turn
                      << " selected=" << selected
                      << " up=" << unsigned(x86emu_read_byte(emu, base + 0xd0a) != 0)
                      << " down=" << unsigned(x86emu_read_byte(emu, base + 0xd12) != 0)
                      << std::hex << " rgb=" << byte_hash(rgb.data(), rgb.size()) << std::endl;
            if (scene.rebuilt_tick && !scene.activation_reported && x86emu_read_dword(emu, base + 0x68f) == 1) {
                scene.activation_reported = true;
                std::cout << std::dec << "menu_activate=selected=" << selected << std::endl;
            }
        } else if (!scene.rebuilt_tick && offset == 0x24e0e && ctx.frontend->tracing()) {
            std::cout << std::dec << "menu_activate=selected="
                      << x86emu_read_dword(emu, scene.object_base + 0x69b) << std::endl;
        } else if (offset == 0x24fd3 && ctx.frontend->tracing() &&
                   x86emu_read_word(emu, scene.object_base + offset) == 0x43c7) {
            std::cout << std::dec << "start_handoff_c=stage=" << x.R_EAX << std::endl;
        }
        return false;
    }
    if (scene.rebuilt_tick && offset == 0x4fe70) {
        const auto base = scene.object_base;
        const auto remaining = x86emu_read_dword(emu, base + 0x67b);
        if (remaining && !x86emu_read_dword(emu, base + 0x68f) &&
            !x86emu_read_byte(emu, base + 0xd0a) && !x86emu_read_byte(emu, base + 0xd12) &&
            !x86emu_read_byte(emu, base + 0x148d8)) {
            std::cout << std::dec << "start_idle=round=" << ++scene.idle_rounds
                      << " poll=c-menu-tick scan=0 timer_irqs=" << ctx.timer_interrupts
                      << " demo_remaining=" << remaining << '\n';
        }
    } else if (offset == 0x24e4b) {
        // Only reached after Up, Down and confirm were idle. ZF means Esc was idle too.
        scene.idle_poll = (x.R_EFLG & 0x40) != 0;
    } else if (offset == 0x23206) {
        scene.idle_back_edge = scene.idle_poll;
    } else if (offset == 0x231e1 && scene.idle_back_edge) {
        scene.idle_poll = false;
        scene.idle_back_edge = false;
        const auto scan_code = x86emu_read_byte(emu, scene.object_base + 0x148d8);
        const auto demo_remaining = x86emu_read_dword(emu, scene.object_base + 0x67b);
        const auto changing_scene = x86emu_read_dword(emu, scene.object_base + 0x68f);
        if (scan_code == 0 && demo_remaining && !changing_scene) {
            std::cout << std::dec << "start_idle=round=" << ++scene.idle_rounds
                      << " poll=24e4b back_edge=23206 next=231e1 scan=0 timer_irqs=" << ctx.timer_interrupts
                      << " demo_remaining=" << demo_remaining << '\n';
        }
    }
    return scene.idle_rounds == 2;
}

void observe_logo_retrace(Context& ctx, bool retrace)
{
    auto& scene = *ctx.fade_scene;
    const bool completed = scene.retrace && !retrace;
    scene.retrace = retrace;
    if (!completed) {
        return;
    }
    ++scene.retrace_cycles;
    if (scene.checkpoint == FadeCheckpoint::logo_read || scene.frames_complete()) {
        return;
    }

    const auto* vga = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    std::size_t offset = 0;
    for (auto& frame : scene.frames) {
        const auto record = logo_record(scene, offset);
        if (!record) {
            return;
        }
        const auto* pixels = scene.logo_file.data() + record->pixels;
        const auto record_offset = offset;
        offset = record->pixels + record->size();
        if (frame.palette_changed) {
            continue;
        }
        const auto* anchor = std::find_if(pixels, pixels + record->size(), [](auto pixel) { return pixel != 0; });
        if (anchor == pixels + record->size()) {
            continue;
        }
        for (unsigned y = 0; y + record->height <= 200; ++y) {
            const auto* row = vga + y * record->width;
            if (row[anchor - pixels] != *anchor || !std::equal(pixels, pixels + record->size(), row)) {
                continue;
            }
            // Sample only DAC entries that can change the colors of this logo.
            std::array<bool, 256> used{};
            for (std::size_t i = 0; i < record->size(); ++i) {
                used[row[i] & ctx.video.pixel_mask] = true;
            }
            std::array<std::uint8_t, 256 * 3> colors{};
            for (std::size_t i = 0; i < used.size(); ++i) {
                if (used[i]) {
                    std::copy_n(ctx.video.palette.begin() + i * 3, 3, colors.begin() + i * 3);
                }
            }
            const auto palette = byte_hash(colors.data(), colors.size());
            if (frame.palette && *frame.palette == palette) {
                break;
            }
            std::cout << std::hex << "logo_frame=record=" << record_offset << " vga_offset=" << y * record->width
                      << " palette=" << palette << " pixels=" << byte_hash(row, record->size())
                      << " width=" << std::dec << record->width << " height=" << record->height << '\n';
            if (ctx.frontend && ctx.frontend->tracing()) {
                const auto rgb = vga_rgb(ctx.machine, ctx.video);
                std::cout << std::hex << "logo_rgb=record=" << record_offset
                          << " pixels=" << byte_hash(row, record->size())
                          << " rgb=" << byte_hash(rgb.data() + y * record->width * 3, record->size() * 3)
                          << std::endl;
            }
            frame.palette_changed = frame.palette.has_value();
            frame.palette = palette;
            break;
        }
    }
}

void observe_le_read(x86emu_t* emu, const Dos::FileRead& read, LeTrace& le)
{
    const auto buffer = read.destination;
    if (read.file_offset == 0 && read.bytes >= 0x40 && x86emu_read_word(emu, buffer) == 0x5a4d) {
        le.header_offset = x86emu_read_dword(emu, buffer + 0x3c);
    } else if (le.header_offset && read.file_offset == le.header_offset && read.bytes == 4) {
        le.signature_read = x86emu_read_dword(emu, buffer) == 0x454c;
    } else if (le.signature_read && read.file_offset == le.header_offset + 4 && read.bytes >= 0x80) {
        le.entry_object = x86emu_read_dword(emu, buffer + 0x18 - 4);
        le.entry_offset = x86emu_read_dword(emu, buffer + 0x1c - 4);
        le.stack_object = x86emu_read_dword(emu, buffer + 0x20 - 4);
        le.stack_offset = x86emu_read_dword(emu, buffer + 0x24 - 4);
        le.data_offset = x86emu_read_dword(emu, buffer + 0x80 - 4);
        le.fixup_records = le.header_offset + x86emu_read_dword(emu, buffer + 0x6c - 4);
    } else if (le.data_offset && read.file_offset == le.data_offset && read.bytes && !le.object_base) {
        // The first data page of these LE children belongs to object 1.
        le.page_buffer = buffer;
    } else if (le.fixup_records && read.file_offset == le.fixup_records && read.bytes >= 7 &&
               x86emu_read_word(emu, buffer) == 0x0007 && x86emu_read_byte(emu, buffer + 4) == 1) {
        le.first_fixup = LeTrace::OffsetFixup{x86emu_read_word(emu, buffer + 2),
                                             x86emu_read_word(emu, buffer + 5)};
    }
}

void observe_config_event(const Dos::FileEvent& event, ConfigTrace& config)
{
    auto path = event.path.generic_string();
    std::transform(path.begin(), path.end(), path.begin(), [](unsigned char ch) {
        return ch >= 'a' && ch <= 'z' ? ch - 'a' + 'A' : ch;
    });
    if (path != "WORLDRAL/SETUP/SETUP.CFG") {
        return;
    }
    const char* operation = "";
    switch (event.operation) {
    case Dos::FileOperation::open: operation = "open"; break;
    case Dos::FileOperation::read:
        operation = "read";
        config.read += event.bytes;
        break;
    case Dos::FileOperation::truncate:
        operation = "truncate";
        config.rewriting = true;
        config.written = 0;
        break;
    case Dos::FileOperation::write:
        operation = "write";
        if (config.rewriting) {
            config.written += event.bytes;
        }
        break;
    case Dos::FileOperation::close:
        operation = "close";
        config.closed = config.rewriting && config.written != 0 && config.read != 0;
        config.rewriting = false;
        break;
    }
    std::cout << "cfg_event=" << operation << " handle=" << std::dec << event.handle
              << " bytes=" << event.bytes << " cf=0 path=" << event.path.generic_string() << '\n';
}

std::array<std::uint32_t*, 8> general_registers(x86emu_regs_t& x)
{
    return {&x.R_EAX, &x.R_ECX, &x.R_EDX, &x.R_EBX, &x.R_ESP, &x.R_EBP, &x.R_ESI, &x.R_EDI};
}

void dispatch_protected_interrupt(x86emu_t* emu, std::uint8_t vector)
{
    auto& x = emu->x86;
    const unsigned offset = static_cast<unsigned>(vector) * 8;
    if (offset + 7 > x.R_IDT_LIMIT) {
        throw std::runtime_error("protected interrupt vector is outside the IDT");
    }
    const auto gate = x.R_IDT_BASE + offset;
    const auto low = x86emu_read_dword(emu, gate);
    const auto high = x86emu_read_dword(emu, gate + 4);
    const auto type = (high >> 8) & 0x1f;
    const auto code = static_cast<std::uint16_t>(low >> 16);
    const bool gate32 = type == 0x0e || type == 0x0f;
    if (!(high & 0x8000u) || (!gate32 && type != 0x06 && type != 0x07) ||
        (x.R_CS & 3) != 0 || (code & 3) != 0) {
        throw std::runtime_error("unsupported protected interrupt gate");
    }
    // The IDT gate's width defines the interrupt frame, even in a 16-bit caller.
    const auto push = [&](std::uint32_t value) {
        auto stack = x.R_ESP - (gate32 ? 4 : 2);
        if (ACC_D(x.R_SS_ACC)) {
            x.R_ESP = stack;
        } else {
            x.R_SP = static_cast<std::uint16_t>(stack);
            stack = x.R_SP;
        }
        if (gate32) {
            x86emu_write_dword(emu, x.R_SS_BASE + stack, value);
        } else {
            x86emu_write_word(emu, x.R_SS_BASE + stack, value);
        }
    };
    push(x.R_EFLG);
    push(x.R_CS);
    push(x.R_EIP);
    x.R_EFLG &= ~0x00034100u; // VM, RF, NT, TF
    if (type == 0x06 || type == 0x0e) {
        x.R_EFLG &= ~0x200u; // Interrupt gates clear IF. Trap gates preserve it.
    }
    x86emu_set_seg_register(emu, x.R_CS_SEL, code);
    x.R_EIP = (low & 0xffffu) | (gate32 ? high & 0xffff0000u : 0);
}

bool read_access_rights(x86emu_t* emu)
{
    auto& x = emu->x86;
    const auto instruction = x.R_CS_BASE + x.saved_eip;
    const bool override_size = x86emu_read_byte(emu, instruction) == 0x66;
    const auto opcode = instruction + override_size;
    if (x86emu_read_word(emu, opcode) != 0x020f) {
        return false;
    }
    const auto modrm = x86emu_read_byte(emu, opcode + 2);
    if (modrm < 0xc0) {
        return false;
    }
    const auto regs = general_registers(x);
    const auto selector = *regs[modrm & 7] & 0xffff;
    const auto offset = selector & ~7u;
    const bool local = (selector & 4) != 0;
    const auto base = local ? x.R_LDT_BASE : x.R_GDT_BASE;
    const auto limit = local ? x.R_LDT_LIMIT : x.R_GDT_LIMIT;
    x.R_EFLG &= ~0x40u;
    if ((local || offset != 0) && offset + 7 <= limit) {
        const auto high = x86emu_read_dword(emu, base + offset + 4);
        const auto type = (high >> 8) & 0xf;
        const bool segment = (high & 0x1000) != 0;
        const bool conforming_code = segment && (type & 0xc) == 0xc;
        constexpr auto system_types = 0x1a3e; // TSS, LDT, call and task gates.
        const auto privilege = (high >> 13) & 3;
        const unsigned cpl = x.R_CS & 3u;
        if ((segment || ((system_types >> type) & 1)) &&
            (conforming_code || (privilege >= cpl && privilege >= (selector & 3)))) {
            auto& result = *regs[(modrm >> 3) & 7];
            const bool wide = ACC_D(x.R_CS_ACC) != override_size;
            result = wide ? high & 0x00f0ff00u : (result & 0xffff0000u) | (high & 0xff00u);
            x.R_EFLG |= 0x40;
        }
    }
    x.R_EIP = x.saved_eip + override_size + 3;
    return true;
}

int handle_interrupt(x86emu_t* emu, std::uint8_t vector, unsigned type)
{
    try {
        auto& x = emu->x86;
        if (vector == 6 && (type & 0xff) == INTR_TYPE_FAULT && (x.R_CR0 & 1) &&
            read_access_rights(emu)) {
            return 1; // libx86emu 3.7 leaves LAR unimplemented.
        }
        if (vector == 6 && (type & 0xff) == INTR_TYPE_FAULT && !(x.R_CR0 & 1) && context(emu).fade_scene) {
            const auto opcode = x.R_CS_BASE + x.saved_eip;
            const auto first = x86emu_read_word(emu, opcode);
            // The 16-bit startup probe detects an absent x87 when FNSTCW leaves its sentinel intact.
            if (first == 0xe3db) { // FNINIT
                x.R_EIP = x.saved_eip + 2;
                return 1;
            }
            if (first == 0xd936 && x86emu_read_byte(emu, opcode + 2) == 0x3f) { // FNSTCW SS:[BX]
                x.R_EIP = x.saved_eip + 3;
                return 1;
            }
        }
        if ((type & 0xff) == INTR_TYPE_SOFT && (x.R_CR0 & 1)) {
            auto& ctx = context(emu);
            auto& config = ctx.config;
            if (config && vector == 0x21 && x.R_AH == 0x3e && ACC_D(x.R_CS_ACC) && config->rewriting) {
                config->close_cs = x.R_CS;
                config->close_ip = x.R_EIP;
            }
            if (config && config->rewriting && vector == 0x21 && x.R_AH == 0x40 && ACC_D(x.R_CS_ACC) &&
                ctx.le && ctx.le->object_base) {
                const auto base = *ctx.le->object_base;
                if (x.R_CS_BASE + x.saved_eip - base == 0x10224 && x86emu_read_word(emu, base + 0x10217) == 0xb850) {
                    std::cout << std::dec << "setup_write_c=bytes=" << x.R_ECX << '\n';
                }
            }
            if (vector == 0x21 && x.R_AH == 0x4c && ACC_D(x.R_CS_ACC)) {
                const char* name = ctx.road ? "road" : ctx.scene ? ctx.scene->name :
                                   ctx.start ? "start" : ctx.bigi ? "bigi" : ctx.split ? "split" : "setup";
                std::cout << std::hex << name << "_exit_request="
                          << x.saved_cs << ':' << x.saved_eip
                          << " ax=" << x.R_AX << '\n';
            }
            dispatch_protected_interrupt(emu, vector);
            return 1;
        }
        if ((type & 0xff) == INTR_TYPE_SOFT && !(x.R_CR0 & 1)) {
            const bool via_vector = vector == dos_bridge_interrupt &&
                                    x.saved_cs == dos_vector_segment && x.saved_eip == dos_vector_offset;
            if (vector == 0x21 || via_vector) {
                auto& ctx = context(emu);
                const auto service = x.R_AH;
                transfer_regs(ctx.machine.cpu, emu, false);
                if (ctx.bigi && service == 0x3d) {
                    const auto name = guest_string(ctx.machine, x.R_DX, '\0');
                    if (dos_path_key(name) == "C:/WRF/MUSIC/TRACK19.WAV") {
                        ctx.bigi->music_requested = true;
                        std::cout << "bigi_wav_request=path=" << name << '\n';
                        if (ctx.bigi->stop_at_music) {
                            return 1;
                        }
                    }
                }
                if (const auto status = ctx.dos.interrupt(ctx.machine, 0x21, device_tick(ctx, x.R_TSC))) {
                    ctx.exit_status = *status;
                    const char* name = "setup";
                    if (ctx.road) {
                        name = "road";
                    } else if (ctx.scene) {
                        name = ctx.scene->name;
                    } else if (ctx.start) {
                        name = "start";
                    } else if (ctx.bigi) {
                        name = "bigi";
                    } else if (ctx.split) {
                        name = "split";
                    } else if (ctx.fade_scene) {
                        name = "fade";
                    }
                    std::cout << std::hex << name << "_exit_at="
                              << x.saved_cs << ':' << x.saved_eip
                              << " ah=" << unsigned(service) << " al=" << *status << '\n';
                    x86emu_stop(emu);
                    return 1;
                }
                transfer_regs(ctx.machine.cpu, emu, true);
                if (ctx.le && service == 0x3f && !(x.R_EFLG & 1)) {
                    observe_le_read(emu, ctx.dos.last_read, *ctx.le);
                }
                if (ctx.config && ctx.dos.last_file_event) {
                    observe_config_event(*ctx.dos.last_file_event, *ctx.config);
                }
                if (ctx.fade_scene) {
                    observe_logo_dos(ctx, service, x);
                }
                if (ctx.split && ctx.dos.last_file_event) {
                    observe_split_dos(ctx, *ctx.dos.last_file_event);
                }
                if (ctx.bigi && ctx.dos.last_file_event) {
                    observe_bigi_read(ctx, *ctx.dos.last_file_event);
                }
                if (ctx.start && ctx.dos.last_file_event) {
                    observe_start_read(ctx, *ctx.dos.last_file_event);
                }
                if (ctx.scene && ctx.dos.last_file_event) {
                    if (ctx.scene->program == SceneProgram::hiscore) {
                        observe_hiscore_read(ctx, *ctx.dos.last_file_event);
                    } else {
                        observe_prerace_read(ctx, *ctx.dos.last_file_event);
                    }
                }
                if (ctx.road && ctx.dos.last_file_event) {
                    observe_road_read(ctx, *ctx.dos.last_file_event);
                }
                if (via_vector) {
                    // The real-mode IRET will restore flags from this frame.
                    const auto flags = x.R_SS_BASE + static_cast<std::uint16_t>(x.R_SP + 4);
                    const auto saved = x86emu_read_word(emu, flags);
                    x86emu_write_word(emu, flags, (saved & ~1u) | (x.R_EFLG & 1));
                }
                return 1;
            }
            if (vector == 0x2f && (x.R_AX == 0x4300 || x.R_AX == 0x1687)) {
                // This DOS host has neither an XMS driver nor a DPMI server.
                return 1;
            }
            if (vector == 0x15 && x.R_AH == 0x88) {
                x.R_AX = (context(emu).machine.memory.size() - real_mode_memory_size) / 1024;
                x.R_EFLG &= ~1u;
                return 1;
            }
            if (vector == timer_bridge_interrupt && x.saved_cs == dos_vector_segment &&
                x.saved_eip == timer_vector_offset) {
                constexpr auto bios_ticks = 0x46c;
                x86emu_write_dword(emu, bios_ticks, x86emu_read_dword(emu, bios_ticks) + 1);
                context(emu).pic_in_service &= ~timer_irq;
                return 1;
            }
            if (vector == 0x10) {
                auto& ctx = context(emu);
                transfer_regs(ctx.machine.cpu, emu, false);
                ctx.video.interrupt(ctx.machine);
                transfer_regs(ctx.machine.cpu, emu, true);
                return 1;
            }
            if (context(emu).fade_scene && x86emu_read_dword(emu, vector * 4) != 0) {
                return 0; // Deliver guest-installed real-mode handlers through the IVT.
            }
        }
        std::ostringstream detail;
        detail << std::hex << "INT " << unsigned(vector) << " AX=" << x.R_AX
               << " at " << x.saved_cs << ':' << x.saved_eip
               << " type=" << type << " CR0=" << x.R_CR0
               << " error=" << x.intr_errcode
               << " instruction=" << x.disasm_buf
               << " DS=" << x.R_DS << " SS:ESP=" << x.R_SS << ':' << x.R_ESP << " bytes=";
        for (unsigned i = 0; i < x.instr_len; ++i) {
            detail << std::setw(2) << std::setfill('0') << unsigned(x.instr_buf[i]);
        }
        throw std::runtime_error(detail.str());
    } catch (...) {
        context(emu).failure = std::current_exception();
        x86emu_stop(emu);
        return 1;
    }
}

unsigned handle_memory_io(x86emu_t* emu, std::uint32_t port, std::uint32_t* value, unsigned type)
{
    const auto operation = type & 0xff00;
    if (operation == X86EMU_MEMIO_I || operation == X86EMU_MEMIO_O) {
        if ((port == 0x21 || port == 0xa1) && (type & 0xff) == X86EMU_MEMIO_8) {
            auto& ctx = context(emu);
            auto& mask = port == 0x21 ? ctx.primary_pic_mask : ctx.secondary_pic_mask;
            if (operation == X86EMU_MEMIO_I) {
                *value = mask;
            } else {
                mask = static_cast<std::uint8_t>(*value);
            }
            return 0;
        }
        try {
            if ((type & 0xff) == X86EMU_MEMIO_8) {
                auto& ctx = context(emu);
                const auto now = device_tick(ctx, emu->x86.R_TSC);
                if (ctx.audio && ctx.audio->io(port, operation == X86EMU_MEMIO_O, *value, now, ctx.machine)) {
                    return 0;
                }
                if (ctx.split && operation == X86EMU_MEMIO_O && port == 0x3c8 && (*value & 0xff) == 0) {
                    observe_split_frame(ctx, now, true); // Before a full DAC rewrite.
                }
                if (ctx.video.dac(port, operation == X86EMU_MEMIO_O, *value)) {
                    if (ctx.split && operation == X86EMU_MEMIO_O && port == 0x3c9 && ctx.video.palette_write == 0) {
                        observe_split_frame(ctx, now, true);
                    }
                    return 0;
                }
                auto& pit = ctx.pit;
                if (port == 0x43 && operation == X86EMU_MEMIO_O) {
                    pit.command(*value, now);
                    return 0;
                }
                if (port == 0x40) {
                    if (operation == X86EMU_MEMIO_I) {
                        *value = pit.read(now);
                    } else {
                        pit.write(*value, now);
                    }
                    return 0;
                }
                if (port == 0x3da && operation == X86EMU_MEMIO_I) {
                    constexpr unsigned retrace_ticks = 1200;
                    *value = now % vga_frame_ticks >= vga_frame_ticks - retrace_ticks ? 0x08 : 0;
                    if (ctx.fade_scene) {
                        observe_logo_retrace(ctx, *value != 0);
                    }
                    return 0;
                }
                if (port == 0x20) {
                    if (operation == X86EMU_MEMIO_I) {
                        const auto timer = ctx.pit.irq_at && now >= *ctx.pit.irq_at ? timer_irq : 0;
                        const auto sound = ctx.sound_clock && ctx.audio->irq_requested() ? sound_irq : 0;
                        *value = ctx.pic_read_isr ? ctx.pic_in_service : timer | sound;
                        return 0;
                    }
                    if (*value == 0x20) {
                        ctx.pic_in_service &= ctx.pic_in_service - 1; // Non-specific EOI.
                        return 0;
                    }
                    if (*value == 0x0a || *value == 0x0b) {
                        ctx.pic_read_isr = *value == 0x0b;
                        return 0;
                    }
                }
                if (port == 0x64 && operation == X86EMU_MEMIO_I) {
                    *value = ctx.frontend && ctx.frontend->keyboard_pending() ? 1 : 0;
                    if (!*value && ctx.start && !ctx.start->reference_layout && !ctx.start->rebuilt_tick && ctx.start->menu_drawn &&
                        ctx.start->checkpoint == StartCheckpoint::idle) {
                        std::cout << std::dec << "start_idle=round=" << ++ctx.start->idle_rounds
                                  << " poll=keyboard scan=0\n";
                    }
                    return 0;
                }
                if (port == 0x60 && operation == X86EMU_MEMIO_I) {
                    if (ctx.setup && ctx.setup->keyboard_tick && !ctx.setup->replay.empty() &&
                        ctx.setup->replay.front().tick <= *ctx.setup->keyboard_tick) {
                        *value = ctx.setup->replay.front().byte;
                        ctx.setup->replay.pop_front();
                    } else {
                        *value = ctx.frontend ? ctx.frontend->read_keyboard() : 0;
                    }
                    if (*value == 0x01 && ctx.scene && ctx.scene->hiscore_layout && ctx.scene->displayed &&
                        !ctx.scene->escape_seen && ctx.machine.memory.at(ctx.scene->object_base + 0x824) == 0) {
                        // Remember an unprefixed Esc make; both make and break still reach the guest IRQ.
                        ctx.scene->escape_pending = true;
                    }
                    if (ctx.setup && ctx.setup->keyboard_tick) {
                        if (ctx.frontend->tracing()) {
                            std::cout << std::dec << "setup_key=tick=" << *ctx.setup->keyboard_tick
                                      << std::hex << " scan=" << *value << std::endl;
                        }
                        ctx.setup->keyboard_tick.reset();
                    }
                    if (!*value && ctx.bigi && ctx.bigi->neutral_keyboard) {
                        *value = 0x80;
                    }
                    if (ctx.road && ctx.road->long_drive_seen && *value == 0xc8) {
                        ctx.road->up_break_seen = true;
                    }
                    return 0;
                }
                if (port == 0x201) { // No gameport is attached.
                    if (operation == X86EMU_MEMIO_I) {
                        *value = 0xff;
                    }
                    return 0;
                }
            }
            std::ostringstream detail;
            detail << std::hex << "unsupported port " << port << " type=" << type
                   << " value=" << *value << " at " << emu->x86.saved_cs
                   << ':' << emu->x86.saved_eip << " CS base=" << emu->x86.R_CS_BASE;
            throw std::runtime_error(detail.str());
        } catch (...) {
            context(emu).failure = std::current_exception();
            x86emu_stop(emu);
        }
        return 1;
    }
    auto& ctx = context(emu);
    if (ctx.bigi && operation == X86EMU_MEMIO_W && port >= 0xa0000 && port < 0xafa00) {
        ctx.bigi->vga_written = true;
    }
    if (ctx.start && !ctx.start->reference_layout && operation == X86EMU_MEMIO_W &&
        port == address(conventional_end_segment, screen_width * screen_height - 4) &&
        (type & 0xff) == X86EMU_MEMIO_32) {
        ctx.start->blit_complete = true;
    }
    if (auto& le = ctx.le; le && le->page_buffer && (emu->x86.R_CR0 & 1)) {
        const auto instruction = emu->x86.R_CS_BASE + emu->x86.saved_eip;
        if (operation == X86EMU_MEMIO_R && port == *le->page_buffer) {
            le->copy_instruction = instruction;
        } else if (operation == X86EMU_MEMIO_W && le->copy_instruction == instruction) {
            le->object_base = port;
            le->page_buffer.reset();
        }
    }
    return ctx.memory_io(emu, port, value, type);
}

int check_descriptor(x86emu_t* emu)
{
    const auto& x = emu->x86;
    auto& ctx = context(emu);
    if (ctx.pushed_flags) {
        const auto top = x.R_SS_BASE + x.R_SP;
        x86emu_write_word(emu, top, x86emu_read_word(emu, top) | ctx.pushed_flags);
        ctx.pushed_flags = 0;
    }
    if (!(x.R_CR0 & 1)) {
        const auto next = x.R_CS_BASE + x.R_IP;
        const auto opcode = x86emu_read_byte(emu, next);
        if (opcode == 0x9c || (opcode == 0x66 && x86emu_read_byte(emu, next + 1) == 0x9c)) {
            // libx86emu's PUSHF mask drops IOPL and NT even on a 386 in real mode.
            ctx.pushed_flags = x.R_EFLG & 0x7000;
        }
        if (opcode == 0x0f && x86emu_read_byte(emu, next + 1) == 0x22) {
            const auto modrm = x86emu_read_byte(emu, next + 2);
            if ((modrm & 0xf8) == 0xc0) {
                ctx.cr0_write = ControlWrite{x.R_CS, x.R_EIP, 0x0f2200 | modrm};
            }
        }
    }
    const unsigned offset = x.R_CS & ~7u;
    if (!(x.R_CR0 & 1) || (x.R_CS & 4) || offset == 0 || offset + 7 > x.R_GDT_LIMIT) {
        return 0;
    }
    const auto descriptor = x.R_GDT_BASE + offset;
    const auto low = x86emu_read_dword(emu, descriptor);
    const auto high = x86emu_read_dword(emu, descriptor + 4);
    const auto base = (low >> 16) | ((high & 0xff) << 16) | (high & 0xff000000);
    auto limit = (low & 0xffff) | (high & 0xf0000);
    if (high & 0x800000) {
        limit = (limit << 12) | 0xfff;
    }
    if ((high & 0x9800) != 0x9800 || x.R_CS_BASE != base || x.R_CS_LIMIT != limit) {
        return 0;
    }
    ctx.descriptor_loaded = true;
    return 1;
}

int check_le_entry(x86emu_t* emu)
{
    const auto& x = emu->x86;
    return (x.R_CR0 & 1) && ACC_D(x.R_CS_ACC);
}

void check_fault(const Context& ctx)
{
    if (ctx.failure) {
        std::rethrow_exception(ctx.failure);
    }
}

void step_protected(x86emu_t* emu, const Context& ctx)
{
    x86emu_set_code_handler(emu, nullptr);
    emu->max_instr = emu->x86.R_TSC + 1;
    const auto stopped = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
    check_fault(ctx);
    if (!(stopped & X86EMU_RUN_MAX_INSTR) || !(emu->x86.R_CR0 & 1)) {
        throw std::runtime_error("child did not complete the instruction in protected mode");
    }
}

void run_le_jump(x86emu_t* emu, const Context& ctx)
{
    auto& x = emu->x86;
    x86emu_set_code_handler(emu, check_le_entry);
    emu->max_instr = x.R_TSC + 2'000'000;
    const auto stopped = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
    check_fault(ctx);
    if (!(stopped & X86EMU_RUN_NO_CODE) || !check_le_entry(emu)) {
        std::ostringstream detail;
        detail << std::hex << "PMODE/W child stopped before LE entry at " << x.R_CS << ':' << x.R_EIP;
        throw std::runtime_error(detail.str());
    }

    const auto& le = *ctx.le;
    const auto linear = x.R_CS_BASE + x.R_EIP;
    if (!le.object_base || le.entry_object != 1 || linear != *le.object_base + le.entry_offset) {
        throw std::runtime_error("32-bit entry does not match the mapped LE object and header");
    }
    if (!le.first_fixup ||
        x86emu_read_dword(emu, *le.object_base + le.first_fixup->source) !=
            *le.object_base + le.first_fixup->target) {
        throw std::runtime_error("first LE offset fixup does not match the relocated object");
    }
    const auto opcode = x86emu_read_byte(emu, linear);
    if (opcode != 0xe9) {
        throw std::runtime_error("expected an unprefixed JMP rel32 at the LE entry");
    }
    const auto displacement = x86emu_read_dword(emu, linear + 1);
    const auto destination = x.R_EIP + 5 + displacement;
    const auto cs = x.R_CS;
    std::cout << "le_object=" << le.entry_object << " base=" << *le.object_base
              << " entry_offset=" << le.entry_offset << '\n'
              << "le_fixup=" << le.first_fixup->source << " target=" << le.first_fixup->target
              << " value=" << *le.object_base + le.first_fixup->target << '\n'
              << "le_entry=" << cs << ':' << x.R_EIP << " cs_base=" << x.R_CS_BASE
              << " cr0=" << x.R_CR0 << " code_bits=32\n"
              << "le_stack=" << x.R_SS << ':' << x.R_ESP << " ss_base=" << x.R_SS_BASE
              << " object=" << le.stack_object << " offset=" << le.stack_offset << '\n'
              << "le_jump=opcode=" << opcode << " rel32=" << displacement << '\n';
    step_protected(emu, ctx);
    if (x.R_CS != cs || x.R_EIP != destination || !ACC_D(x.R_CS_ACC)) {
        throw std::runtime_error("JMP did not reach its rel32 destination in the LE code segment");
    }
    std::cout << "le_next=" << x.R_CS << ':' << x.R_EIP
              << " object_offset=" << x.R_CS_BASE + x.R_EIP - *le.object_base << '\n';
}

bool returned_from_config_close(const x86emu_regs_t& x, const ConfigTrace& config)
{
    return config.closed && x.R_CS == config.close_cs && x.R_EIP == config.close_ip &&
           (x.R_CR0 & 1) && ACC_D(x.R_CS_ACC);
}

int check_protected_progress(x86emu_t* emu)
{
    auto& ctx = context(emu);
    const auto& x = emu->x86;
    auto& sound = ctx.sound_clock;
    if (sound && sound->enter_tick && x.R_CS == sound->code_segment && (x.R_CR0 & 1) &&
        ACC_D(x.R_CS_ACC) && x.R_CS_BASE + x.R_EIP == sound->irq_return_address) {
        // Keep device time fixed while the instruction-counted guest mixes an IRQ7 block.
        sound->work_ticks += x.R_TSC - *sound->enter_tick;
        sound->enter_tick.reset();
    }
    if (ctx.setup) {
        observe_setup_frame(ctx, x);
    }
    if (ctx.config && returned_from_config_close(x, *ctx.config)) {
        return 1;
    }
    if (ctx.split) {
        observe_split_frame(ctx, x.R_TSC);
    }
    if (ctx.bigi) {
        if (ctx.bigi->stop_at_music && ctx.bigi->music_requested) {
            return 1;
        }
        observe_bigi_frame(ctx, x.R_TSC);
        auto& scene = *ctx.bigi;
        if (scene.timeline.output.is_open()) {
            observe_vga_timeline(scene.timeline, ctx, x.R_TSC);
            if (x.R_CS == scene.code_segment && (x.R_CR0 & 1) && ACC_D(x.R_CS_ACC)) {
                const auto offset = x.R_CS_BASE + x.R_EIP - scene.object_base;
                if ((offset == 0x6b85e || offset == 0x6b884) &&
                    x86emu_read_word(emu, scene.object_base + offset) == 0xdbb9) {
                    std::cout << "bigi_copy_c=" << (offset == 0x6b85e ? "in" : "out") << '\n';
                }
            }
        }
    }
    if (ctx.start && observe_start_progress(emu, ctx)) {
        return 1;
    }
    if (ctx.scene) {
        if (ctx.scene->timeline.output.is_open()) {
            observe_vga_timeline(ctx.scene->timeline, ctx, device_tick(ctx, x.R_TSC));
        }
        if (ctx.scene->program == SceneProgram::hiscore) {
            observe_hiscore_progress(ctx, emu->x86);
        } else {
            observe_prerace_progress(emu, ctx);
        }
    }
    if (ctx.road && observe_road_progress(emu, ctx)) {
        return 1;
    }
    const auto now = device_tick(ctx, x.R_TSC);
    if (sound && now >= ctx.audio->next_block_tick()) {
        ctx.audio->finish(now, ctx.machine);
    }
    if ((x.R_EFLG & 0x200) && (x.R_CR0 & 1) && (!sound || !sound->enter_tick)) {
        const auto& irq_at = ctx.pit.irq_at;
        if (irq_at && now >= *irq_at && !(ctx.primary_pic_mask & timer_irq) &&
            !(ctx.pic_in_service & timer_irq)) {
            ctx.pic_dispatch = timer_irq;
        } else if (sound && ctx.audio->irq_requested() && !(ctx.primary_pic_mask & sound_irq) &&
                   !ctx.pic_in_service) {
            ctx.pic_dispatch = sound_irq;
        } else if (ctx.setup && !(ctx.primary_pic_mask & keyboard_irq) && !ctx.pic_in_service) {
            const auto& replay = ctx.setup->replay;
            if ((!replay.empty() && x.R_TSC >= replay.front().tick) || ctx.frontend->keyboard_pending()) {
                ctx.pic_dispatch = keyboard_irq;
            }
        }
    }
    return ctx.pic_dispatch != 0;
}

void deliver_pic_interrupt(x86emu_t* emu, Context& ctx)
{
    const auto irq = std::exchange(ctx.pic_dispatch, 0u);
    ctx.pic_in_service |= irq;
    if (irq == timer_irq) {
        ctx.pit.interrupt_delivered(device_tick(ctx, emu->x86.R_TSC));
        ++ctx.timer_interrupts;
        dispatch_protected_interrupt(emu, 0x08);
    } else if (irq == keyboard_irq) {
        ctx.setup->keyboard_tick = emu->x86.R_TSC;
        dispatch_protected_interrupt(emu, 0x09);
    } else {
        auto& sound = *ctx.sound_clock;
        sound.enter_tick = emu->x86.R_TSC;
        dispatch_protected_interrupt(emu, 0x0f);
        if (++sound.interrupts <= 3 && ctx.road && ctx.road->checks_audio()) {
            std::cout << "road_irq=7 count=" << std::dec << sound.interrupts
                      << std::hex << " entry=" << emu->x86.R_CS << ':' << emu->x86.R_EIP << '\n';
        }
    }
}

void install_real_mode_vector(RealMode& machine, unsigned vector, std::uint16_t offset,
                              std::uint8_t interrupt)
{
    const auto handler = address(dos_vector_segment, offset);
    machine.memory[handler] = 0xcd;
    machine.memory[handler + 1] = interrupt;
    machine.memory[handler + 2] = 0xcf;
    const auto entry = vector * 4;
    machine.memory[entry] = offset & 0xff;
    machine.memory[entry + 1] = offset >> 8;
    machine.memory[entry + 2] = dos_vector_segment & 0xff;
    machine.memory[entry + 3] = dos_vector_segment >> 8;
}

using GuestCpu = std::unique_ptr<x86emu_t, decltype(&x86emu_done)>;

GuestCpu start_guest_cpu(Context& ctx)
{
    GuestCpu owner(x86emu_new(0, 0), &x86emu_done);
    auto* emu = owner.get();
    if (!emu) {
        throw std::runtime_error("cannot initialize x86 execution for DOS child");
    }
    auto& machine = ctx.machine;
    ctx.memory_io = emu->memio;
    emu->_private = &ctx;
    for (std::size_t page = 0; page < machine.memory.size(); page += X86EMU_PAGE_SIZE) {
        x86emu_set_page(emu, page, machine.memory.data() + page);
        x86emu_set_perm(emu, page, page + X86EMU_PAGE_SIZE - 1, X86EMU_PERM_RWX | X86EMU_PERM_VALID);
    }
    transfer_regs(machine.cpu, emu, true);
    // DOS starts an EXE with interrupts enabled.
    emu->x86.R_EFLG |= 0x200;
    x86emu_set_intr_handler(emu, handle_interrupt);
    x86emu_set_memio_handler(emu, handle_memory_io);
    return owner;
}

int check_fade_scene(x86emu_t* emu)
{
    const auto& scene = *context(emu).fade_scene;
    return scene.open_error ||
           (scene.checkpoint == FadeCheckpoint::logo_read && logo_record(scene, 0)) ||
           (scene.checkpoint == FadeCheckpoint::logo_frames && scene.frames_complete());
}

GuestCpu start_pmode_child(Context& ctx, bool run_le)
{
    auto& machine = ctx.machine;
    // Give the guest 16 MiB of RAM and a PC starting with A20 enabled.
    machine.memory.resize(16 * real_mode_memory_size);
    // PMODE/W saves and calls the original DOS vector through its real-mode bridge.
    install_real_mode_vector(machine, 0x21, dos_vector_offset, dos_bridge_interrupt);
    install_real_mode_vector(machine, 0x08, timer_vector_offset, timer_bridge_interrupt);
    if (run_le) {
        ctx.le.emplace();
    }
    auto owner = start_guest_cpu(ctx);
    auto* emu = owner.get();
    x86emu_set_code_handler(emu, check_descriptor);
    emu->max_instr = 2'000'000;
    run_guest(emu, ctx);
    check_fault(ctx);
    if (!ctx.descriptor_loaded || !ctx.cr0_write) {
        throw std::runtime_error("PMODE/W stopped before loading a protected-mode CS descriptor");
    }
    auto& x = emu->x86;
    const auto before = x.R_EIP;
    const auto cs = x.R_CS;
    const auto opcode = x86emu_read_byte(emu, x.R_CS_BASE + before);
    std::cout << std::hex << "pe_write=" << ctx.cr0_write->cs << ':' << ctx.cr0_write->ip
              << " opcode=" << std::setw(6) << std::setfill('0') << ctx.cr0_write->instruction
              << "\nprotected_cr0=" << x.R_CR0
              << "\nprotected_gdt=" << x.R_GDT_BASE << ':' << x.R_GDT_LIMIT
              << "\nprotected_cs=" << cs << " base=" << x.R_CS_BASE
              << " limit=" << x.R_CS_LIMIT << " access=" << x.R_CS_ACC
              << "\nprotected_instruction=" << cs << ':' << before << " opcode=" << opcode
              << " ds=" << x.R_DS << " sp=" << x.R_SP << '\n';

    step_protected(emu, ctx);
    std::cout << "protected_next=" << x.R_CS << ':' << x.R_EIP << " ds=" << x.R_DS
              << " sp=" << x.R_SP << '\n';
    if (run_le) {
        run_le_jump(emu, ctx);
    }
    return owner;
}

} // namespace

std::optional<unsigned> run_setup(RealMode& machine, Dos& dos, VideoBios& video,
                                  SetupCheckpoint checkpoint, Frontend* frontend)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.frontend = frontend;
    const auto owner = start_pmode_child(ctx, checkpoint != SetupCheckpoint::protected_instruction);
    auto* emu = owner.get();
    const auto& x = emu->x86;
    const bool interactive = checkpoint == SetupCheckpoint::interactive;
    if (interactive) {
        ctx.setup = SetupScene{x.R_CS, *ctx.le->object_base, std::getenv("WRF_SETUP_FRAME_PREFIX")};
        if (const auto* path = std::getenv("WRF_SETUP_KEY_REPLAY")) {
            std::ifstream keys(path);
            SetupScene::Scan scan{};
            auto& replay = ctx.setup->replay;
            while (keys >> std::dec >> scan.tick >> std::hex >> scan.byte) {
                if (scan.byte == 0 || scan.byte > 0xff || (!replay.empty() && scan.tick <= replay.back().tick)) {
                    throw std::runtime_error("invalid SETUP keyboard replay");
                }
                replay.push_back(scan);
            }
            if (!keys.eof() || replay.empty()) {
                throw std::runtime_error("could not load the SETUP keyboard replay");
            }
        }
    }
    if (checkpoint == SetupCheckpoint::config_write || checkpoint == SetupCheckpoint::terminate || interactive) {
        ctx.config.emplace();
        emu->max_instr = interactive ? std::numeric_limits<std::uint64_t>::max() : x.R_TSC + 5'000'000;
        x86emu_set_code_handler(emu, check_protected_progress);
        unsigned stop;
        for (;;) {
            stop = run_guest(emu, ctx);
            check_fault(ctx);
            if (ctx.exit_status) {
                if (checkpoint != SetupCheckpoint::config_write) {
                    if (interactive) {
                        if (!ctx.setup->replay.empty()) {
                            throw std::runtime_error("SETUP exited before consuming its keyboard replay");
                        }
                        frontend->pause_input();
                    }
                    return ctx.exit_status;
                }
                throw std::runtime_error("SETUP terminated before completing the config rewrite");
            }
            if (!(stop & X86EMU_RUN_NO_CODE)) {
                break;
            }
            if (!ctx.pic_dispatch) {
                if (!ctx.config) {
                    break;
                }
                const auto& config = *ctx.config;
                if (!returned_from_config_close(x, config)) {
                    break;
                }
                if (x.R_EFLG & 1) {
                    throw std::runtime_error("SETUP received an error when closing the rewritten config");
                }
                std::cout << std::dec << "cfg_complete=read=" << config.read
                          << " written=" << config.written << " timer_irqs=" << ctx.timer_interrupts
                          << " cf=0 resumed=" << std::hex << x.R_CS << ':' << x.R_EIP << '\n';
                if (checkpoint == SetupCheckpoint::config_write) {
                    return {};
                }
                if (interactive) {
                    ctx.config->closed = false;
                } else {
                    ctx.config.reset();
                }
                continue;
            }
            deliver_pic_interrupt(emu, ctx);
        }
        std::ostringstream detail;
        detail << std::hex << "SETUP stopped "
               << (ctx.config ? "before closing the rewritten config at " : "before DOS termination at ")
               << x.R_CS << ':' << x.R_EIP << " reason=" << stop << " CR0=" << x.R_CR0
               << " flags=" << x.R_EFLG << " opcode=" << x86emu_read_byte(emu, x.R_CS_BASE + x.R_EIP);
        throw std::runtime_error(detail.str());
    }
    return {};
}

unsigned run_split(RealMode& machine, Dos& dos, VideoBios& video, Frontend* frontend)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.frontend = frontend;
    ctx.split.emplace();
    const auto owner = start_pmode_child(ctx, true);
    ctx.le.reset();
    auto* emu = owner.get();
    const auto& x = emu->x86;
    x86emu_set_code_handler(emu, check_protected_progress);
    emu->max_instr = x.R_TSC + 30'000'000;
    unsigned stop;
    for (;;) {
        stop = run_guest(emu, ctx);
        check_fault(ctx);
        if (ctx.exit_status) {
            observe_split_frame(ctx, x.R_TSC, true);
            if (*ctx.exit_status == 0 && ctx.split->captured.empty()) {
                throw std::runtime_error("SPLIT exited before the logo reached the framebuffer");
            }
            if (!ctx.split->captured.empty()) {
                report_split_frame(ctx);
            }
            std::cout << std::dec << "split_timer_irqs=" << ctx.timer_interrupts << '\n';
            return *ctx.exit_status;
        }
        if (!(stop & X86EMU_RUN_NO_CODE) || !ctx.pic_dispatch) {
            break;
        }
        deliver_pic_interrupt(emu, ctx);
    }
    std::ostringstream detail;
    detail << std::hex << "SPLIT stopped before DOS termination at " << x.R_CS << ':' << x.R_EIP
           << " reason=" << stop << " bytes=" << ctx.split->raw.size() << " timer_irqs=" << ctx.timer_interrupts;
    throw std::runtime_error(detail.str());
}

std::optional<unsigned> run_bigi(RealMode& machine, Dos& dos, VideoBios& video, bool stop_at_music,
                                 Frontend* frontend, bool playback)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.frontend = frontend;
    auto& scene = ctx.bigi.emplace();
    auto& audio = ctx.audio.emplace();
    scene.stop_at_music = stop_at_music;
    scene.frame_path = std::getenv("WRF_BIGI_FRAME");
    scene.neutral_keyboard = playback || std::getenv("WRF_BIGI_NO_SKIP") != nullptr;
    open_output(scene.timeline.output, "WRF_BIGI_VIDEO");
    std::ofstream capture;
    open_output(capture, "WRF_BIGI_FULL_PCM");
    if (capture.is_open()) {
        ctx.audio_capture = &capture;
    }
    AudioOutput output;
    if (playback) {
        ctx.audio_output = &output;
    }
    if (ctx.audio_capture || ctx.audio_output) {
        audio.enable_capture();
    }
    scene.inherited_frame = byte_hash(machine.memory.data() + address(conventional_end_segment, 0), 320 * 200);
    const auto owner = start_pmode_child(ctx, true);
    auto* emu = owner.get();
    const auto& x = emu->x86;
    scene.code_segment = x.R_CS;
    scene.object_base = *ctx.le->object_base;
    ctx.le.reset();
    if (playback) {
        frontend->scene_ready("bigi");
    }
    x86emu_set_code_handler(emu, check_protected_progress);
    emu->max_instr = x.R_TSC + 170'000'000;
    unsigned stop;
    for (;;) {
        stop = run_guest(emu, ctx);
        check_fault(ctx);
        if (stop_at_music && scene.music_requested && scene.background_bytes && scene.title_bytes) {
            return {};
        }
        if (ctx.exit_status && !stop_at_music) {
            drain_audio(ctx, x.R_TSC);
            audio.print_trace(std::cout);
            if (*ctx.exit_status == 0 && (!scene.displayed || !scene.wav_bytes || !audio.has_played())) {
                throw std::runtime_error("BIGI exited before the frame and WAV transfer were verified");
            }
            if (scene.frame_path && !scene.frame.empty()) {
                write_rgb_capture(scene.frame_path, scene.frame);
                std::cout << std::hex << "bigi_capture=width=320 height=200 pixels=" << scene.capture_pixels
                          << " palette=" << scene.capture_palette
                          << " rgb=" << byte_hash(scene.frame.data(), scene.frame.size()) << '\n';
            }
            if (const auto* path = std::getenv("WRF_BIGI_PCM")) {
                std::ofstream output;
                output.exceptions(std::ios::failbit | std::ios::badbit);
                output.open(path, std::ios::binary);
                audio.write_dma_prefix(output);
                output.close();
            }
            close_vga_timeline(scene.timeline, "bigi", x.R_TSC, audio);
            if (playback) {
                frontend->pause_input();
                output.finish();
                if (frontend->tracing()) {
                    output.print_trace(std::cout);
                }
            }
            return ctx.exit_status;
        }
        if (!(stop & X86EMU_RUN_NO_CODE) || !ctx.pic_dispatch) {
            break;
        }
        deliver_pic_interrupt(emu, ctx);
    }
    std::ostringstream detail;
    detail << std::hex << "BIGI stopped before its checkpoint at " << x.R_CS << ':' << x.R_EIP
           << " reason=" << stop << " background_bytes=" << scene.background_bytes
           << " title_bytes=" << scene.title_bytes << " wav_bytes=" << scene.wav_bytes;
    throw std::runtime_error(detail.str());
}

std::optional<unsigned> run_start(RealMode& machine, Dos& dos, VideoBios& video,
                                  StartCheckpoint checkpoint, Frontend* frontend)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.frontend = frontend;
    ctx.audio.emplace();
    const auto owner = start_pmode_child(ctx, true);
    auto* emu = owner.get();
    const auto& x = emu->x86;
    ctx.start = StartScene{checkpoint, x.R_CS, *ctx.le->object_base, {}};
    ctx.start->reference_layout = ctx.le->entry_offset == 0x708;
    const auto tick = ctx.start->object_base + 0x4fe70;
    ctx.start->rebuilt_tick = x86emu_read_byte(emu, tick) == 0xe9 && x86emu_read_dword(emu, tick + 1) == 0x001014b5;
    ctx.start->capture_prefix = std::getenv("WRF_START_FRAME_PREFIX");
    ctx.le.reset();
    const auto& scene = *ctx.start;
    x86emu_set_code_handler(emu, check_protected_progress);
    emu->max_instr = checkpoint == StartCheckpoint::interactive ?
                     std::numeric_limits<std::uint64_t>::max() : x.R_TSC + 8'000'000;
    unsigned stop;
    for (;;) {
        stop = run_guest(emu, ctx);
        check_fault(ctx);
        if ((checkpoint == StartCheckpoint::menu && scene.menu_drawn) ||
            (checkpoint == StartCheckpoint::idle && scene.idle_rounds == 2)) {
            std::cout << "start_checkpoint=" << (checkpoint == StartCheckpoint::idle ? "idle" : "menu")
                      << std::hex << " object_offset=" << x.R_CS_BASE + x.R_EIP - scene.object_base << '\n';
            return {};
        }
        if (checkpoint == StartCheckpoint::interactive && ctx.exit_status) {
            frontend->pause_input();
            return ctx.exit_status;
        }
        if (ctx.exit_status || !(stop & X86EMU_RUN_NO_CODE) || !ctx.pic_dispatch) {
            break;
        }
        deliver_pic_interrupt(emu, ctx);
    }
    std::ostringstream detail;
    detail << std::hex << "START stopped before its checkpoint at " << x.R_CS << ':' << x.R_EIP
           << " reason=" << stop << " background_bytes=" << scene.background.size()
           << " idle_rounds=" << scene.idle_rounds;
    if (ctx.exit_status) {
        detail << " exit=" << *ctx.exit_status;
    }
    throw std::runtime_error(detail.str());
}

unsigned run_scene(RealMode& machine, Dos& dos, VideoBios& video, SceneProgram program, Frontend* frontend,
                   bool playback)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.frontend = frontend;
    auto& audio = ctx.audio.emplace();
    const char* name = program == SceneProgram::hiscore ? "hiscore" :
                       program == SceneProgram::intro2 ? "intro2" : "boink";
    ctx.scene = ProtectedScene{program, name};
    auto& scene = *ctx.scene;
    const bool boink = program == SceneProgram::boink;
    const bool play_scene = boink && (playback || std::getenv("WRF_BOINK_PLAYBACK"));
    std::ofstream capture;
    AudioOutput output;
    if (boink) {
        audio.enable_irq();
        open_output(scene.timeline.output, "WRF_BOINK_VIDEO");
        open_output(scene.blits, "WRF_BOINK_BLITS");
        open_output(capture, "WRF_BOINK_PCM");
        if (capture.is_open()) {
            ctx.audio_capture = &capture;
        }
        if (play_scene) {
            ctx.audio_output = &output;
        }
        if (ctx.audio_capture || ctx.audio_output) {
            audio.enable_capture();
        }
    }
    const auto owner = start_pmode_child(ctx, true);
    auto* emu = owner.get();
    const auto& x = emu->x86;
    scene.code_segment = x.R_CS;
    scene.object_base = *ctx.le->object_base;
    if (program == SceneProgram::hiscore) {
        const auto base = scene.object_base;
        const auto entry = base + 0x22bc2;
        // Both images retain the old update bytes. Select the active scene via its entry redirect.
        if (x86emu_read_byte(emu, entry) == 0xe9 && x86emu_read_dword(emu, entry + 1) == 0x0012cc59 &&
            x86emu_read_word(emu, base + 0x150cce) == 0xbb80 &&
            x86emu_read_dword(emu, base + 0x150cd0) == 0x903 &&
            x86emu_read_word(emu, base + rebuilt_hiscore.escape_branch) == 0x0c74) {
            scene.hiscore_layout = &rebuilt_hiscore;
        } else if (x86emu_read_byte(emu, entry) == 0xe8 && x86emu_read_dword(emu, entry + 1) == 0xffff1c51 &&
                   x86emu_read_word(emu, base + 0x45b1a) == 0x3d80 &&
                   x86emu_read_word(emu, base + reference_hiscore.escape_branch) == 0x0f74) {
            scene.hiscore_layout = &reference_hiscore;
        }
    }
    if (boink) {
        auto irq_return = scene.object_base + 0x58e24;
        constexpr std::uint32_t boink_c_magic = 0x314f4257; // "WBO1" after the LE entry JMP.
        if (ctx.le->entry_offset == 0 && x86emu_read_dword(emu, scene.object_base + 5) == boink_c_magic) {
            const auto blit = x86emu_read_dword(emu, scene.object_base + 9);
            irq_return = x86emu_read_dword(emu, scene.object_base + 13);
            if (blit < scene.object_base || blit >= machine.memory.size() || irq_return < scene.object_base ||
                irq_return >= machine.memory.size() || x86emu_read_byte(emu, irq_return) != 0xcf) {
                throw std::runtime_error("invalid BOINK C checkpoint record");
            }
            scene.rebuilt_blit_return = blit - scene.object_base;
            std::cout << "boink_rebuild=1\n";
        }
        ctx.sound_clock = SoundClock{x.R_CS, irq_return};
    }
    if (program == SceneProgram::intro2) {
        scene.capture_prefix = std::getenv("WRF_INTRO2_FRAME_PREFIX");
    }
    ctx.le.reset();
    x86emu_set_code_handler(emu, check_protected_progress);
    emu->max_instr = x.R_TSC + 120'000'000;
    unsigned stop;
    for (;;) {
        stop = run_guest(emu, ctx);
        check_fault(ctx);
        if (ctx.exit_status) {
            if (boink) {
                drain_audio(ctx, x.R_TSC);
                if (capture.is_open() || scene.timeline.output.is_open() || play_scene) {
                    audio.print_trace(std::cout, scene.name);
                }
                if (scene.timeline.output.is_open()) {
                    const auto& sound = *ctx.sound_clock;
                    std::cout << std::dec << "boink_mixer_irqs=" << sound.interrupts
                              << " work_ticks=" << sound.work_ticks << '\n';
                }
                close_vga_timeline(scene.timeline, scene.name, device_tick(ctx, x.R_TSC), audio);
                if (play_scene) {
                    output.finish();
                    if (frontend && frontend->tracing()) {
                        output.print_trace(std::cout);
                    }
                }
            }
            if (frontend) {
                frontend->pause_input();
            }
            return *ctx.exit_status;
        }
        if (!(stop & X86EMU_RUN_NO_CODE) || !ctx.pic_dispatch) {
            break;
        }
        deliver_pic_interrupt(emu, ctx);
    }
    std::ostringstream detail;
    detail << std::hex << scene.name << " stopped before DOS termination at " << x.R_CS << ':' << x.R_EIP
           << " reason=" << stop;
    if (program == SceneProgram::hiscore) {
        detail << " score_bytes=" << scene.score_bytes;
    }
    throw std::runtime_error(detail.str());
}

int run_road(RealMode& machine, Dos& dos, VideoBios& video, RoadCheckpoint checkpoint, Frontend* frontend)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.frontend = frontend;
    auto& audio = ctx.audio.emplace();
    audio.enable_output();
    const auto owner = start_pmode_child(ctx, true);
    auto* emu = owner.get();
    const auto& x = emu->x86;
    ctx.road = RoadScene{checkpoint, x.R_CS, *ctx.le->object_base};
    ctx.sound_clock = SoundClock{x.R_CS, ctx.road->object_base + 0x88e24};
    ctx.le.reset();
    AudioOutput output;
    if (checkpoint == RoadCheckpoint::interactive || checkpoint == RoadCheckpoint::audio_playback ||
        checkpoint == RoadCheckpoint::acceptance) {
        ctx.audio_output = &output;
    }
    std::ofstream capture;
    if (ctx.road->checks_audio()) {
        if (const auto* path = std::getenv("WRF_ROAD_PCM")) {
            capture.exceptions(std::ios::failbit | std::ios::badbit);
            capture.open(path, std::ios::binary);
            ctx.audio_capture = &capture;
        }
    }
    x86emu_set_code_handler(emu, check_protected_progress);
    emu->max_instr = checkpoint == RoadCheckpoint::interactive ?
                     std::numeric_limits<std::uint64_t>::max() : x.R_TSC + 180'000'000;
    unsigned stop;
    for (;;) {
        stop = run_guest(emu, ctx);
        check_fault(ctx);
        if (ctx.road->stop) {
            drain_audio(ctx, x.R_TSC);
            if (checkpoint == RoadCheckpoint::ready) {
                if (const auto* path = std::getenv("WRF_ROAD_READY_FRAME")) {
                    const auto rgb = vga_rgb(machine, video);
                    write_rgb_capture(path, {rgb.begin(), rgb.end()});
                }
            }
            if (frontend && frontend->has_window()) {
                frontend->refresh(machine, video);
            }
            if (ctx.road->checks_audio()) {
                if (capture.is_open()) {
                    capture.close();
                }
                audio.print_road_trace(std::cout);
                std::cout << "road_mixer_calls=" << std::dec << ctx.road->mixers
                          << " irqs=" << ctx.sound_clock->interrupts << '\n';
                if (ctx.audio_output) {
                    output.finish();
                    output.print_trace(std::cout);
                }
            }
            const auto* name = ctx.road->checks_audio() ? "audio" :
                               checkpoint == RoadCheckpoint::ready ? "ready" : "controls";
            std::cout << "road_checkpoint=" << name
                      << std::hex << " object_offset=" << x.R_CS_BASE + x.R_EIP - ctx.road->object_base
                      << std::endl;
            return 0;
        }
        if (ctx.exit_status && checkpoint == RoadCheckpoint::interactive) {
            drain_audio(ctx, x.R_TSC);
            output.finish();
            return static_cast<int>(*ctx.exit_status);
        }
        if (ctx.exit_status || !(stop & X86EMU_RUN_NO_CODE) || !ctx.pic_dispatch) {
            break;
        }
        deliver_pic_interrupt(emu, ctx);
    }
    std::ostringstream detail;
    detail << std::hex << "ROAD stopped before its checkpoint at " << x.R_CS << ':' << x.R_EIP
           << " reason=" << stop;
    if (ctx.exit_status) {
        detail << " exit=" << *ctx.exit_status;
    }
    throw std::runtime_error(detail.str());
}

std::optional<unsigned> run_fade(RealMode& machine, Dos& dos, VideoBios& video,
                                 FadeCheckpoint checkpoint, Frontend* frontend)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.frontend = frontend;
    ctx.fade_scene.emplace(FadeScene{checkpoint, {}});
    const auto owner = start_guest_cpu(ctx);
    auto* emu = owner.get();
    const auto& x = emu->x86;
    if (checkpoint == FadeCheckpoint::first_instruction) {
        const auto base = address(x.R_DS + psp_paragraphs, 0);
        const auto entry = address(x.R_CS, x.R_IP);
        const auto cs = x.R_CS;
        const auto image_end = base + dos.last_exec.image_size;
        if ((x.R_CR0 & 1) || entry < base || entry + 3 > image_end || x86emu_read_byte(emu, entry) != 0xe9) {
            throw std::runtime_error("unexpected uncompressed FADE entry instruction");
        }
        const auto target = static_cast<std::uint16_t>(x.R_IP + 3 + x86emu_read_word(emu, entry + 1));
        std::cout << std::hex << "fade_entry_image=" << byte_hash(machine.memory.data() + base, dos.last_exec.image_size)
                  << " bytes=" << dos.last_exec.image_size;
        if (dos.last_exec.first_relocation) {
            std::cout << " first_relocated_word=" << x86emu_read_word(emu, base + *dos.last_exec.first_relocation);
        }
        std::cout << '\n';
        emu->max_instr = x.R_TSC + 1;
        const auto stopped = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
        check_fault(ctx);
        if (!(stopped & X86EMU_RUN_MAX_INSTR) || (x.R_CR0 & 1) || x.R_CS != cs ||
            x.R_IP != target || address(cs, target) < base || address(cs, target) >= image_end) {
            throw std::runtime_error("FADE did not execute its entry JMP in real mode");
        }
        std::cout << "fade_entry_next=" << x.R_CS << ':' << x.R_IP << " pe=0" << '\n';
        return {};
    }

    x86emu_set_code_handler(emu, check_fade_scene);
    // FADE's embedded software floating-point path calls an interrupt for each operation.
    emu->max_instr = x.R_TSC + 700'000'000;
    const auto scene_stop = run_guest(emu, ctx);
    check_fault(ctx);
    const auto& scene = *ctx.fade_scene;
    if (scene.open_error) {
        throw std::runtime_error("FADE could not open LOGO.DAT");
    }
    std::cout << "fade_retrace_cycles=" << std::dec << scene.retrace_cycles << '\n';
    if (checkpoint == FadeCheckpoint::terminate && ctx.exit_status) {
        return ctx.exit_status;
    }
    if ((scene_stop & X86EMU_RUN_NO_CODE) && check_fade_scene(emu)) {
        transfer_regs(machine.cpu, emu, false);
        return {};
    }
    std::ostringstream detail;
    detail << std::hex << "FADE stopped before reaching its scene checkpoint at " << x.R_CS << ':' << x.R_EIP
           << " reason=" << scene_stop << " logo_bytes=" << scene.logo_file.size();
    throw std::runtime_error(detail.str());
}
