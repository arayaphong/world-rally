#include "dos.h"
#include "frontend.h"
#include "protected_mode.h"

#include <algorithm>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string_view>

// Development fixture. The production game enters ROAD through RALLY and BOINK.
// Args: --profile or --play, a game copy's ROAD.EXE, the saved VGA handoff.
int main(int argc, char** argv)
{
    if (argc != 4 || (std::string_view(argv[1]) != "--profile" && std::string_view(argv[1]) != "--play")) {
        std::cerr << "Usage: scotland-parent --profile|--play WorldRal/ROAD.EXE scotland-handoff.bin\n";
        return 2;
    }
    try {
        const bool play = std::string_view(argv[1]) == "--play";
        const auto executable = std::filesystem::absolute(argv[2]).lexically_normal();
        RealMode machine;
        constexpr std::uint16_t psp = 0x1000 - psp_paragraphs;
        VideoBios video;
        const auto cpu = machine.cpu;
        machine.set_reg(RealMode::ax, 0x13);
        video.interrupt(machine);
        machine.cpu = cpu;
        const auto vga_handoff = address(conventional_end_segment, 0xfa00);
        std::ifstream handoff(argv[3], std::ios::binary);
        if (!handoff.read(reinterpret_cast<char*>(machine.memory.data() + vga_handoff), 219) ||
            handoff.peek() != std::char_traits<char>::eof()) {
            throw std::runtime_error("Expected a 219-byte BOINK handoff");
        }
        // Use DOS EXEC so PMODE/W receives a valid environment and can reopen its LE image.
        Dos dos(executable.parent_path(), psp, 0x282);
        const auto name = executable.filename().string();
        if (name.size() >= 0x100) {
            throw std::runtime_error("DOS executable name too long");
        }
        std::copy(name.begin(), name.end(), machine.memory.begin() + address(psp, 0x100));
        machine.cpu.segments[RealMode::ds] = psp;
        machine.cpu.segments[RealMode::es] = psp;
        machine.set_reg(RealMode::ax, 0x4b00);
        machine.set_reg(RealMode::dx, 0x100);
        machine.set_reg(RealMode::bx, 0x200);
        dos.interrupt(machine, 0x21);
        if (!dos.suspended_parent()) {
            throw std::runtime_error("DOS EXEC failed for ROAD");
        }
        if (play) {
            Frontend frontend(true, std::getenv("WRF_TRACE") != nullptr);
            return run_road(machine, dos, video, RoadCheckpoint::interactive, &frontend);
        }
        return run_road(machine, dos, video, RoadCheckpoint::controls, nullptr);
    } catch (const Frontend::Closed&) {
        return 0;
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
