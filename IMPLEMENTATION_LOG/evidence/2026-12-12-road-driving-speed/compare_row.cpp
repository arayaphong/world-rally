#include "road_render_fast.h"
#include <cassert>
#include <chrono>
#include <iostream>
#include <memory>

struct Fixture {
    std::vector<uint8_t> ram = std::vector<uint8_t>(0x120000);
    std::unique_ptr<x86emu_t, decltype(&x86emu_done)> cpu{x86emu_new(0, 0), &x86emu_done};
    static constexpr std::uint32_t pc = 0x2000;
    bool fast;
    unsigned native = 0;
    explicit Fixture(bool accelerated) : fast(accelerated) {
        auto& x = cpu->x86;
        for (size_t p = 0; p < ram.size(); p += X86EMU_PAGE_SIZE) {
            x86emu_set_page(cpu.get(), p, &ram[p]);
            x86emu_set_perm(cpu.get(), p, p + X86EMU_PAGE_SIZE - 1, X86EMU_PERM_RWX | X86EMU_PERM_VALID);
        }
        x.R_CR0 = 1;
        x.seg[R_CS_INDEX] = {0x10000, 0xfffff, 8, 0x049b};
        x.seg[R_DS_INDEX] = {0x1000, 0xfffff, 16, 0x0493};
        x.seg[R_SS_INDEX] = {0x800, 0xfffff, 24, 0x0493};
        x.R_EBP = 0x9004;
        x.R_EAX = 0x6001;
        x.R_EDX = 0x22000;
        x.R_EBX = 0x4242;
        x.R_ESI = 0x6969;
        x.R_EDI = 0xcafebabe;
        x.R_ESP = 0x9000;
        x.R_EFLG = 0x646;
        x.R_EIP = pc;
        std::copy(std::begin(road_render::sample_loop), std::end(road_render::sample_loop), &ram[x.R_CS_BASE + pc]);
        for (int i = -200; i < 1024; ++i) ram[x.R_DS_BASE + x.R_EDX + i] = i * 13;
        for (int i = 0; i < 320; ++i) write32(x.R_DS_BASE + x.R_EAX + 0x1c + i * 4, (i * 29) % 450 - 103);
        write32(x.R_SS_BASE + x.R_EBP - 0x14, 0xa0027 - x.R_DS_BASE);
        cpu->_private = this;
        x86emu_set_code_handler(cpu.get(), [](x86emu_t* e) {
            auto& fixture = *static_cast<Fixture*>(e->_private);
            if (e->x86.R_EIP == pc && fixture.fast) fixture.native += road_render::sample_row(e->x86, fixture.ram);
            return int(e->x86.R_EIP == pc + sizeof(road_render::sample_loop));
        });
    }
    void write32(std::uint32_t p, std::uint32_t v) {
        for (int b = 0; b < 4; ++b) ram[p+b] = v >> (8*b);
    }
    void run() {
        auto& x = cpu->x86;
        x.R_EIP = pc;
        x.R_ECX = 0;
        cpu->max_instr = x.R_TSC + 3500;
        x86emu_run(cpu.get(), X86EMU_RUN_MAX_INSTR);
        assert(x.R_EIP == pc + sizeof(road_render::sample_loop));
    }
};

int main() {
    Fixture slow(false), fast(true);
    slow.run(); fast.run();
    assert(slow.ram == fast.ram);
    const auto& a = slow.cpu->x86;
    const auto& b = fast.cpu->x86;
    assert(!std::memcmp(&a.gen, &b.gen, sizeof(a.gen)) && !std::memcmp(&a.spc, &b.spc, sizeof(a.spc)));
    assert(fast.native == 1 && a.R_TSC == 1760 && b.R_TSC == 11);
    std::cout << "one_row_guest_instructions_control=" << a.R_TSC << " native=" << b.R_TSC << "\n";
    for (auto* f : {&slow, &fast}) {
        const auto start = std::chrono::steady_clock::now();
        for (int i = 0; i < 2000; ++i) f->run();
        std::cout << (f->fast ? "native" : "control") << "_2000_rows_ms="
                  << std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count() << "\n";
    }
    assert(slow.ram == fast.ram);
    auto& x = fast.cpu->x86;
    x.R_EIP = Fixture::pc;
    x.R_ECX = 0;
    auto expect_fallback = [&]() {
        const auto before = fast.ram;
        assert(!road_render::sample_row(x, fast.ram) && fast.ram == before && !x.R_ECX);
    };
    // The first 317 pixels could be valid before hitting a fault or read-after-write hazard.
    const auto last = x.R_DS_BASE + x.R_EAX + 0x1c + 317*4;
    fast.write32(last, 0xa0030 - x.R_DS_BASE - x.R_EDX);
    expect_fallback();
    fast.write32(last, 0xdeadbeef - x.R_EDX);
    expect_fallback();
    fast.write32(last, 7);
    fast.ram[x.R_CS_BASE + x.R_EIP + 1] ^= 1;
    expect_fallback();
    fast.ram[x.R_CS_BASE + x.R_EIP + 1] ^= 1;
    x.R_DS_LIMIT = 0x9000;
    expect_fallback();
    std::cout << "architectural_registers_flags_ram_equal=1 partial_write_fallbacks=4\n";
}
