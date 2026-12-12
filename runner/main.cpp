#include "dos.h"
#include "frontend.h"
#include "module_loader.h"
#include "mz.h"
#include "protected_mode.h"

#include <cstdint>
#include <cstdlib>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string_view>

namespace {

constexpr std::uint16_t load_segment = 0x1000;
constexpr std::uint16_t psp_segment = load_segment - psp_paragraphs;
constexpr auto vga_state_offset = 0xfa00;
constexpr auto state_size = 219;

enum class StartupCheckpoint { roots, dispatch, exec, child_entry, protected_instruction, le_entry,
                               config_write, next_exec, fade_entry, fade_unpack, fade_file,
                               fade_frames, fade_return, split_return, bigi_music, bigi_return,
                               start_menu, start_wait, interactive, intro2_request, boink_request,
                               road_request, road_ready, road_controls, road_audio_capture, road_audio_playback,
                               road_acceptance };
// RALLY stores the selected table index at DS:04F1h before DOS EXEC.
enum class StartupChild { road = 0, start = 1, setup = 2, intro2 = 3, boink = 4,
                          bigi = 5, split = 8, fade = 10, hiscore = 12 };

// The rebuilt MZ publishes linked offsets after its entry jump. For the
// shipped executable these locations come from the reference disassembly.
struct RallyLayout {
    std::uint16_t roots_ready = 0x0fa3;
    std::uint16_t dispatch_ready = 0x0ffe;
    std::uint16_t state_readback = 0x091b;
    std::uint16_t program_root = 0x08f5;
    std::uint16_t resource_root = 0x08f7;
    std::uint16_t stage = 0x04f1;
    std::uint16_t state = 0x0610;
    std::uint16_t previous_mode = 0x060e;
    bool reference = true;

    explicit RallyLayout(const RealMode& machine)
    {
        if (machine.read(RealMode::cs, 3, 4) == 0x31465257) { // "WRF1"
            const auto symbol = [&machine](unsigned i) {
                return static_cast<std::uint16_t>(machine.read(RealMode::cs, 7 + i * 2, 2));
            };
            roots_ready = symbol(0);
            dispatch_ready = symbol(1);
            state_readback = symbol(2);
            program_root = symbol(3);
            resource_root = symbol(4);
            stage = symbol(5);
            state = symbol(6);
            previous_mode = symbol(7);
            reference = false;
        }
    }
};

void print_location(const char* label, std::uint16_t segment, std::uint16_t offset)
{
    std::cout << label << '=' << std::hex << std::setfill('0')
              << std::setw(4) << segment << ':' << std::setw(4) << offset << '\n';
}

void run_first_jump(RealMode& machine)
{
    print_location("entry", machine.cpu.segments[RealMode::cs], machine.cpu.ip);
    print_location("stack", machine.cpu.segments[RealMode::ss], machine.reg(RealMode::sp));
    const auto start = machine.cpu.ip;
    const auto bytes = machine.read(RealMode::cs, start) |
                       (machine.read(RealMode::cs, start + 1, 2) << 8);
    if ((bytes & 0xff) != 0xe9) {
        throw std::runtime_error("unsupported real-mode opcode (expected near JMP)");
    }
    machine.step();
    std::cout << "instruction=" << std::setw(2) << (bytes & 0xff) << ' '
              << std::setw(2) << ((bytes >> 8) & 0xff) << ' '
              << std::setw(2) << (bytes >> 16) << '\n';
    print_location("next", machine.cpu.segments[RealMode::cs], machine.cpu.ip);
}

std::string hex_bytes(const RealMode& machine, std::size_t start, std::size_t count)
{
    constexpr std::string_view digits = "0123456789abcdef";
    std::string result;
    result.reserve(count * 2);
    for (std::size_t i = 0; i < count; ++i) {
        const auto value = machine.memory.at(start + i);
        result += digits[value >> 4];
        result += digits[value & 0x0f];
    }
    return result;
}

void print_exec_request(const RealMode& machine, const Dos& dos, const RallyLayout& layout,
                        std::uint16_t interrupt_ip)
{
    const auto ds = machine.cpu.segments[RealMode::ds];
    const auto es = machine.cpu.segments[RealMode::es];
    const auto name = guest_string(machine, machine.reg(RealMode::dx), '\0');
    const auto parameters = machine.reg(RealMode::bx);
    const auto vga = address(conventional_end_segment, vga_state_offset);

    print_location("exec_at", machine.cpu.segments[RealMode::cs], interrupt_ip);
    std::cout << "exec_ax=" << machine.reg(RealMode::ax) << '\n'
              << "exec_state=" << machine.read(RealMode::ds, layout.stage) << '\n';
    print_location("exec_name_at", ds, machine.reg(RealMode::dx));
    std::cout << "exec_name=" << name << '\n'
              << "exec_path=" << dos.absolute_guest_path(name) << '\n';
    print_location("exec_params_at", es, parameters);
    std::cout << "exec_params=" << hex_bytes(machine, address(es, parameters), 14) << '\n'
              << "state_source=" << hex_bytes(machine, address(ds, layout.state), state_size) << '\n'
              << "state_vga=" << hex_bytes(machine, vga, state_size) << '\n'
              << "state_vga_after=" << hex_bytes(machine, vga + state_size, 1) << '\n';
}

void print_child_entry(const RealMode& machine, const Dos::SuspendedProgram& parent)
{
    const auto& child = machine.cpu;
    const auto psp = child.segments[RealMode::ds];
    const auto child_load_segment = psp + psp_paragraphs;
    print_location("parent_resume", parent.cpu.segments[RealMode::cs], parent.cpu.ip);
    print_location("parent_stack", parent.cpu.segments[RealMode::ss], parent.cpu.registers[RealMode::sp]);
    std::cout << "parent_psp=" << std::setw(4) << parent.psp << '\n'
              << "parent_paragraphs=" << std::setw(4) << parent.paragraphs << '\n'
              << "child_psp=" << std::setw(4) << psp << '\n'
              << "child_es=" << std::setw(4) << child.segments[RealMode::es] << '\n'
              << "child_parent_psp=" << std::setw(4) << machine.read(RealMode::ds, 0x16, 2) << '\n';
    print_location("child_entry", child.segments[RealMode::cs], child.ip);
    print_location("child_entry_relative", child.segments[RealMode::cs] - child_load_segment, child.ip);
    print_location("child_stack", child.segments[RealMode::ss], machine.reg(RealMode::sp));
    std::cout << "child_opcode=" << std::setw(2) << machine.read(RealMode::cs, child.ip) << '\n'
              << "child_state_vga="
              << hex_bytes(machine, address(conventional_end_segment, vga_state_offset), state_size)
              << '\n';
}

int run_startup(RealMode& machine, Dos& dos, StartupCheckpoint checkpoint, Frontend* frontend, bool play)
{
    const RallyLayout layout(machine);
    const auto stop_ip = checkpoint == StartupCheckpoint::roots ? layout.roots_ready : layout.dispatch_ready;
    VideoBios video;
    std::optional<StartupChild> last_child;
    const bool interactive = checkpoint == StartupCheckpoint::interactive ||
                             checkpoint == StartupCheckpoint::intro2_request ||
                             checkpoint == StartupCheckpoint::boink_request ||
                             checkpoint == StartupCheckpoint::road_request ||
                             checkpoint == StartupCheckpoint::road_ready ||
                             checkpoint == StartupCheckpoint::road_controls ||
                             checkpoint == StartupCheckpoint::road_audio_capture ||
                             checkpoint == StartupCheckpoint::road_audio_playback ||
                             checkpoint == StartupCheckpoint::road_acceptance;

    for (unsigned steps_since_exec = 0; steps_since_exec < 1'000'000; ++steps_since_exec) {
        if ((checkpoint == StartupCheckpoint::roots || checkpoint == StartupCheckpoint::dispatch) &&
            machine.cpu.segments[RealMode::cs] == load_segment && machine.cpu.ip == stop_ip) {
            if (checkpoint == StartupCheckpoint::roots) {
                const auto program_path = machine.read(RealMode::ds, layout.program_root, 2);
                const auto resource_path = machine.read(RealMode::ds, layout.resource_root, 2);
                std::cout << "roots_read_bytes=" << dos.last_read.bytes << '\n'
                          << "roots_program=" << guest_string(machine, program_path, '\0') << '\n'
                          << "roots_resources=" << guest_string(machine, resource_path, '\0') << '\n';
            } else {
                std::cout << std::hex
                          << "video_previous=" << machine.read(RealMode::ds, layout.previous_mode) << '\n'
                          << "video_mode=" << video.mode << '\n'
                          << "dispatch_state=" << machine.read(RealMode::ds, layout.stage) << '\n';
                if (layout.reference) {
                    // The original checkpoint is directly before CALL BX.
                    print_location("dispatch_target", machine.cpu.segments[RealMode::cs], machine.reg(RealMode::bx));
                }
            }
            print_location("next", machine.cpu.segments[RealMode::cs], machine.cpu.ip);
            return 0;
        }
        const auto instruction_ip = machine.cpu.ip;
        if (last_child && machine.cpu.segments[RealMode::cs] == load_segment &&
            instruction_ip == layout.state_readback) {
            std::cout << "parent_state_readback=" << hex_bytes(
                machine, address(load_segment, layout.state), state_size) << '\n';
        }
        const auto vector = machine.step();
        if (!vector) {
            continue;
        }
        if (*vector == 0x10) {
            const auto request = machine.reg(RealMode::ax);
            video.interrupt(machine);
            if (last_child == StartupChild::fade && request == 0x0013) {
                print_location("rally_video_after_fade_at", machine.cpu.segments[RealMode::cs], instruction_ip);
                std::cout << "rally_video_after_fade=" << video.mode << '\n';
            }
            continue;
        }
        if (*vector == 0x21 && machine.reg(RealMode::ax) == 0x4b00) {
            print_exec_request(machine, dos, layout, instruction_ip);
            const auto child = static_cast<StartupChild>(machine.read(RealMode::ds, layout.stage));
            if (checkpoint == StartupCheckpoint::exec ||
                (child == StartupChild::start && checkpoint == StartupCheckpoint::bigi_return) ||
                (child == StartupChild::bigi && checkpoint == StartupCheckpoint::split_return) ||
                (child == StartupChild::split && checkpoint == StartupCheckpoint::fade_return) ||
                (last_child == StartupChild::setup && checkpoint == StartupCheckpoint::next_exec)) {
                return 0;
            }
            const bool supported_child = child == StartupChild::start || child == StartupChild::setup ||
                                         child == StartupChild::bigi || child == StartupChild::split ||
                                         child == StartupChild::fade || child == StartupChild::hiscore ||
                                         child == StartupChild::intro2 || child == StartupChild::boink ||
                                         child == StartupChild::road;
            if (!supported_child || (child == StartupChild::intro2 && checkpoint == StartupCheckpoint::intro2_request) ||
                (child == StartupChild::boink && checkpoint == StartupCheckpoint::boink_request) ||
                (child == StartupChild::road && checkpoint == StartupCheckpoint::road_request)) {
                std::cout << "menu_checkpoint=exec_requested stage=" << std::dec
                          << static_cast<unsigned>(child) << '\n';
                return 0;
            }
            dos.interrupt(machine, *vector);
            const auto& parent = dos.suspended_parent();
            if (parent) {
                steps_since_exec = 0;
            }
            if (!parent && checkpoint == StartupCheckpoint::interactive) {
                // EXEC failed. Let the DOS program print its own diagnostic and
                // return its exit status, including in ordinary --play mode.
                std::cout << "parent_exec_error=ax=" << std::hex << machine.reg(RealMode::ax)
                          << " cf=" << machine.cpu.carry << '\n';
                continue;
            }
            if (child == StartupChild::road) {
                if (!parent) {
                    std::cout << "road_exec_error=ax=" << std::hex << machine.reg(RealMode::ax)
                              << " cf=" << machine.cpu.carry << '\n';
                    return 1;
                }
                print_child_entry(machine, *parent);
                const auto stop = checkpoint == StartupCheckpoint::road_ready ? RoadCheckpoint::ready :
                                  checkpoint == StartupCheckpoint::road_controls ? RoadCheckpoint::controls :
                                  checkpoint == StartupCheckpoint::road_audio_capture ? RoadCheckpoint::audio_capture :
                                  checkpoint == StartupCheckpoint::road_audio_playback ? RoadCheckpoint::audio_playback :
                                  checkpoint == StartupCheckpoint::road_acceptance ? RoadCheckpoint::acceptance :
                                  RoadCheckpoint::interactive;
                return run_road(machine, dos, video, stop, frontend);
            }
            if (child == StartupChild::start) {
                if (!parent) {
                    std::cout << "start_exec_error=ax=" << std::hex << machine.reg(RealMode::ax)
                              << " cf=" << machine.cpu.carry << '\n';
                    return 1;
                }
                print_child_entry(machine, *parent);
                auto start_checkpoint = StartCheckpoint::menu;
                if (checkpoint == StartupCheckpoint::start_wait) {
                    start_checkpoint = StartCheckpoint::idle;
                } else if (interactive) {
                    start_checkpoint = StartCheckpoint::interactive;
                }
                const auto status = run_start(machine, dos, video, start_checkpoint, frontend);
                if (!status) {
                    return 0;
                }
                std::cout << "start_state_vga=" << hex_bytes(
                    machine, address(conventional_end_segment, vga_state_offset), state_size) << '\n';
                dos.resume_parent(machine, *status);
                print_location("parent_restored_after_start", machine.cpu.segments[RealMode::cs], machine.cpu.ip);
                last_child = child;
                continue;
            }
            if (child == StartupChild::hiscore || child == StartupChild::intro2 || child == StartupChild::boink) {
                auto program = SceneProgram::hiscore;
                const char* name = "hiscore";
                if (child == StartupChild::intro2) {
                    program = SceneProgram::intro2;
                    name = "intro2";
                } else if (child == StartupChild::boink) {
                    program = SceneProgram::boink;
                    name = "boink";
                }
                if (!parent) {
                    std::cout << name << "_exec_error=ax=" << std::hex << machine.reg(RealMode::ax)
                              << " cf=" << machine.cpu.carry << '\n';
                    return 1;
                }
                print_child_entry(machine, *parent);
                const auto status = run_scene(machine, dos, video, program, frontend, play);
                std::cout << name << "_state_vga=" << hex_bytes(
                    machine, address(conventional_end_segment, vga_state_offset), state_size) << '\n';
                dos.resume_parent(machine, status);
                print_location((std::string("parent_restored_after_") + name).c_str(),
                               machine.cpu.segments[RealMode::cs], machine.cpu.ip);
                last_child = child;
                continue;
            }
            if (child == StartupChild::bigi) {
                if (!parent) {
                    std::cout << "bigi_exec_error=ax=" << std::hex << machine.reg(RealMode::ax)
                              << " cf=" << machine.cpu.carry << '\n';
                    return 1;
                }
                print_child_entry(machine, *parent);
                const auto status = run_bigi(machine, dos, video, checkpoint == StartupCheckpoint::bigi_music,
                                             frontend, play);
                if (!status) {
                    return 0;
                }
                dos.resume_parent(machine, *status);
                print_location("parent_restored_after_bigi", machine.cpu.segments[RealMode::cs], machine.cpu.ip);
                last_child = child;
                continue;
            }
            if (child == StartupChild::split) {
                if (!parent) {
                    std::cout << "split_exec_error=ax=" << std::hex << machine.reg(RealMode::ax)
                              << " cf=" << machine.cpu.carry << '\n';
                    return 1;
                }
                print_child_entry(machine, *parent);
                const auto status = run_split(machine, dos, video, frontend);
                dos.resume_parent(machine, status);
                print_location("parent_restored_after_split", machine.cpu.segments[RealMode::cs], machine.cpu.ip);
                last_child = child;
                continue;
            }
            if (child == StartupChild::fade) {
                if (!parent) {
                    std::cout << "fade_exec_error=ax=" << std::hex << machine.reg(RealMode::ax)
                              << " cf=" << machine.cpu.carry << '\n';
                    return 1;
                }
                print_child_entry(machine, *parent);
                std::cout << "fade_video_mode=" << video.mode << '\n';
                auto fade_checkpoint = FadeCheckpoint::first_instruction;
                switch (checkpoint) {
                case StartupCheckpoint::fade_entry: return 0;
                case StartupCheckpoint::fade_file: fade_checkpoint = FadeCheckpoint::logo_read; break;
                case StartupCheckpoint::fade_frames: fade_checkpoint = FadeCheckpoint::logo_frames; break;
                case StartupCheckpoint::fade_return:
                case StartupCheckpoint::split_return:
                case StartupCheckpoint::bigi_music:
                case StartupCheckpoint::bigi_return:
                case StartupCheckpoint::start_menu:
                case StartupCheckpoint::start_wait:
                case StartupCheckpoint::intro2_request:
                case StartupCheckpoint::boink_request:
                case StartupCheckpoint::road_request:
                case StartupCheckpoint::road_ready:
                case StartupCheckpoint::road_controls:
                case StartupCheckpoint::road_audio_capture:
                case StartupCheckpoint::road_audio_playback:
                case StartupCheckpoint::road_acceptance:
                case StartupCheckpoint::interactive: fade_checkpoint = FadeCheckpoint::terminate; break;
                default: break;
                }
                const auto status = run_fade(machine, dos, video, fade_checkpoint, frontend);
                if (!status) {
                    return 0;
                }
                dos.resume_parent(machine, *status);
                print_location("parent_restored_after_fade", machine.cpu.segments[RealMode::cs], machine.cpu.ip);
                std::cout << "parent_exec_after_fade_cf=" << machine.cpu.carry << '\n';
                last_child = child;
                continue;
            }
            if (!parent) {
                std::cerr << "wrf-runner: DOS EXEC failed, AX=" << std::hex
                          << machine.reg(RealMode::ax) << '\n';
                return 1;
            }
            print_child_entry(machine, *parent);
            switch (checkpoint) {
            case StartupCheckpoint::protected_instruction:
                run_setup(machine, dos, video, SetupCheckpoint::protected_instruction);
                break;
            case StartupCheckpoint::le_entry:
                run_setup(machine, dos, video, SetupCheckpoint::le_jump);
                break;
            case StartupCheckpoint::config_write:
                run_setup(machine, dos, video, SetupCheckpoint::config_write);
                break;
            case StartupCheckpoint::next_exec:
            case StartupCheckpoint::fade_entry:
            case StartupCheckpoint::fade_unpack:
            case StartupCheckpoint::fade_file:
            case StartupCheckpoint::fade_frames:
            case StartupCheckpoint::fade_return:
            case StartupCheckpoint::split_return:
            case StartupCheckpoint::bigi_music:
            case StartupCheckpoint::bigi_return:
            case StartupCheckpoint::start_menu:
            case StartupCheckpoint::start_wait:
            case StartupCheckpoint::intro2_request:
            case StartupCheckpoint::boink_request:
            case StartupCheckpoint::road_request:
            case StartupCheckpoint::road_ready:
            case StartupCheckpoint::road_controls:
            case StartupCheckpoint::road_audio_capture:
            case StartupCheckpoint::road_audio_playback:
            case StartupCheckpoint::road_acceptance:
            case StartupCheckpoint::interactive: {
                const auto setup_checkpoint = last_child == StartupChild::start && frontend && frontend->has_window() ?
                                              SetupCheckpoint::interactive : SetupCheckpoint::terminate;
                const auto status = run_setup(machine, dos, video, setup_checkpoint, frontend);
                if (!status) {
                    throw std::logic_error("SETUP returned without a DOS exit status");
                }
                const auto vga = address(conventional_end_segment, vga_state_offset);
                std::cout << "setup_state_vga=" << hex_bytes(machine, vga, state_size) << '\n';
                dos.resume_parent(machine, *status);
                print_location("parent_restored", machine.cpu.segments[RealMode::cs], machine.cpu.ip);
                print_location("parent_restored_stack", machine.cpu.segments[RealMode::ss],
                               machine.reg(RealMode::sp));
                std::cout << "parent_exec_cf=" << machine.cpu.carry << '\n';
                last_child = child;
                continue;
            }
            default: break;
            }
            return 0;
        }
        const auto service = machine.reg(RealMode::ax) >> 8;
        const bool resize = *vector == 0x21 && service == 0x4a;
        const auto request = machine.reg(RealMode::bx);
        if (const auto status = dos.interrupt(machine, *vector)) {
            return static_cast<int>(*status);
        }
        if (resize) {
            std::cout << std::hex << "memory_request=" << request << '\n'
                      << "memory_result=ax=" << machine.reg(RealMode::ax)
                      << " bx=" << machine.reg(RealMode::bx) << " cf=" << machine.cpu.carry << '\n';
        }
        if (last_child && *vector == 0x21 && service == 0x4d) {
            const char* label = "parent_child_status";
            if (last_child == StartupChild::fade) {
                label = "parent_fade_status";
            } else if (last_child == StartupChild::split) {
                label = "parent_split_status";
            } else if (last_child == StartupChild::bigi) {
                label = "parent_bigi_status";
            } else if (last_child == StartupChild::start) {
                label = "parent_start_status";
            } else if (last_child == StartupChild::hiscore) {
                label = "parent_hiscore_status";
            } else if (last_child == StartupChild::intro2) {
                label = "parent_intro2_status";
            } else if (last_child == StartupChild::boink) {
                label = "parent_boink_status";
            }
            print_location((std::string(label) + "_at").c_str(), machine.cpu.segments[RealMode::cs], instruction_ip);
            std::cout << label << "=ah=" << (machine.reg(RealMode::ax) >> 8)
                      << " al=" << machine.reg(RealMode::ax, 1) << " cf=" << machine.cpu.carry << '\n';
        }
    }
    throw std::runtime_error("instruction limit reached before startup checkpoint or DOS exit");
}

} // namespace

int main(int argc, char** argv)
{
    if (argc == 2 && std::string_view(argv[1]) == "--version") {
        std::cout << "wrf-runner 1\n";
        return 0;
    }
    const std::string_view step = argc == 4 && std::string_view(argv[1]) == "--step" ? argv[2] : "";
    const bool native_module = argc > 1 && std::string_view(argv[1]) == "--module";
    const bool play = argc == 3 && std::string_view(argv[1]) == "--play";
    const bool window_test = step == "3.2" || step == "3.3" || step == "3.4" || step == "3.5" ||
                             step == "3.6" || step == "3.7" || step == "3.8" || step == "3.9" ||
                             step == "3.10" || step == "3.11" || step == "3.12";
    const bool startup = play || window_test || step == "3.1" ||
                         step == "1.2" || step == "1.3" || step == "1.4" ||
                         step == "1.5" || step == "1.6" || step == "1.7" || step == "1.8" ||
                         step == "1.9" || step == "2.1" || step == "2.2" || step == "2.3" ||
                         step == "2.4" || step == "2.5" || step == "2.6" || step == "2.7" ||
                         step == "2.8" || step == "2.9" || step == "2.10" || step == "2.11";
    if (native_module ? argc != 4 : (argc != 2 && !startup)) {
        std::cerr << "Usage: wrf-runner [--step 1.2–1.9, 2.1–2.11, 3.1–3.12 or --play] MZ_EXECUTABLE\n"
                  << "       wrf-runner --module INSTALL_ROOT MODULE_NAME\n";
        return 2;
    }
    try {
        if (native_module) {
            run_native_module(argv[2], argv[3]);
            return 0;
        }
        const auto* path = argv[argc - 1];
        RealMode machine;
        const auto executable = load_mz(machine, path, psp_segment, conventional_end_segment, 0);
        if (startup) {
            Dos dos(std::filesystem::absolute(path).lexically_normal().parent_path(), psp_segment, executable.paragraphs);
            auto checkpoint = StartupCheckpoint::child_entry;
            if (step == "1.2") {
                checkpoint = StartupCheckpoint::roots;
            } else if (step == "1.3") {
                checkpoint = StartupCheckpoint::dispatch;
            } else if (step == "1.4") {
                checkpoint = StartupCheckpoint::exec;
            } else if (step == "1.6") {
                checkpoint = StartupCheckpoint::protected_instruction;
            } else if (step == "1.7") {
                checkpoint = StartupCheckpoint::le_entry;
            } else if (step == "1.8") {
                checkpoint = StartupCheckpoint::config_write;
            } else if (step == "1.9") {
                checkpoint = StartupCheckpoint::next_exec;
            } else if (step == "2.1") {
                checkpoint = StartupCheckpoint::fade_entry;
            } else if (step == "2.2") {
                checkpoint = StartupCheckpoint::fade_unpack;
            } else if (step == "2.3") {
                checkpoint = StartupCheckpoint::fade_file;
            } else if (step == "2.4") {
                checkpoint = StartupCheckpoint::fade_frames;
            } else if (step == "2.5") {
                checkpoint = StartupCheckpoint::fade_return;
            } else if (step == "2.6") {
                checkpoint = StartupCheckpoint::split_return;
            } else if (step == "2.7") {
                checkpoint = StartupCheckpoint::bigi_music;
            } else if (step == "2.8") {
                checkpoint = StartupCheckpoint::bigi_return;
            } else if (step == "2.9") {
                checkpoint = StartupCheckpoint::start_menu;
            } else if (step == "2.10" || step == "2.11" || step == "3.1") {
                checkpoint = StartupCheckpoint::start_wait;
            } else if (step == "3.5") {
                checkpoint = StartupCheckpoint::intro2_request;
            } else if (step == "3.6") {
                checkpoint = StartupCheckpoint::boink_request;
            } else if (step == "3.7") {
                checkpoint = StartupCheckpoint::road_request;
            } else if (step == "3.8") {
                checkpoint = StartupCheckpoint::road_ready;
            } else if (step == "3.9") {
                checkpoint = StartupCheckpoint::road_controls;
            } else if (step == "3.10") {
                checkpoint = StartupCheckpoint::road_audio_capture;
            } else if (step == "3.11") {
                checkpoint = StartupCheckpoint::road_audio_playback;
            } else if (step == "3.12") {
                checkpoint = StartupCheckpoint::road_acceptance;
            } else if (play || window_test) {
                checkpoint = StartupCheckpoint::interactive;
            }
            std::optional<Frontend> frontend;
            if (play || window_test || step == "3.1") {
                frontend.emplace(play || window_test, !play || std::getenv("WRF_TRACE"));
            }
            return run_startup(machine, dos, checkpoint, frontend ? &*frontend : nullptr, play);
        }
        run_first_jump(machine);
    } catch (const Frontend::Closed&) {
        std::cout << "x11_window_closed=1\n";
        return 0;
    } catch (const std::exception& error) {
        std::cerr << "wrf-runner: " << error.what() << '\n';
        return 1;
    }
}
