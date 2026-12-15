// From the repository root, run each line in the same shell.
// e=IMPLEMENTATION_LOG/evidence/2026-12-13-road-sprite-threads
// python3 -B "$e/verify_pixels.py" build/detach-window-thread.3HRWas/final/game build/sprite-kernel-replay --modes 0 --kernel-fixtures
// c++ -std=c++17 -O2 -pthread -Irunner "$e/check_pixels.cpp" -lx86emu -o build/check-pixels
// build/check-pixels build/sprite-kernel-replay/0/guest/kernels
#include "road_sprite_pixels.h"

#include <algorithm>
#include <cassert>
#ifdef NDEBUG
#error "The pixel comparator requires assertions enabled"
#endif
#include <filesystem>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>

namespace fs = std::filesystem;
constexpr std::uint32_t object = 0x101000;

void read_file(const fs::path &file, void *p, size_t size)
{
    std::ifstream in(file, std::ios::binary);
    if (!in.read(static_cast<char *>(p), size) || in.peek() != EOF)
        throw std::runtime_error(file.string());
}

struct Fixture {
    std::vector<std::uint8_t> ram;
    std::unique_ptr<x86emu_t, decltype(&x86emu_done)> cpu{x86emu_new(0, 0), &x86emu_done};
    road_sprite::SpriteBands bands;
    unsigned stop;
    bool native;
    unsigned hits = 0;

    Fixture(const fs::path &prefix, bool use, bool threaded)
        : ram(fs::file_size(prefix.string() + ".before.ram")), bands(threaded), native(use)
    {
        read_file(prefix.string() + ".before.ram", ram.data(), ram.size());
        x86emu_regs_t r{}, end{};
        read_file(prefix.string() + ".before.regs", &r, sizeof(r));
        read_file(prefix.string() + ".after.regs", &end, sizeof(end));
        auto &x = cpu->x86;
        x.gen = r.gen;
        x.spc = r.spc;
        std::copy(std::begin(r.seg), std::end(r.seg), x.seg);
        std::copy(std::begin(r.crx), std::end(r.crx), x.crx);
        stop = end.R_EIP;
        for (unsigned i = 0; i < ram.size(); i += X86EMU_PAGE_SIZE) {
            x86emu_set_page(cpu.get(), i, ram.data() + i);
            x86emu_set_perm(cpu.get(), i, i + X86EMU_PAGE_SIZE - 1, X86EMU_PERM_RWX | X86EMU_PERM_VALID);
        }
        const auto fb = road_sprite::detail::guest_dword(ram.data() + object + 0x665);
        bands.begin(fb, ram.data() + fb);
        cpu->_private = this;
        x86emu_set_code_handler(cpu.get(), [](x86emu_t *emu) {
            auto &f = *static_cast<Fixture *>(emu->_private);
            auto &x = emu->x86;
            if (x.R_EIP == f.stop)
                return 1;
            if (f.native && (x.R_EIP == object + road_sprite::scenery_rows_pc ||
                             x.R_EIP == object + road_sprite::hero_row_pc ||
                             x.R_EIP == object + road_sprite::car_rows_pc))
                if (road_sprite::native_pixels(x, f.ram, object, f.bands)) {
                    ++f.hits;
                    f.bands.flush();
                }
            return 0;
        });
    }
    void run()
    {
        cpu->max_instr = 500000;
        x86emu_run(cpu.get(), X86EMU_RUN_MAX_INSTR);
        assert(cpu->x86.R_EIP == stop);
    }
    void reject()
    {
        auto &x = cpu->x86;
        const auto saved = x;
        const auto before = ram;
        if (road_sprite::native_pixels(x, ram, object, bands))
            throw std::runtime_error("bad input accepted");
        bands.flush();
        assert(!std::memcmp(&x, &saved, sizeof(x)) && before == ram);
    }
};

int main(int argc, char **argv)
{
    if (argc != 2) {
        std::cerr << "Usage: check-pixels fixture-directory\n";
        return 2;
    }
    const fs::path dir = argv[1];
    for (const auto key : {0, 1, 2, 4, 5})
        for (int j = 1; j <= 2; ++j) {
            const auto prefix = dir / (std::to_string(key) + "-" + std::to_string(j));
            Fixture guest(prefix, false, false), native(prefix, true, true);
            guest.run();
            native.run();
            const auto &expected_cpu = guest.cpu->x86;
            const auto &actual_cpu = native.cpu->x86;
            std::vector<uint8_t> expected(guest.ram.size());
            read_file(prefix.string() + ".after.ram", expected.data(), expected.size());
            const auto fb = guest.bands.base();
            assert(std::equal(expected.begin() + fb, expected.begin() + fb + 64000, guest.ram.begin() + fb));
            if (guest.ram != native.ram ||
                std::memcmp(&expected_cpu.gen, &actual_cpu.gen, sizeof(expected_cpu.gen)) ||
                std::memcmp(&expected_cpu.spc, &actual_cpu.spc, sizeof(expected_cpu.spc))) {
                auto first = std::mismatch(guest.ram.begin(), guest.ram.end(), native.ram.begin()).first -
                             guest.ram.begin();
                std::cerr << prefix << " first_memory_difference " << std::hex << first << " eax "
                          << expected_cpu.R_EAX << " " << actual_cpu.R_EAX << " flags " << expected_cpu.R_EFLG
                          << " " << actual_cpu.R_EFLG << std::endl;
                return 1;
            }
            std::cout << prefix.filename() << " native_entries=" << native.hits
                      << " matched framebuffer, full RAM, GPRs, IP and flags\n";
            assert(native.hits == static_cast<unsigned>(key != 0 || j != 1));
        }
    {
        // The recorded fixtures contain three of the four clipping paths.
        // Exercise the fourth guest clip branch with valid 350-wide RLE rows.
        Fixture guest(dir / "1-2", false, false), native(dir / "1-2", true, true);
        for (auto *f : {&guest, &native}) {
            auto &x = f->cpu->x86;
            const int left = -20, width = 350;
            std::memcpy(f->ram.data() + object + 0x33eac, &left, 4);
            std::memcpy(f->ram.data() + object + 0x33eb4, &width, 4);
            x.R_EDI = f->bands.base() + 320 * 99;
            x.R_ECX = 3;
            x.R_ESI = 0x680000;
            x.R_EBP = 0x650000;
            unsigned pos = x.R_ESI;
            for (unsigned y = 0; y < 3; ++y) {
                std::memcpy(f->ram.data() + x.R_EBP + y * 4, &pos, 4);
                for (const auto &run :
                     std::array<std::array<unsigned, 2>, 3>{{{3, 22}, {9, 200}, {45, 71}}}) {
                    f->ram[pos++] = run[0];
                    f->ram[pos++] = run[1];
                    for (unsigned i = 0; i < run[1]; ++i)
                        f->ram[pos++] = (y * 10 + i) & 255;
                }
            }
            std::memcpy(f->ram.data() + x.R_EBP + 12, &pos, 4);
        }
        guest.run();
        native.run();
        assert(guest.ram == native.ram && native.hits == 1 && native.bands.parallel_batches == 1);
        assert(!std::memcmp(&guest.cpu->x86.gen, &native.cpu->x86.gen, sizeof(guest.cpu->x86.gen)));
        assert(!std::memcmp(&guest.cpu->x86.spc, &native.cpu->x86.spc, sizeof(guest.cpu->x86.spc)));
        std::cout << "Both-side clip with 350-pixel rows crossing the band boundary: exact RAM, GPRs, IP and "
                     "flags\n";
    }
    {
        Fixture guest(dir / "0-2", true, false);
        const auto saved = guest.cpu->x86.R_ESI;
        guest.cpu->x86.R_ESI = guest.bands.base();
        guest.reject();
        guest.cpu->x86.R_ESI = saved;
        guest.ram[object + 0x3473f] ^= 1;
        guest.reject();
        guest.ram[object + 0x3473f] ^= 1;
        guest.ram[saved + 1] = 255;
        guest.reject();
    }
    {
        Fixture guest(dir / "4-1", true, false);
        guest.cpu->x86.R_ESI = guest.bands.base();
        guest.reject();
        guest.cpu->x86.R_ESI = 0x300000;
        guest.ram[guest.cpu->x86.R_EBX] = 255;
        guest.reject();
    }
    {
        Fixture guest(dir / "5-1", true, false);
        guest.ram[guest.cpu->x86.R_EIP + 2] ^= 1;
        guest.reject();
        guest.ram[guest.cpu->x86.R_EIP + 2] ^= 1;
        guest.cpu->x86.R_EDI = guest.bands.base() + 64000;
        guest.reject();
    }
    std::cout << "7 unsupported/malformed cases left all registers and RAM unchanged\n";
}
