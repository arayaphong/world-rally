// Independent libx86emu checks of wall directions and unsupported inputs.
// Build and run instructions are in wall-check.md.
#include "road_sprite_wall.h"

#include <cassert>
#include <fstream>
#include <iostream>
#include <iterator>
#include <memory>

namespace {
constexpr unsigned object = 0x100000, framebuffer = 0x200000, texture = 0x300000;

struct Fixture {
    std::unique_ptr<x86emu_t, decltype(&x86emu_done)> cpu{x86emu_new(0, 0), &x86emu_done};
    std::vector<std::uint8_t> ram = std::vector<std::uint8_t>(texture + 0x1000);
    road_sprite::SpriteBands bands{true};
    unsigned offset, end;
    bool accelerate, accepted = false;

    Fixture(const std::vector<std::uint8_t>& le, unsigned entry, unsigned count,
            int stride, bool native) : offset(entry), accelerate(native)
    {
        for (unsigned p = 0; p < ram.size(); p += X86EMU_PAGE_SIZE) {
            x86emu_set_page(cpu.get(), p, ram.data()+p);
            x86emu_set_perm(cpu.get(), p, p + X86EMU_PAGE_SIZE-1, X86EMU_PERM_RWX|X86EMU_PERM_VALID);
        }
        auto& x = cpu->x86;
        x.R_CR0 = 1;
        x.seg[R_CS_INDEX] = {0, UINT32_MAX, 8, 0x049b};
        x.seg[R_DS_INDEX] = x.seg[R_ES_INDEX] = {0, UINT32_MAX, 16, 0x0493};
        std::copy_n(le.begin()+0x24cd1, 0x2830f-0x24cd1, ram.begin()+object+0x24cd1);
        for (unsigned i = texture-0x1000; i < ram.size(); ++i)
            ram[i] = static_cast<std::uint8_t>(i*13 + i/5);

        const bool column = offset == road_sprite::wall_column_jump || offset == road_sprite::wall_mirror_column_jump;
        x.R_EIP = object + offset;
        x.R_EDI = framebuffer + (column ? (count == 200 ? 199u : 101u) * 320 : 32000u-2u);
        x.R_ESI = texture; x.R_EFLG = 0xad7; x.R_EDX = stride;
        x.R_EBX = 0xc3151f45; x.R_EBP = 0x1234;
        x.R_EAX = x.R_ECX = 0xf16b5de0;
        if (offset == road_sprite::wall_generated_offset) {
            x.R_EBX = stride+1;
            auto pos = x.R_EIP;
            // Alternate EBX/EDX steps and include both an odd alignment prefix
            // and a single AL suffix, so final AH is observable when count is odd.
            for (unsigned i = 0; i < count;) {
                const bool single = i == 0 || i+1 == count;
                const std::uint8_t low[] = {0x8a,0x06,0x03,std::uint8_t(i%3 ? 0xf3 : 0xf2)};
                pos = std::copy(std::begin(low), std::end(low), ram.begin()+pos) - ram.begin();
                ++i;
                if (single) {
                    ram[pos++] = 0xaa;
                } else {
                    const std::uint8_t high[] = {0x8a,0x26,0x03,std::uint8_t(i%3 ? 0xf3 : 0xf2),0x66,0xab};
                    pos = std::copy(std::begin(high), std::end(high), ram.begin()+pos) - ram.begin();
                    ++i;
                }
            }
            ram[pos]=0xc3;
            end=pos;
        } else if (column) {
            end = x.R_EIP + 2 + 200 * 11;
            x.R_ECX = end - count * 11;
        } else {
            end = x.R_EIP + 2 + 160 * 14;
            x.R_EAX = end - (count / 2) * 14;
        }
        bands.begin(framebuffer, ram.data()+framebuffer);
        cpu->_private = this;
        x86emu_set_code_handler(cpu.get(), [](x86emu_t* emu) {
            auto& f = *static_cast<Fixture*>(emu->_private);
            if (f.accelerate && emu->x86.R_EIP == object+f.offset)
                f.accepted = road_sprite::wall_pixels(emu->x86, f.ram, object, f.bands);
            return int(emu->x86.R_EIP == f.end);
        });
    }

    void run()
    {
        cpu->max_instr = 10000;
        x86emu_run(cpu.get(), X86EMU_RUN_MAX_INSTR);
        assert(cpu->x86.R_EIP == end);
        bands.end();
    }

    void expect_fallback()
    {
        auto old = cpu->x86;
        auto contents = ram;
        assert(!road_sprite::wall_pixels(cpu->x86, ram, object, bands));
        bands.flush();
        assert(ram == contents && !std::memcmp(&old, &cpu->x86, sizeof(old)));
    }
};
}

int main(int argc, char** argv)
{
    if (argc != 2) return 2;
    std::ifstream file(argv[1],std::ios::binary);
    const std::vector<std::uint8_t> binary{std::istreambuf_iterator<char>(file), {}};
    // Parse the LE file's data-pages offset. The prepared ROAD object starts at page 1.
    unsigned le_header=0;
    for (unsigned i = 0; i+0x84 < binary.size(); ++i)
        if (binary[i]=='L' && binary[i+1]=='E' && binary[i+2]==0 && binary[i+3]==0) { le_header=i; break; }
    assert(le_header != 0);
    std::uint32_t pages=0;
    for (unsigned i=0; i<4; ++i) pages |= std::uint32_t{binary[le_header+0x80+i]} << (8*i);
    assert(pages < binary.size() && binary.size()-pages >= 0x2830f);
    std::vector<std::uint8_t> le(binary.begin()+pages, binary.end());
    unsigned trials=0;
    for (unsigned entry : {road_sprite::wall_generated_offset, road_sprite::wall_forward_jump,
                           road_sprite::wall_reverse_jump, road_sprite::wall_column_jump,road_sprite::wall_mirror_column_jump}) {
        const bool column=entry==road_sprite::wall_column_jump || entry==road_sprite::wall_mirror_column_jump;
        const std::array<unsigned,4> counts={2u,6u,entry==road_sprite::wall_generated_offset ? 37u : 38u, column ? 200u:320u};
        for (unsigned count : counts) {
            for (int stride : {-2,0,3}) {
                Fixture original(le,entry,count,stride,false), native(le,entry,count,stride,true);
                original.run();
                native.run();
                auto& a=original.cpu->x86; auto& b=native.cpu->x86;
                assert(native.accepted==(count>=4));
                assert(original.ram==native.ram && !std::memcmp(&a.gen,&b.gen,sizeof(a.gen)) &&
                       a.R_EFLG==b.R_EFLG && a.R_EIP==b.R_EIP);
                ++trials;
            }
        }
    }
    Fixture f(le,road_sprite::wall_generated_offset,64,1,true);
    auto& x=f.cpu->x86;
    x.R_EFLG |= 0x400; f.expect_fallback(); x.R_EFLG &= ~0x400u;
    x.R_ESI=framebuffer; f.expect_fallback(); x.R_ESI=texture;
    x.R_EDI=framebuffer+64000-63; f.expect_fallback(); x.R_EDI=framebuffer;
    x.R_DS_LIMIT=texture+1; f.expect_fallback(); x.R_DS_LIMIT=UINT32_MAX;
    f.ram[f.end-1]=0xcc; f.expect_fallback();
    std::cout << trials << " RAM/GPR/EFLAGS/IP differentials passed, including mirrored rows and columns; "
              << "5 unsupported cases preserved registers and RAM.\n";
}
