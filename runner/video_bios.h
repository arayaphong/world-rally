#pragma once

#include "real_mode.h"

#include <stdexcept>
#include <string>

struct VideoBios {
    unsigned mode = 0x03;
    std::array<std::uint8_t, 256 * 3> palette{};
    std::uint8_t pixel_mask = 0xff;
    unsigned palette_read = 0;
    unsigned palette_write = 0;

    bool dac(unsigned port, bool output, std::uint32_t& value)
    {
        switch (port) {
        case 0x3c6:
            if (output) {
                pixel_mask = value;
            } else {
                value = pixel_mask;
            }
            return true;
        case 0x3c7:
            if (output) {
                palette_read = (value & 0xff) * 3;
                return true;
            }
            return false;
        case 0x3c8:
            if (output) {
                palette_write = (value & 0xff) * 3;
            } else {
                value = palette_write / 3;
            }
            return true;
        case 0x3c9:
            if (output) {
                palette[palette_write] = value & 0x3f;
                palette_write = (palette_write + 1) % palette.size();
            } else {
                value = palette[palette_read];
                palette_read = (palette_read + 1) % palette.size();
            }
            return true;
        default: return false;
        }
    }

    void interrupt(RealMode& machine)
    {
        const auto ax = machine.reg(RealMode::ax);
        if (ax >> 8 == 0x0f) {
            const unsigned columns = mode == 0x13 ? 40 : 80;
            machine.set_reg(RealMode::ax, (columns << 8) | mode);
            machine.set_reg(RealMode::bx + 4, 0, 1); // BH: active display page.
        } else if (ax == 0x03 || ax == 0x13) {
            mode = ax;
            const auto crt_base = address(0x40, 0x63);
            machine.memory[crt_base] = 0xd4;
            machine.memory[crt_base + 1] = 0x03;
        } else {
            throw std::runtime_error("unsupported BIOS video request " + std::to_string(ax));
        }
    }
};
