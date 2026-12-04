#include "real_mode.h"

#include <iomanip>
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

std::uint32_t RealMode::fetch(unsigned bytes)
{
    const auto value = read(cs, cpu.ip, bytes);
    cpu.ip = static_cast<std::uint16_t>(cpu.ip + bytes);
    return value;
}

RealMode::ModRM RealMode::decode_modrm(Segment segment)
{
    const auto encoded = fetch();
    const auto mode = encoded >> 6;
    const auto rm = encoded & 7;
    ModRM operand{mode == 3, rm, (encoded >> 3) & 7, 0, segment};
    if (mode == 3) {
        return operand;
    }
    if (mode == 0) {
        switch (rm) {
        case 5: operand.offset = static_cast<std::uint16_t>(reg(di)); return operand;
        case 6: operand.offset = static_cast<std::uint16_t>(fetch(2)); return operand;
        case 7: operand.offset = static_cast<std::uint16_t>(reg(bx)); return operand;
        }
    }
    if (mode == 1 && (rm == 4 || rm == 7)) {
        const auto base = rm == 4 ? si : bx;
        const auto displacement = fetch();
        operand.offset = static_cast<std::uint16_t>(
            reg(base) + (displacement < 0x80 ? displacement : displacement - 0x100));
        return operand;
    }
    throw std::runtime_error("unsupported ModR/M addressing");
}

std::uint32_t RealMode::read_rm(const ModRM& operand, unsigned bytes) const
{
    return operand.in_register ? reg(operand.rm, bytes) : read(operand.segment, operand.offset, bytes);
}

void RealMode::write_rm(const ModRM& operand, std::uint32_t value, unsigned bytes)
{
    if (operand.in_register) {
        set_reg(operand.rm, value, bytes);
    } else {
        write(operand.segment, operand.offset, value, bytes);
    }
}

void RealMode::push(std::uint32_t value, unsigned bytes)
{
    const auto offset = static_cast<std::uint16_t>(reg(sp) - bytes);
    set_reg(sp, offset);
    write(ss, offset, value, bytes);
}

std::uint32_t RealMode::pop(unsigned bytes)
{
    const auto offset = static_cast<std::uint16_t>(reg(sp));
    const auto value = read(ss, offset, bytes);
    set_reg(sp, offset + bytes);
    return value;
}

std::uint32_t RealMode::add(std::uint32_t left, std::uint32_t right, unsigned bytes)
{
    const auto sum = std::uint64_t{left} + right;
    const auto result = static_cast<std::uint32_t>(sum) & mask(bytes);
    cpu.carry = sum > mask(bytes);
    cpu.zero = result == 0;
    const auto high_bit = std::uint32_t{1} << (8 * bytes - 1);
    cpu.sign = (result & high_bit) != 0;
    cpu.overflow = ((left ^ result) & (right ^ result) & high_bit) != 0;
    return result;
}

std::uint32_t RealMode::sub(std::uint32_t left, std::uint32_t right, unsigned bytes)
{
    const auto result = (left - right) & mask(bytes);
    cpu.carry = left < right;
    cpu.zero = result == 0;
    const auto high_bit = std::uint32_t{1} << (8 * bytes - 1);
    cpu.sign = (result & high_bit) != 0;
    cpu.overflow = ((left ^ right) & (left ^ result) & high_bit) != 0;
    return result;
}

std::optional<std::uint8_t> RealMode::step()
{
    const auto start = cpu.ip;
    auto opcode = fetch();
    unsigned operand_bytes = 2;
    auto data_segment = ds;
    while (opcode == 0x66 || opcode == 0x2e) {
        if (opcode == 0x66) {
            operand_bytes = 4;
        } else {
            data_segment = cs;
        }
        opcode = fetch();
    }
    const auto jump = [this](std::uint32_t displacement) {
        cpu.ip = static_cast<std::uint16_t>(cpu.ip + displacement);
    };
    const auto branch = [this, &jump](bool taken) {
        const auto displacement = fetch();
        if (taken) {
            jump(displacement < 0x80 ? displacement : displacement - 0x100);
        }
    };

    switch (opcode) {
    case 0x06: push(cpu.segments[es], operand_bytes); return {};
    case 0x07: cpu.segments[es] = static_cast<std::uint16_t>(pop(operand_bytes)); return {};
    case 0x1e: push(cpu.segments[ds], operand_bytes); return {};
    case 0x1f: cpu.segments[ds] = static_cast<std::uint16_t>(pop(operand_bytes)); return {};
    case 0x2a:
    case 0x2b: {
        const auto operand = decode_modrm(data_segment);
        const auto bytes = opcode == 0x2a ? 1u : operand_bytes;
        const auto result = sub(reg(operand.reg, bytes), read_rm(operand, bytes), bytes);
        set_reg(operand.reg, result, bytes);
        return {};
    }
    case 0x05: set_reg(ax, add(reg(ax, operand_bytes), fetch(operand_bytes), operand_bytes), operand_bytes); return {};
    case 0x3c: sub(reg(ax, 1), fetch(), 1); return {};
    case 0x60: {
        const auto saved_sp = reg(sp, operand_bytes);
        for (unsigned index = ax; index <= di; ++index) {
            push(index == sp ? saved_sp : reg(index, operand_bytes), operand_bytes);
        }
        return {};
    }
    case 0x61:
        for (int index = di; index >= ax; --index) {
            const auto value = pop(operand_bytes);
            if (index != sp) {
                set_reg(index, value, operand_bytes);
            }
        }
        return {};
    case 0x72: branch(cpu.carry); return {};
    case 0x73: branch(!cpu.carry); return {};
    case 0x74: branch(cpu.zero); return {};
    case 0x75: branch(!cpu.zero); return {};
    case 0x77: branch(!cpu.carry && !cpu.zero); return {};
    case 0x7e: branch(cpu.zero || cpu.sign != cpu.overflow); return {};
    case 0x80: case 0x81: case 0x83: {
        const auto operand = decode_modrm(data_segment);
        const auto bytes = opcode == 0x80 ? 1u : operand_bytes;
        auto immediate = fetch(opcode == 0x83 ? 1 : bytes);
        if (opcode == 0x83 && immediate >= 0x80) {
            immediate = (immediate - 0x100) & mask(bytes);
        }
        const auto left = read_rm(operand, bytes);
        if (operand.reg == 0) {
            write_rm(operand, add(left, immediate, bytes), bytes);
            return {};
        }
        if (operand.reg == 4) {
            const auto result = left & immediate;
            write_rm(operand, result, bytes);
            cpu.carry = false;
            cpu.zero = result == 0;
            cpu.sign = (result >> (8 * bytes - 1)) != 0;
            cpu.overflow = false;
            return {};
        }
        if (operand.reg == 5) {
            write_rm(operand, sub(left, immediate, bytes), bytes);
            return {};
        }
        if (operand.reg == 7) {
            sub(left, immediate, bytes);
            return {};
        }
        break;
    }
    case 0x89: case 0x8a: case 0x8b: {
        const auto operand = decode_modrm(data_segment);
        const auto bytes = opcode == 0x8a ? 1u : operand_bytes;
        if (opcode == 0x89) {
            write_rm(operand, reg(operand.reg, bytes), bytes);
        } else {
            set_reg(operand.reg, read_rm(operand, bytes), bytes);
        }
        return {};
    }
    case 0x8c: case 0x8e: {
        const auto operand = decode_modrm(data_segment);
        if (operand.reg > ds || (opcode == 0x8e && operand.reg == cs)) {
            break;
        }
        if (opcode == 0x8c) {
            write_rm(operand, cpu.segments[operand.reg], 2);
        } else {
            cpu.segments[operand.reg] = static_cast<std::uint16_t>(read_rm(operand, 2));
        }
        return {};
    }
    case 0x90: return {};
    case 0xa0: set_reg(ax, read(data_segment, static_cast<std::uint16_t>(fetch(2))), 1); return {};
    case 0xa1: set_reg(ax, read(data_segment, static_cast<std::uint16_t>(fetch(2)), operand_bytes), operand_bytes); return {};
    case 0xa2: write(data_segment, static_cast<std::uint16_t>(fetch(2)), reg(ax, 1)); return {};
    case 0xa3: write(data_segment, static_cast<std::uint16_t>(fetch(2)), reg(ax, operand_bytes), operand_bytes); return {};
    case 0xc3: cpu.ip = static_cast<std::uint16_t>(pop(2)); return {};
    case 0xc6: case 0xc7: {
        const auto operand = decode_modrm(data_segment);
        if (operand.reg != 0) {
            break;
        }
        const auto bytes = opcode == 0xc6 ? 1u : operand_bytes;
        write_rm(operand, fetch(bytes), bytes);
        return {};
    }
    case 0xcd: return static_cast<std::uint8_t>(fetch());
    case 0xc1: case 0xd1: case 0xd3: {
        const auto operand = decode_modrm(data_segment);
        if (operand.reg != 4) {
            break;
        }
        const auto count = (opcode == 0xc1 ? fetch() : opcode == 0xd3 ? reg(cx, 1) : 1u) & 0x1f;
        if (count == 0) {
            return {};
        }
        const auto value = read_rm(operand, operand_bytes);
        const auto bits = operand_bytes * 8;
        const auto result = (value << count) & mask(operand_bytes);
        cpu.carry = count <= bits && ((value >> (bits - count)) & 1) != 0;
        cpu.zero = result == 0;
        cpu.sign = (result >> (bits - 1)) != 0;
        if (count == 1) {
            cpu.overflow = cpu.sign != cpu.carry;
        }
        write_rm(operand, result, operand_bytes);
        return {};
    }
    case 0xe8: case 0xe9: {
        const auto displacement = fetch(2);
        if (opcode == 0xe8) {
            push(cpu.ip, 2);
        }
        jump(displacement);
        return {};
    }
    case 0xeb: branch(true); return {};
    case 0xf2:
        if (fetch() != 0xae) {
            break;
        }
        // No instruction on this path sets DF. Use 16-bit DI and CX for the scan.
        while (reg(cx) != 0) {
            const auto offset = static_cast<std::uint16_t>(reg(di));
            sub(reg(ax, 1), read(es, offset), 1);
            set_reg(di, offset + 1);
            set_reg(cx, reg(cx) - 1);
            if (cpu.zero) {
                break;
            }
        }
        return {};
    case 0xf3: {
        const auto operation = fetch();
        if (operation != 0xa4 && operation != 0xaa) {
            break;
        }
        // REP uses 16-bit indexes and count here, with DF clear.
        while (reg(cx) != 0) {
            auto value = reg(ax, 1);
            if (operation == 0xa4) {
                value = read(data_segment, reg(si));
                set_reg(si, reg(si) + 1);
            }
            write(es, reg(di), value);
            set_reg(di, reg(di) + 1);
            set_reg(cx, reg(cx) - 1);
        }
        return {};
    }
    case 0xf7: {
        const auto operand = decode_modrm(data_segment);
        if (operand.reg != 3) {
            break;
        }
        write_rm(operand, sub(0, read_rm(operand, operand_bytes), operand_bytes), operand_bytes);
        return {};
    }
    case 0xfb: return {}; // STI has no externally delivered interrupts in this run.
    case 0xff: {
        const auto operand = decode_modrm(data_segment);
        if (operand.reg != 2 || operand_bytes != 2) {
            break;
        }
        const auto target = read_rm(operand, 2);
        push(cpu.ip, 2);
        cpu.ip = static_cast<std::uint16_t>(target);
        return {};
    }
    }

    if (opcode >= 0x48 && opcode <= 0x4f) {
        const auto index = opcode - 0x48;
        const auto saved_carry = cpu.carry;
        const auto result = sub(reg(index, operand_bytes), 1, operand_bytes);
        set_reg(index, result, operand_bytes);
        cpu.carry = saved_carry;
        return {};
    }
    if (opcode >= 0x50 && opcode <= 0x57) {
        push(reg(opcode - 0x50, operand_bytes), operand_bytes);
        return {};
    }
    if (opcode >= 0x58 && opcode <= 0x5f) {
        set_reg(opcode - 0x58, pop(operand_bytes), operand_bytes);
        return {};
    }
    if (opcode >= 0xb0 && opcode <= 0xbf) {
        const auto bytes = opcode < 0xb8 ? 1u : operand_bytes;
        set_reg(opcode & 7, fetch(bytes), bytes);
        return {};
    }
    std::ostringstream message;
    message << std::hex << "unsupported opcode or form " << opcode << " at "
            << cpu.segments[cs] << ':' << start;
    throw std::runtime_error(message.str());
}
