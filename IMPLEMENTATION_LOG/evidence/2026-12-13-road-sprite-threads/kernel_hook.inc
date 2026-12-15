// Capture the first real call in each encountered clip variant for the native kernel tests.
void capture_kernel(const Context& ctx, const x86emu_regs_t& x, unsigned offset)
{
    static const char* directory = std::getenv("WRF_CAPTURE_KERNELS");
    if (!directory) {
        return;
    }
    static unsigned counts[6]{};
    static std::string active;
    static unsigned exit_offset = 0;
    std::string suffix;
    if (active.empty()) {
        unsigned key;
        if (offset == 0x346d8) {
            const auto& ram = ctx.machine.memory;
            const auto global = x.R_DS_BASE + road_render::read_dword(ram.data() + x.R_CS_BASE + x.R_EIP + 1);
            const auto at = [&](unsigned n) { return static_cast<std::int32_t>(road_render::read_dword(ram.data() + global + n)); };
            const auto left = at(0);
            const auto width = at(8);
            key = (left < at(16) ? 1u : 0u) | (left + width >= at(20) ? 2u : 0u);
            exit_offset = 0x348fa;
        } else if (offset == 0x46115) {
            key = 4;
            exit_offset = 0x46145;
        } else if (offset == 0x473b4) {
            key = 5;
            exit_offset = 0x473a0;
        } else {
            return;
        }
        if (counts[key] >= 2) {
            return;
        }
        active = std::string(directory) + "/" + std::to_string(key) + "-" + std::to_string(++counts[key]);
        suffix = ".before";
    } else if (offset == exit_offset) {
        suffix = ".after";
    } else {
        return;
    }
    const auto stem = active + suffix;
    std::ofstream(stem + ".regs", std::ios::binary).write(reinterpret_cast<const char*>(&x), sizeof(x));
    std::ofstream(stem + ".ram", std::ios::binary).write(reinterpret_cast<const char*>(ctx.machine.memory.data()), ctx.machine.memory.size());
    std::ofstream(stem + ".txt") << std::hex << "object_base=" << ctx.road->object_base << "\noffset=" << offset
      << "\neax=" << x.R_EAX << "\nebx=" << x.R_EBX << "\necx=" << x.R_ECX << "\nedx=" << x.R_EDX
      << "\nesi=" << x.R_ESI << "\nedi=" << x.R_EDI << "\nebp=" << x.R_EBP << "\nesp=" << x.R_ESP
      << "\neflags=" << x.R_EFLG << "\ntsc=" << x.R_TSC << '\n';
    if (suffix == ".after") {
        active.clear();
    }
}
