#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <vector>

constexpr std::size_t real_mode_memory_size = 1u << 20;
constexpr std::size_t paragraph_size = 16;

std::size_t address(std::uint16_t segment, std::uint16_t offset);
std::uint16_t word(std::uint8_t low, std::uint8_t high);

struct RealMode {
    enum Register { ax, cx, dx, bx, sp, bp, si, di };
    enum Segment { es, cs, ss, ds };

    struct CpuState {
        std::array<std::uint32_t, 8> registers{};
        std::array<std::uint16_t, 4> segments{};
        std::uint16_t ip = 0;
        bool carry = false;
        bool zero = false;
        bool sign = false;
        bool overflow = false;
    };

    std::vector<std::uint8_t> memory = std::vector<std::uint8_t>(real_mode_memory_size);
    CpuState cpu;

    std::uint32_t reg(unsigned index, unsigned bytes = 2) const;
    void set_reg(unsigned index, std::uint32_t value, unsigned bytes = 2);
    std::uint32_t read(Segment segment, std::uint16_t offset, unsigned bytes = 1) const;
    void write(Segment segment, std::uint16_t offset, std::uint32_t value, unsigned bytes = 1);
    std::optional<std::uint8_t> step();

private:
    struct ModRM {
        bool in_register;
        unsigned rm;
        unsigned reg;
        std::uint16_t offset;
        Segment segment;
    };

    std::uint32_t fetch(unsigned bytes = 1);
    ModRM decode_modrm(Segment segment);
    std::uint32_t read_rm(const ModRM& operand, unsigned bytes) const;
    void write_rm(const ModRM& operand, std::uint32_t value, unsigned bytes);
    void push(std::uint32_t value, unsigned bytes);
    std::uint32_t pop(unsigned bytes);
    std::uint32_t add(std::uint32_t left, std::uint32_t right, unsigned bytes);
    std::uint32_t sub(std::uint32_t left, std::uint32_t right, unsigned bytes);
};
