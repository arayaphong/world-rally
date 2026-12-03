#include "protected_mode.h"
#include "mz.h"
#include "sound_blaster.h"

#include <x86emu.h>

#include <algorithm>
#include <exception>
#include <iomanip>
#include <iostream>
#include <memory>
#include <sstream>
#include <stdexcept>

namespace {

constexpr std::uint16_t dos_vector_segment = 0xf000;
constexpr std::uint16_t dos_vector_offset = 0x0100;
constexpr std::uint8_t dos_bridge_interrupt = 0xf1;
constexpr std::uint16_t timer_vector_offset = 0x0110;
constexpr std::uint8_t timer_bridge_interrupt = 0xf2;
constexpr unsigned vga_frame_ticks = 17'045;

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

struct FadeTrace {
    std::uint16_t relocated_cs;
    std::optional<std::uint16_t> relocated_ip;
    std::uint32_t relocated_instruction = 0;
    std::optional<std::uint16_t> jump_ip;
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
    bool displayed = false;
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
};

struct StartScene {
    bool wait_for_input;
    std::uint16_t code_segment;
    std::uint32_t object_base;
    std::vector<std::uint8_t> background;
    bool menu_drawn = false;
    bool idle_poll = false;
    bool idle_back_edge = false;
    unsigned idle_rounds = 0;
};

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
    bool timer_in_service = false;
    bool timer_pending = false;
    unsigned timer_interrupts = 0;
    std::optional<ConfigTrace> config = std::nullopt;
    std::optional<unsigned> exit_status = std::nullopt;
    std::optional<FadeTrace> fade = std::nullopt;
    std::optional<FadeScene> fade_scene = std::nullopt;
    std::optional<SplitScene> split = std::nullopt;
    std::optional<BigiScene> bigi = std::nullopt;
    std::optional<StartScene> start = std::nullopt;
    std::optional<SoundBlaster> audio = std::nullopt;
};

Context& context(x86emu_t* emu)
{
    return *static_cast<Context*>(emu->_private);
}

std::uint32_t byte_hash(const std::uint8_t* bytes, std::size_t count)
{
    std::uint32_t hash = 2166136261u;
    for (std::size_t i = 0; i < count; ++i) {
        hash = (hash ^ bytes[i]) * 16777619u;
    }
    return hash;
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

void observe_split_frame(Context& ctx, std::uint64_t now)
{
    constexpr unsigned width = 320;
    constexpr unsigned height = 200;
    constexpr unsigned pixel_offset = 800;
    auto& scene = *ctx.split;
    if (scene.displayed || now < scene.next_frame_probe ||
        scene.raw.size() < pixel_offset + width * height) {
        return;
    }
    scene.next_frame_probe = now + vga_frame_ticks;
    const auto* vga = ctx.machine.memory.data() + address(conventional_end_segment, 0);
    const auto* pixels = scene.raw.data() + pixel_offset;
    if (ctx.video.mode == 0x13 && std::equal(pixels, pixels + width * height, vga)) {
        scene.displayed = true;
        std::cout << "split_frame=width=320 height=200 pixels=" << std::hex << byte_hash(vga, width * height)
                  << " palette=" << byte_hash(ctx.video.palette.data(), ctx.video.palette.size()) << '\n';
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
    if (scene.stop_at_music || scene.displayed || !scene.title_bytes || !scene.vga_written ||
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
    if (digest != scene.inherited_frame && digest != scene.first_frame) {
        std::cout << std::hex << "bigi_frame=width=320 height=200 pixels=" << digest
                  << " palette=" << byte_hash(ctx.video.palette.data(), ctx.video.palette.size()) << '\n';
        scene.displayed = scene.first_frame.has_value();
        if (!scene.first_frame) {
            scene.first_frame = digest;
        }
    }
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

bool observe_start_frame(Context& ctx)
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
    std::cout << "start_menu_frame=width=320 height=200 blit_return=2494f background_rows="
              << std::dec << background_rows << std::hex << " background=" << byte_hash(vga, background_size)
              << " pixels=" << byte_hash(vga, screen_size)
              << " palette=" << byte_hash(palette.data(), palette.size()) << '\n';
    return true;
}

bool observe_start_progress(x86emu_t* emu, Context& ctx)
{
    auto& scene = *ctx.start;
    const auto& x = emu->x86;
    if (x.R_CS != scene.code_segment || !(x.R_CR0 & 1) || !ACC_D(x.R_CS_ACC)) {
        return false;
    }
    const auto offset = x.R_CS_BASE + x.R_EIP - scene.object_base;
    if (!scene.menu_drawn) {
        // START has completed the 16,000-dword blit to A0000h.
        if (offset == 0x2494f && x.R_ECX == 0) {
            scene.menu_drawn = observe_start_frame(ctx);
        }
        return scene.menu_drawn && !scene.wait_for_input;
    }
    if (offset == 0x24e4b) {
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

void transfer_regs(RealMode::CpuState& cpu, x86emu_t* emu, bool to_emulator)
{
    auto& x = emu->x86;
    const auto refs = general_registers(x);
    for (std::size_t i = 0; i < refs.size(); ++i) {
        if (to_emulator) {
            *refs[i] = cpu.registers[i];
        } else {
            cpu.registers[i] = *refs[i];
        }
    }
    for (unsigned i = 0; i < cpu.segments.size(); ++i) {
        if (!to_emulator) {
            cpu.segments[i] = x.seg[i].sel;
        } else if (x.seg[i].sel != cpu.segments[i]) {
            x86emu_set_seg_register(emu, &x.seg[i], cpu.segments[i]);
        }
    }
    if (to_emulator) {
        x.R_EIP = cpu.ip;
        x.R_EFLG = (x.R_EFLG & ~1u) | cpu.carry;
    } else {
        cpu.ip = static_cast<std::uint16_t>(x.R_EIP);
        cpu.carry = (x.R_EFLG & 1) != 0;
    }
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
        if (vector == 6 && (type & 0xff) == INTR_TYPE_FAULT && !(x.R_CR0 & 1) && context(emu).fade) {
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
            auto& config = context(emu).config;
            if (config && vector == 0x21 && x.R_AH == 0x3e && ACC_D(x.R_CS_ACC) && config->rewriting) {
                config->close_cs = x.R_CS;
                config->close_ip = x.R_EIP;
            }
            if (vector == 0x21 && x.R_AH == 0x4c && ACC_D(x.R_CS_ACC)) {
                const auto& ctx = context(emu);
                const char* label = ctx.start ? "start_exit_request=" :
                                    ctx.bigi ? "bigi_exit_request=" :
                                    ctx.split ? "split_exit_request=" : "setup_exit_request=";
                std::cout << std::hex << label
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
                if (const auto status = ctx.dos.interrupt(ctx.machine, 0x21, x.R_TSC)) {
                    ctx.exit_status = *status;
                    const char* label = "setup_exit_at=";
                    if (ctx.start) {
                        label = "start_exit_at=";
                    } else if (ctx.bigi) {
                        label = "bigi_exit_at=";
                    } else if (ctx.split) {
                        label = "split_exit_at=";
                    } else if (ctx.fade_scene) {
                        label = "fade_exit_at=";
                    }
                    std::cout << std::hex << label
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
                context(emu).timer_in_service = false;
                return 1;
            }
            if (vector == 0x10) {
                auto& ctx = context(emu);
                transfer_regs(ctx.machine.cpu, emu, false);
                ctx.video.interrupt(ctx.machine);
                transfer_regs(ctx.machine.cpu, emu, true);
                return 1;
            }
            if (context(emu).fade && x86emu_read_dword(emu, vector * 4) != 0) {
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
                const auto now = emu->x86.R_TSC;
                auto& ctx = context(emu);
                if (ctx.audio && ctx.audio->io(port, operation == X86EMU_MEMIO_O, *value, now, ctx.machine)) {
                    return 0;
                }
                if (ctx.video.dac(port, operation == X86EMU_MEMIO_O, *value)) {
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
                if (port == 0x20 && operation == X86EMU_MEMIO_O && *value == 0x20) {
                    context(emu).timer_in_service = false;
                    return 0;
                }
                if (port == 0x60 && operation == X86EMU_MEMIO_I) {
                    *value = 0; // No keyboard scan code is pending during unattended startup.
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
    }
    if (ctx.start && observe_start_progress(emu, ctx)) {
        return 1;
    }
    const auto& irq_at = ctx.pit.irq_at;
    ctx.timer_pending = irq_at && x.R_TSC >= *irq_at && !(ctx.primary_pic_mask & 1) &&
                        !ctx.timer_in_service && (x.R_EFLG & 0x200) && (x.R_CR0 & 1);
    return ctx.timer_pending;
}

void deliver_timer(x86emu_t* emu, Context& ctx)
{
    ctx.pit.interrupt_delivered(emu->x86.R_TSC);
    ctx.timer_in_service = true;
    ctx.timer_pending = false;
    ++ctx.timer_interrupts;
    dispatch_protected_interrupt(emu, 0x08);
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

int check_fade_unpack(x86emu_t* emu)
{
    auto& fade = *context(emu).fade;
    const auto& x = emu->x86;
    if (fade.jump_ip || (x.R_CR0 & 1)) {
        return 1;
    }
    if (x.R_CS != fade.relocated_cs) {
        return 0;
    }
    const auto instruction = x.R_CS_BASE + x.R_EIP;
    if (!fade.relocated_ip) {
        fade.relocated_ip = x.R_IP;
        fade.relocated_instruction = x86emu_read_dword(emu, instruction);
    }
    // LZEXE 0.91 ends with a far JMP through its relocated entry pointer, CS:[BX].
    if (x86emu_read_word(emu, instruction) == 0xff2e && x86emu_read_byte(emu, instruction + 2) == 0x2f) {
        fade.jump_ip = x.R_IP;
    }
    return 0;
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
    x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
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
                                  SetupCheckpoint checkpoint)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    const auto owner = start_pmode_child(ctx, checkpoint != SetupCheckpoint::protected_instruction);
    auto* emu = owner.get();
    const auto& x = emu->x86;
    if (checkpoint == SetupCheckpoint::config_write || checkpoint == SetupCheckpoint::terminate) {
        ctx.config.emplace();
        emu->max_instr = x.R_TSC + 5'000'000;
        x86emu_set_code_handler(emu, check_protected_progress);
        unsigned stop;
        for (;;) {
            stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
            check_fault(ctx);
            if (ctx.exit_status) {
                if (checkpoint == SetupCheckpoint::terminate) {
                    return ctx.exit_status;
                }
                throw std::runtime_error("SETUP terminated before completing the config rewrite");
            }
            if (!(stop & X86EMU_RUN_NO_CODE)) {
                break;
            }
            if (!ctx.timer_pending) {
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
                ctx.config.reset();
                continue;
            }
            deliver_timer(emu, ctx);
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

unsigned run_split(RealMode& machine, Dos& dos, VideoBios& video)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.split.emplace();
    const auto owner = start_pmode_child(ctx, true);
    ctx.le.reset();
    auto* emu = owner.get();
    const auto& x = emu->x86;
    x86emu_set_code_handler(emu, check_protected_progress);
    emu->max_instr = x.R_TSC + 30'000'000;
    unsigned stop;
    for (;;) {
        stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
        check_fault(ctx);
        if (ctx.exit_status) {
            if (*ctx.exit_status == 0 && !ctx.split->displayed) {
                throw std::runtime_error("SPLIT exited before the logo reached the framebuffer");
            }
            std::cout << std::dec << "split_timer_irqs=" << ctx.timer_interrupts << '\n';
            return *ctx.exit_status;
        }
        if (!(stop & X86EMU_RUN_NO_CODE) || !ctx.timer_pending) {
            break;
        }
        deliver_timer(emu, ctx);
    }
    std::ostringstream detail;
    detail << std::hex << "SPLIT stopped before DOS termination at " << x.R_CS << ':' << x.R_EIP
           << " reason=" << stop << " bytes=" << ctx.split->raw.size() << " timer_irqs=" << ctx.timer_interrupts;
    throw std::runtime_error(detail.str());
}

std::optional<unsigned> run_bigi(RealMode& machine, Dos& dos, VideoBios& video, bool stop_at_music)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    auto& scene = ctx.bigi.emplace();
    auto& audio = ctx.audio.emplace();
    scene.stop_at_music = stop_at_music;
    scene.inherited_frame = byte_hash(machine.memory.data() + address(conventional_end_segment, 0), 320 * 200);
    const auto owner = start_pmode_child(ctx, true);
    ctx.le.reset();
    auto* emu = owner.get();
    const auto& x = emu->x86;
    x86emu_set_code_handler(emu, check_protected_progress);
    emu->max_instr = x.R_TSC + 170'000'000;
    unsigned stop;
    for (;;) {
        stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
        check_fault(ctx);
        if (stop_at_music && scene.music_requested && scene.background_bytes && scene.title_bytes) {
            return {};
        }
        if (ctx.exit_status && !stop_at_music) {
            audio.finish(x.R_TSC, machine);
            audio.print_trace(std::cout);
            if (*ctx.exit_status == 0 && (!scene.displayed || !scene.wav_bytes || !audio.has_played())) {
                throw std::runtime_error("BIGI exited before the frame and WAV transfer were verified");
            }
            return ctx.exit_status;
        }
        if (!(stop & X86EMU_RUN_NO_CODE) || !ctx.timer_pending) {
            break;
        }
        deliver_timer(emu, ctx);
    }
    std::ostringstream detail;
    detail << std::hex << "BIGI stopped before its checkpoint at " << x.R_CS << ':' << x.R_EIP
           << " reason=" << stop << " background_bytes=" << scene.background_bytes
           << " title_bytes=" << scene.title_bytes << " wav_bytes=" << scene.wav_bytes;
    throw std::runtime_error(detail.str());
}

void run_start(RealMode& machine, Dos& dos, VideoBios& video, bool wait_for_input)
{
    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.audio.emplace();
    const auto owner = start_pmode_child(ctx, true);
    auto* emu = owner.get();
    const auto& x = emu->x86;
    ctx.start = StartScene{wait_for_input, x.R_CS, *ctx.le->object_base, {}};
    ctx.le.reset();
    const auto& scene = *ctx.start;
    x86emu_set_code_handler(emu, check_protected_progress);
    emu->max_instr = x.R_TSC + 8'000'000;
    unsigned stop;
    for (;;) {
        stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
        check_fault(ctx);
        if (wait_for_input ? scene.idle_rounds == 2 : scene.menu_drawn) {
            std::cout << "start_checkpoint=" << (wait_for_input ? "idle" : "menu")
                      << std::hex << " object_offset=" << x.R_CS_BASE + x.R_EIP - scene.object_base << '\n';
            return;
        }
        if (ctx.exit_status || !(stop & X86EMU_RUN_NO_CODE) || !ctx.timer_pending) {
            break;
        }
        deliver_timer(emu, ctx);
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

std::optional<unsigned> run_fade(RealMode& machine, Dos& dos, VideoBios& video,
                                 FadeCheckpoint checkpoint)
{
    const auto psp = machine.cpu.segments[RealMode::ds];
    const auto load = psp + psp_paragraphs;
    const auto packed_cs = machine.cpu.segments[RealMode::cs];
    const auto entry_ip = machine.read(RealMode::cs, 0, 2);
    const auto entry_cs = load + machine.read(RealMode::cs, 2, 2);
    const auto stack_sp = machine.read(RealMode::cs, 4, 2);
    const auto stack_ss = load + machine.read(RealMode::cs, 6, 2);
    const auto relocated_cs = static_cast<std::uint16_t>(packed_cs + machine.read(RealMode::cs, 0x0a, 2));
    constexpr auto relocated_ip = 0x2c; // First instruction in the relocated LZEXE 0.91 stub.
    const auto copy_source = machine.read(RealMode::cs, relocated_ip, 4);

    Context ctx{machine, dos, video, nullptr, {}, {}};
    ctx.fade = FadeTrace{relocated_cs, {}, 0, {}};
    const auto owner = start_guest_cpu(ctx);
    auto* emu = owner.get();
    const auto packed_bytes = x86emu_read_dword(emu, address(entry_cs, entry_ip));
    x86emu_set_code_handler(emu, check_fade_unpack);
    emu->max_instr = 2'000'000;
    const auto stopped = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
    check_fault(ctx);
    const auto& x = emu->x86;
    const auto& fade = *ctx.fade;
    const auto unpacked_bytes = x86emu_read_dword(emu, x.R_CS_BASE + x.R_EIP);
    if (!(stopped & X86EMU_RUN_NO_CODE) || !fade.jump_ip || fade.relocated_ip != relocated_ip ||
        fade.relocated_instruction != copy_source || (x.R_CR0 & 1) ||
        x.R_CS != entry_cs || x.R_EIP != entry_ip || x.R_SS != stack_ss || x.R_SP != stack_sp ||
        x.R_DS != psp || x.R_ES != psp || unpacked_bytes == packed_bytes) {
        std::ostringstream detail;
        detail << std::hex << "FADE stopped before entering unpacked code at " << x.R_CS << ':' << x.R_EIP
               << " reason=" << stopped << " relocated=" << fade.relocated_ip.has_value()
               << " far_jump=" << fade.jump_ip.has_value();
        throw std::runtime_error(detail.str());
    }
    std::cout << std::hex << "fade_stub_relocated=" << fade.relocated_cs << ':' << *fade.relocated_ip
              << " instruction_le=" << fade.relocated_instruction << '\n'
              << "fade_far_jump=" << fade.relocated_cs << ':' << *fade.jump_ip << '\n'
              << "fade_unpacked_entry=" << x.R_CS << ':' << x.R_EIP << " relative=" << x.R_CS - load
              << ':' << x.R_EIP << " pe=" << (x.R_CR0 & 1) << '\n'
              << "fade_unpacked_stack=" << x.R_SS << ':' << x.R_SP << " ds=" << x.R_DS << " es=" << x.R_ES << '\n'
              << "fade_entry_memory=before=" << packed_bytes << " after=" << unpacked_bytes << '\n';
    transfer_regs(machine.cpu, emu, false);
    if (checkpoint == FadeCheckpoint::unpack) {
        return {};
    }

    ctx.fade_scene.emplace(FadeScene{checkpoint, {}});
    x86emu_set_code_handler(emu, check_fade_scene);
    // FADE's embedded software floating-point path calls an interrupt for each operation.
    emu->max_instr = x.R_TSC + 700'000'000;
    const auto scene_stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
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
