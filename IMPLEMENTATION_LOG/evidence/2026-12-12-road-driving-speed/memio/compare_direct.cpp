#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <stdexcept>
#include <vector>
#include <x86emu.h>
struct Machine { std::vector<std::uint8_t> memory = std::vector<std::uint8_t>(4096*2); };
struct Context { Machine machine; x86emu_memio_handler_t original; };
Context& context(x86emu_t* emu) { return *static_cast<Context*>(emu->_private); }
unsigned handle_memory_io(x86emu_t* emu, std::uint32_t addr, std::uint32_t* value, unsigned type) {
    return context(emu).original(emu,addr,value,type);
}
template<class T, unsigned operation>
unsigned road_ram_access(x86emu_t* emu, std::uint32_t addr, std::uint32_t* value, unsigned type)
{
    const auto offset = addr & (X86EMU_PAGE_SIZE - 1);
    const auto& ctx = context(emu);
    if (addr >= ctx.machine.memory.size() || offset > X86EMU_PAGE_SIZE - sizeof(T))
        return handle_memory_io(emu, addr, value, type);

    auto& pt = *(*emu->mem->pdir)[addr >> (X86EMU_PAGE_BITS + X86EMU_PTABLE_BITS)];
    auto& page = pt[(addr >> X86EMU_PAGE_BITS) & ((1 << X86EMU_PTABLE_BITS) - 1)];
    constexpr unsigned req = operation == X86EMU_MEMIO_W ? X86EMU_PERM_W :
                             (operation == X86EMU_MEMIO_X ? X86EMU_PERM_X : X86EMU_PERM_R) | X86EMU_PERM_VALID;
    constexpr unsigned acc = operation == X86EMU_MEMIO_W ? X86EMU_ACC_W | X86EMU_PERM_VALID :
                             (operation == X86EMU_MEMIO_X ? X86EMU_ACC_X : X86EMU_ACC_R);
    constexpr std::uint32_t spread = sizeof(T) == 1 ? 1 : sizeof(T) == 2 ? 0x101 : 0x01010101u;
    T attrs;
    std::memcpy(&attrs, page.attr + offset, sizeof(T));
    if ((attrs & (req * spread)) != req * spread)
        return handle_memory_io(emu, addr, value, type);
    attrs |= acc * spread;
    std::memcpy(page.attr + offset, &attrs, sizeof(T));
    emu->mem->invalid = 0;
    if constexpr (operation == X86EMU_MEMIO_W) {
        T data = static_cast<T>(*value);
        std::memcpy(page.data + offset, &data, sizeof(T));
    } else {
        T data;
        std::memcpy(&data, page.data + offset, sizeof(T));
        *value = data;
    }
    return 0;
}

unsigned road_ram_io(x86emu_t* emu, std::uint32_t addr, std::uint32_t* value, unsigned type)
{
    switch (type) {
        case X86EMU_MEMIO_R | X86EMU_MEMIO_8: return road_ram_access<std::uint8_t, X86EMU_MEMIO_R>(emu, addr, value, type);
        case X86EMU_MEMIO_R | X86EMU_MEMIO_16: return road_ram_access<std::uint16_t, X86EMU_MEMIO_R>(emu, addr, value, type);
        case X86EMU_MEMIO_R | X86EMU_MEMIO_32: return road_ram_access<std::uint32_t, X86EMU_MEMIO_R>(emu, addr, value, type);
        case X86EMU_MEMIO_W | X86EMU_MEMIO_8: return road_ram_access<std::uint8_t, X86EMU_MEMIO_W>(emu, addr, value, type);
        case X86EMU_MEMIO_W | X86EMU_MEMIO_16: return road_ram_access<std::uint16_t, X86EMU_MEMIO_W>(emu, addr, value, type);
        case X86EMU_MEMIO_W | X86EMU_MEMIO_32: return road_ram_access<std::uint32_t, X86EMU_MEMIO_W>(emu, addr, value, type);
        case X86EMU_MEMIO_X | X86EMU_MEMIO_8: return road_ram_access<std::uint8_t, X86EMU_MEMIO_X>(emu, addr, value, type);
        case X86EMU_MEMIO_X | X86EMU_MEMIO_16: return road_ram_access<std::uint16_t, X86EMU_MEMIO_X>(emu, addr, value, type);
        case X86EMU_MEMIO_X | X86EMU_MEMIO_32: return road_ram_access<std::uint32_t, X86EMU_MEMIO_X>(emu, addr, value, type);
        default: return handle_memory_io(emu, addr, value, type);
    }
}

int main()
{
    Context rows[2];
    x86emu_t* cpu[2];
    for(int idx=0; idx<2; ++idx) {
        cpu[idx]=x86emu_new(0,0);
        cpu[idx]->_private=rows+idx;
        rows[idx].original=cpu[idx]->memio;
        for(size_t pos=0;pos<rows[idx].machine.memory.size();++pos)
            rows[idx].machine.memory[pos]=static_cast<uint8_t>(pos*71);
        for(unsigned offset: {0,4096}) {
            x86emu_set_page(cpu[idx],offset,rows[idx].machine.memory.data()+offset);
            x86emu_set_perm(cpu[idx],offset,offset+4095,X86EMU_PERM_RWX|X86EMU_PERM_VALID);
        }
    }
    cpu[1]->memio=road_ram_io;
    unsigned tests=0;
    for(unsigned perm: {0,1,2,4,7,9,10,12,15}) {
        for(auto* e: cpu) x86emu_set_perm(e,503,507,perm);
        for(unsigned addr: {10u,499u,502u,503u,507u,4092u,4093u,4095u,4097u,8189u,8191u,8192u,8194u,0xffff'fffeu}) {
            for(unsigned high=0;high<3;++high) for(unsigned width=0;width<6;++width){
                unsigned val[2]={0x12a7fe30,0x12a7fe30};
                unsigned rc[2];
                for(int k=0;k<2;++k) rc[k]=cpu[k]->memio(cpu[k],addr,val+k,(high<<8)|width);
                if(rc[0]!=rc[1]||val[0]!=val[1]||cpu[0]->mem->invalid!=cpu[1]->mem->invalid)
                    throw std::runtime_error("return, value or invalid status mismatch");
                ++tests;
            }
        }
    }
    if(rows[0].machine.memory!=rows[1].machine.memory) throw std::runtime_error("data mismatch");
    for(unsigned page=0;page<2;++page) {
        auto page_attr=[&](int idx){return (*(*cpu[idx]->mem->pdir)[0])[page].attr;};
        if(std::memcmp(page_attr(0),page_attr(1),4096)) throw std::runtime_error("byte access status mismatch");
    }
    for(auto* e:cpu) x86emu_done(e);
    std::printf("%u memory operations matched status, value and invalid flag; 8192 RAM and 8192 access-attribute bytes match\n",tests);
}
