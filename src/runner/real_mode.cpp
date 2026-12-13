#include "real_mode.h"

#include <x86emu.h>
#include <sstream>
#include <stdexcept>

namespace {

std::uint32_t mask(unsigned bytes)
{
    return 0xffffffffu >> ((4 - bytes) * 8);
}

} // namespace

std::size_t address(std::uint16_t segment, std::uint16_t offset)
{
    return segment * paragraph_size + offset;
}

std::uint16_t word(std::uint8_t low, std::uint8_t high)
{
    return static_cast<std::uint16_t>(low | (high << 8));
}

std::uint32_t RealMode::reg(unsigned index, unsigned bytes) const
{
    if (bytes == 1 && index >= 4) {
        return (cpu.registers[index - 4] >> 8) & 0xffu;
    }
    return cpu.registers[index] & mask(bytes);
}

void RealMode::set_reg(unsigned index, std::uint32_t value, unsigned bytes)
{
    if (bytes == 1 && index >= 4) {
        auto& target = cpu.registers[index - 4];
        target = (target & ~0xff00u) | ((value & 0xffu) << 8);
        return;
    }
    auto& target = cpu.registers[index];
    const auto bits = mask(bytes);
    target = (target & ~bits) | (value & bits);
}

std::uint32_t RealMode::read(Segment segment, std::uint16_t offset, unsigned bytes) const
{
    std::uint32_t value = 0;
    for (unsigned i = 0; i < bytes; ++i) {
        const auto location = address(cpu.segments[segment], static_cast<std::uint16_t>(offset + i));
        value |= std::uint32_t{memory.at(location)} << (8 * i);
    }
    return value;
}

void RealMode::write(Segment segment, std::uint16_t offset, std::uint32_t value, unsigned bytes)
{
    for (unsigned i = 0; i < bytes; ++i) {
        const auto location = address(cpu.segments[segment], static_cast<std::uint16_t>(offset + i));
        memory.at(location) = static_cast<std::uint8_t>(value >> (8 * i));
    }
}

void transfer_regs(RealMode::CpuState& cpu, x86emu_t* emu, bool to_emulator)
{
    auto& x = emu->x86;
    const std::array<std::uint32_t*, 8> refs{
        &x.R_EAX, &x.R_ECX, &x.R_EDX, &x.R_EBX, &x.R_ESP, &x.R_EBP, &x.R_ESI, &x.R_EDI};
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

// The real-mode parent shares RAM with DOS and the child CPU. Re-map the low
// megabyte if a protected-mode child's extended-memory allocation moved it.
struct RealMode::Emulator {
    std::unique_ptr<x86emu_t, decltype(&x86emu_done)> handle{x86emu_new(0, 0), &x86emu_done};
    const std::uint8_t* mapped_memory = nullptr;
    std::optional<std::uint8_t> vector;
    bool fault = false;

    Emulator()
    {
        if (!handle) {
            throw std::runtime_error("cannot initialize DOS parent CPU");
        }
        handle->_private = this;
        x86emu_set_intr_handler(handle.get(), [](x86emu_t* emu, std::uint8_t number, unsigned type) {
            auto& self = *static_cast<Emulator*>(emu->_private);
            self.vector = number;
            self.fault = (type & 0xff) != INTR_TYPE_SOFT;
            return 1; // DOS and BIOS services run in the outer loop.
        });
    }
};

RealMode::RealMode() : emulator(std::make_unique<Emulator>()) {}
RealMode::~RealMode() = default;

std::optional<std::uint8_t> RealMode::step()
{
    auto* emu = emulator->handle.get();
    if (emulator->mapped_memory != memory.data()) {
        for (std::size_t page = 0; page < real_mode_memory_size; page += X86EMU_PAGE_SIZE) {
            x86emu_set_page(emu, page, memory.data() + page);
            x86emu_set_perm(emu, page, page + X86EMU_PAGE_SIZE - 1, X86EMU_PERM_RWX | X86EMU_PERM_VALID);
        }
        emulator->mapped_memory = memory.data();
    }
    emulator->vector.reset();
    emulator->fault = false;
    emu->x86.R_EFLG = cpu.flags;
    transfer_regs(cpu, emu, true);
    emu->max_instr = emu->x86.R_TSC + 1;
    const auto result = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
    if (emulator->fault || result != X86EMU_RUN_MAX_INSTR) {
        std::ostringstream error;
        error << std::hex << "DOS parent CPU stopped at " << cpu.segments[cs] << ':' << cpu.ip;
        if (emulator->fault) {
            error << " exception " << unsigned(*emulator->vector);
        }
        throw std::runtime_error(error.str());
    }
    transfer_regs(cpu, emu, false);
    cpu.flags = emu->x86.R_EFLG;
    return emulator->vector;
}
