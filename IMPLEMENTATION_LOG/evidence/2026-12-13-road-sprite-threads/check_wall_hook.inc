// Included only in the headless verifier. Observe the regular guest's writes
// and compare each recognized wall span to an independent private 320x200 copy.
struct WallObserver {
    unsigned pass = 0, leaf = 0, frames = 0, buffer = 0;
    std::map<std::tuple<unsigned,unsigned,unsigned>, std::pair<unsigned,unsigned>> touches;
    std::map<unsigned, std::array<unsigned,3>> cases;
    road_sprite::SpriteBands bands{true};
    std::array<std::uint8_t, 320*200> expected;
    x86emu_regs_t registers{};
    unsigned pending = 0;
};
static WallObserver wall_observer;

static void wall_access(x86emu_t* emu, unsigned address, unsigned type)
{
    auto& obs = wall_observer;
    const auto format = type & 0xff;
    const unsigned bytes = format < 3 ? 1u << format : 1;
    if (obs.pass && address < std::uint64_t{obs.buffer} + obs.expected.size() &&
        std::uint64_t{address} + bytes > obs.buffer) {
        auto& count = obs.touches[{obs.pass, obs.leaf, type >> 8}];
        ++count.first;
        count.second += bytes;
    }
    (void)emu;
}

static bool wall_check(Context& ctx, const x86emu_regs_t& x, unsigned offset)
{
    auto& obs = wall_observer;
    auto& ram = ctx.machine.memory;
    if (offset == 0x64701 || offset == 0x64717) {
        obs.pass = offset == 0x64701 ? 1 : 2;
        obs.leaf = 0;
        obs.buffer = road_render::read_dword(ram.data() + ctx.road->object_base + 0x665);
    } else if (offset == 0x64706 || offset == 0x6471c) {
        obs.pass = 0;
    }
    if (offset == 0x64683 && ++obs.frames == 15) {
        if (obs.pending) throw std::runtime_error("Wall sampler did not return to its expected tail");
        for (auto& item : obs.touches) {
            auto [pass, leaf, type] = item.first;
            std::cerr << std::dec << "access " << pass << " " << std::hex << leaf << " "
                << type << std::dec << " " << item.second.first << " " << item.second.second << "\n";
        }
        for (auto& item : obs.cases) {
            const auto& count = item.second;
            std::cerr << "kernel " << std::hex << item.first << std::dec << " " << count[0]
                << " " << count[1] << " " << count[2] << "\n";
        }
        std::cerr << "address framebuffer=" << std::hex << obs.buffer << " dma="
            << ctx.audio->dma_address() << "\n";
        return true;
    }
    if (!obs.pass) return false;
    if (offset==0x344dc || offset==0x28bf9 || offset==0x435e0 || offset==0x46e20)
        obs.leaf=offset;
    if (obs.pending) {
        if (x.R_EIP != obs.registers.R_EIP) return false;
        if (std::memcmp(&x.gen, &obs.registers.gen, sizeof(x.gen)) ||
            x.R_EFLG != obs.registers.R_EFLG ||
            std::memcmp(ram.data()+obs.buffer, obs.expected.data(), obs.expected.size())) {
            std::cerr << "mismatch entry=" << std::hex << obs.pending << " flagsGuest="
                      << x.R_EFLG << " native=" << obs.registers.R_EFLG << "\n";
            throw std::runtime_error("Wall kernel differed from libx86emu");
        }
        ++obs.cases[obs.pending][2];
        obs.pending = 0;
    }
    if (offset != road_sprite::wall_generated_offset && offset != road_sprite::wall_forward_jump &&
        offset != road_sprite::wall_reverse_jump && offset != road_sprite::wall_column_jump &&
        offset != road_sprite::wall_mirror_column_jump) return false;
    ++obs.cases[offset][0];
    std::copy_n(ram.data()+obs.buffer, obs.expected.size(), obs.expected.begin());
    obs.bands.begin(obs.buffer, obs.expected.data());
    obs.registers = x;
    if (road_sprite::wall_pixels(obs.registers, ram, ctx.road->object_base, obs.bands)) {
        ++obs.cases[offset][1];
        obs.pending = offset;
    }
    obs.bands.end();
    return false;
}
