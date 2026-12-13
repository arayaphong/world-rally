#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <vector>

constexpr std::size_t real_mode_memory_size = 1u << 20;
constexpr std::size_t paragraph_size = 16;

std::size_t address(std::uint16_t segment, std::uint16_t offset);
std::uint16_t word(std::uint8_t low, std::uint8_t high);

struct x86emu_s;

struct RealMode {
    RealMode();
    ~RealMode();
    enum Register { ax, cx, dx, bx, sp, bp, si, di };
    enum Segment { es, cs, ss, ds };

    struct CpuState {
        std::array<std::uint32_t, 8> registers{};
        std::array<std::uint16_t, 4> segments{};
        std::uint16_t ip = 0;
        bool carry = false;
        std::uint32_t flags = 0x202; // IF set at DOS program entry.
    };

    std::vector<std::uint8_t> memory = std::vector<std::uint8_t>(real_mode_memory_size);
    CpuState cpu;

    std::uint32_t reg(unsigned index, unsigned bytes = 2) const;
    void set_reg(unsigned index, std::uint32_t value, unsigned bytes = 2);
    std::uint32_t read(Segment segment, std::uint16_t offset, unsigned bytes = 1) const;
    void write(Segment segment, std::uint16_t offset, std::uint32_t value, unsigned bytes = 1);
    std::optional<std::uint8_t> step();

private:
    struct Emulator;
    std::unique_ptr<Emulator> emulator;
};

// Child DOS calls use the same register layout in protected and real mode.
void transfer_regs(RealMode::CpuState& cpu, x86emu_s* emu, bool to_emulator);
