#include "runner/protected_mode.cpp"

#include <cassert>

int main()
{
    RealMode machine;
    Dos dos(".", 0x1000, 16);
    VideoBios video;
    Context ctx{machine, dos, video, nullptr, {}, {}};
    std::uint64_t cpu = 940;
    assert(device_tick(ctx, cpu) == cpu);
    auto& clock = ctx.sound_clock.emplace(SoundClock{0, 0});
    clock.work_ticks = 137;
    assert(device_tick(ctx, cpu) == 803);
    auto& drive = clock.road_drive.emplace(803);
    assert(drive.rate() == 8);

    // A tick has eight units in this independent reference, preserving fractional
    // time exactly at every rate including when a switch occurs within a tick.
    std::uint64_t eighths = 803 * 8;
    const auto check = [&] {
        const auto tick = eighths / 8;
        assert(device_tick(ctx, cpu) == tick);
        const auto raw = clock.instructions_without_mixer(cpu);
        assert(drive.instructions_until(raw, tick) == 0);
        assert(drive.instructions_until(raw, tick - 1) == 0);
        for (const unsigned interval : {1u, 17u, vga_frame_ticks}) {
            const auto deadline = tick + interval;
            const auto per_instruction = 8 / drive.rate();
            const auto remaining = (deadline * 8 - eighths + per_instruction - 1) / per_instruction;
            assert(drive.instructions_until(raw, deadline) == remaining);
        }
    };
    const auto advance = [&](unsigned count) {
        eighths += std::uint64_t(count) * (8 / drive.rate());
        cpu += count;
        check();
    };
    const auto refresh = [&](bool late) {
        drive.observe_refresh(clock.instructions_without_mixer(cpu), late);
        check();
    };
    const auto retraces = [&](unsigned count, bool late) {
        for (unsigned i = 0; i < count; ++i) {
            advance(vga_frame_ticks * drive.rate());
            refresh(late);
        }
    };
    const auto mix_irq = [&](unsigned instructions) {
        clock.enter_tick = cpu;
        cpu += instructions;
        check();
        clock.work_ticks += instructions;
        clock.enter_tick.reset();
        check();
    };

    check();
    for (unsigned i = 0; i < 67; ++i) advance(1);
    assert(eighths % 8 == 3);
    mix_irq(96);
    retraces(1, true);
    retraces(1, false);
    retraces(1, true);
    assert(drive.rate() == 8);
    retraces(1, true);
    assert(drive.rate() == 4);
    advance(1);
    assert(eighths % 8 == 5);
    retraces(1, true);
    assert(drive.rate() == 4);
    retraces(1, true);
    assert(drive.rate() == 2);
    mix_irq(4096);
    retraces(4, true);
    assert(drive.rate() == 2);

    retraces(34, false);
    assert(drive.rate() == 2);
    retraces(1, true);
    retraces(34, false);
    assert(drive.rate() == 2);
    retraces(1, false);
    assert(drive.rate() == 4);
    for (unsigned i = 0; i < 11; ++i) advance(1);
    retraces(34, false);
    assert(drive.rate() == 4);
    retraces(1, false);
    assert(drive.rate() == 8);
    retraces(35, false);
    assert(drive.rate() == 8);
    for (unsigned i = 0; i < 20; ++i) advance(1);

    std::cout << "PASS pre-race identity and mixer exclusion, continuous 8/4/2 instruction rates, "
                 "late and healthy retrace thresholds, fractional deadline conversion and IRQ7 freeze/resume\n";
}
