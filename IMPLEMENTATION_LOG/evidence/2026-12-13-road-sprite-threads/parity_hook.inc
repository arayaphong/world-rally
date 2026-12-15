// Headless test instrumentation. All three renderers receive the same PIT
// deadlines even when native rendering executes fewer guest instructions.
std::optional<std::uint64_t> capture_pass_start;
std::uint64_t capture_pass_ticks = 0;

bool capture_sprite_stage(Context& ctx, const x86emu_regs_t& x)
{
    if (!ctx.road || !ctx.road->ready || x.R_CS != ctx.road->code_segment) {
        return false;
    }
    const auto offset = x.R_CS_BASE + x.R_EIP - ctx.road->object_base;
    capture_kernel(ctx, x, offset);
    static unsigned last_completed = 0;
    static bool presented = false;
    if (offset == 0x64683) {
        presented = true;
    }
    const char* stage = nullptr;
    switch (offset) {
    case 0x64688:
        if (presented) {
            presented = false;
            stage = "vga";
        }
        break;
    case 0x64701: stage = "far-before"; break;
    case 0x64706: stage = "far-after"; break;
    case 0x64717: stage = "near-before"; break;
    case 0x6471c: stage = "near-after"; break;
    default: return false;
    }
    if (!stage) {
        return false;
    }
    const bool begin = offset == 0x64701 || offset == 0x64717;
    const bool end = offset == 0x64706 || offset == 0x6471c;
    if (begin) {
        if (capture_pass_start) {
            throw std::runtime_error("nested test sprite pass");
        }
        capture_pass_start = x.R_TSC;
    }
    if (end) {
        if (!capture_pass_start) {
            throw std::runtime_error("missing test sprite pass start");
        }
        capture_pass_ticks += x.R_TSC - *capture_pass_start;
        capture_pass_start.reset();
    }
    static std::ofstream pixels("frames.bin", std::ios::binary);
    static std::ofstream index("frames.tsv");
    const auto* base = ctx.machine.memory.data() + ctx.road->object_base;
    const auto target = offset == 0x64688 ? 0xa0000u : road_render::read_dword(base + 0x665);
    constexpr unsigned screen_bytes = 320 * 200;
    if (std::uint64_t{target} + screen_bytes > ctx.machine.memory.size()) {
        throw std::runtime_error("test capture outside RAM");
    }
    pixels.write(reinterpret_cast<const char*>(ctx.machine.memory.data() + target), screen_bytes);
    pixels.write(reinterpret_cast<const char*>(ctx.video.palette.data()), ctx.video.palette.size());
    pixels.put(static_cast<char>(ctx.video.pixel_mask));
    index << last_completed << '\t' << stage << '\t' << unsigned(base[0x481ce]) << '\t'
          << x.R_TSC - capture_pass_ticks << '\n';
    if (!pixels || !index) {
        throw std::runtime_error("could not write test capture");
    }
    return offset == 0x6471c && ++last_completed == 8;
}
