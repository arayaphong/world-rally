// From the repo root:
// c++ -std=c++17 -O2 -Irunner IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed/compare_terrain.cpp -lx86emu -o build/compare-terrain
// build/compare-terrain
#include "road_render_fast.h"
#include <cassert>
#include <iostream>
#include <memory>

namespace {
constexpr unsigned object = 0x101000;
constexpr unsigned jump = object + road_render::terrain_jump_offset;
constexpr unsigned end = object + road_render::terrain_pixels_offset + road_render::terrain_code.size();
constexpr unsigned framebuffer = 0x300000;
constexpr unsigned texture = 0x330000;

struct Fixture {
    std::vector<uint8_t> ram = std::vector<uint8_t>(0x400000);
    std::unique_ptr<x86emu_t, decltype(&x86emu_done)> cpu{x86emu_new(0, 0), &x86emu_done};
    bool enabled;
    unsigned hits = 0;

    Fixture(unsigned width, unsigned step, unsigned stride, unsigned flags, bool enable) : enabled(enable)
    {
        auto& x = cpu->x86;
        for (size_t page = 0; page < ram.size(); page += X86EMU_PAGE_SIZE) {
            x86emu_set_page(cpu.get(), page, ram.data() + page);
            x86emu_set_perm(cpu.get(), page, page + X86EMU_PAGE_SIZE - 1, X86EMU_PERM_RWX | X86EMU_PERM_VALID);
        }
        x.R_CR0 = 1;
        x.seg[R_CS_INDEX] = {0, 0xffffffff, 8, 0x049b};
        x.seg[R_DS_INDEX] = {0, 0xffffffff, 16, 0x0493};
        x.R_EIP = jump;
        x.R_EAX = end - width * sizeof(road_render::terrain_pixel);
        x.R_ECX = step;
        x.R_EBX = stride;
        x.R_ESI = texture;
        x.R_EDI = framebuffer + 179 * 320 + 4;
        x.R_EFLG = flags;
        std::copy(road_render::terrain_code.begin(), road_render::terrain_code.end(),
                  ram.begin() + object + road_render::terrain_pixels_offset);
        const uint8_t wrapper[] = {0x53, 0x57, 0xff, 0xe0};
        std::copy(std::begin(wrapper), std::end(wrapper), ram.begin() + jump - 2);
        for (unsigned i = 0; i < 4; ++i) ram[object + 0x665 + i] = framebuffer >> (8 * i);
        for (unsigned i = texture - 0x1000; i < texture + 0x1000; ++i) ram[i] = (i ^ (i >> 3)) * 29;
        cpu->_private = this;
        x86emu_set_code_handler(cpu.get(), [](x86emu_t* emu) {
            auto& f = *static_cast<Fixture*>(emu->_private);
            if (f.enabled && emu->x86.R_EIP == jump)
                f.hits += road_render::terrain_span(emu->x86, f.ram, object);
            return int(emu->x86.R_EIP == end);
        });
    }

    void run()
    {
        cpu->max_instr = 5000;
        x86emu_run(cpu.get(), X86EMU_RUN_MAX_INSTR);
        assert(cpu->x86.R_EIP == end);
    }

    void check_fallback()
    {
        const auto before = cpu->x86;
        const auto contents = ram;
        assert(!road_render::terrain_span(cpu->x86, ram, object));
        assert(ram == contents && !std::memcmp(&before, &cpu->x86, sizeof(before)));
    }
};
}

int main()
{
    for (unsigned width : {1u, 2u, 63u, 319u, 320u}) {
        for (unsigned step : {0u, 0x12340056u, 0xfffffffeu}) {
            for (unsigned stride : {0u, 1u, 0xffffffffu}) {
                Fixture control(width, step, stride, 0xe97, false);
                Fixture native(width, step, stride, 0xe97, true);
                control.run();
                native.run();
                assert(control.ram == native.ram);
                const auto& a = control.cpu->x86;
                const auto& b = native.cpu->x86;
                assert(!std::memcmp(&a.gen, &b.gen, sizeof(a.gen)));
                assert(!std::memcmp(&a.spc, &b.spc, sizeof(a.spc)));
                assert(native.hits == (width > 1) && a.R_TSC == 1 + 5 * width);
            }
        }
    }
    Fixture f(320, 0, 1, 0x202, true);
    auto& x = f.cpu->x86;
    x.R_DS_LIMIT = texture + 318;  // only the last texel is out of bounds
    f.check_fallback();
    x.R_DS_LIMIT = 0xffffffff;
    x.R_ESI = x.R_EDI - 318;       // overlap only at the end of the span
    f.check_fallback();
    x.R_ESI = texture;
    ++x.R_EAX;                     // invalid instruction boundary
    f.check_fallback();
    --x.R_EAX;
    f.ram[end - 13] ^= 1;          // modified interior instruction
    f.check_fallback();
    f.ram[end - 13] ^= 1;
    f.ram[jump + 1] ^= 1;
    f.check_fallback();
    f.ram[jump + 1] ^= 1;
    x.R_EFLG |= 0x100;
    f.check_fallback();
    x.R_EFLG &= ~0x100u;
    x.R_EDI = framebuffer + 64000 - 319;
    f.check_fallback();
    x.R_EDI = framebuffer;
    x.R_CS_BASE = 0x100;
    f.check_fallback();
    std::cout << "45 libx86emu comparisons passed (RAM, GPRs, flags, IP). "
              << "8 fallback cases preserved every register and RAM byte.\n";
}
