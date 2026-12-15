// Exercise real pass setup, the x86emu memory callback and the two-band join.
#include "protected_mode.cpp"

#include <cassert>

int main()
{
    constexpr unsigned object = 0x100000;
    constexpr unsigned frame = 0x110000;
    constexpr unsigned half = frame + 100 * 320;
    constexpr unsigned end = frame + 320 * 200;
    RealMode machine;
    machine.memory.resize(2 * real_mode_memory_size);
    Dos dos(".", 0xff0, 0x282);
    VideoBios video;
    Context ctx{machine, dos, video, nullptr, {}, {}};
    auto cpu = start_guest_cpu(ctx);
    auto* emu = cpu.get();
    emu->x86.R_CR0 = 1;
    emu->x86.R_DS_BASE = emu->x86.R_CS_BASE = 0;
    ctx.road = RoadScene{RoadCheckpoint::interactive, emu->x86.R_CS, object};
    std::memcpy(machine.memory.data() + object + 0x665, &frame, sizeof(frame));
    x86emu_set_memio_handler(emu, handle_road_memory_io);
    for (unsigned run = 0; run < 128; ++run) {
        // Alternate the serial and dual-thread paint modes; create and join a fresh worker each time.
        bool threaded = (run & 1) != 0;
        ctx.road->sprites = std::make_unique<road_sprite::SpriteBands>(threaded);
        auto& bands = *ctx.road->sprites;
        std::fill(machine.memory.begin() + frame - 1, machine.memory.begin() + end + 1, 0);
        sprite_boundary(emu, ctx, 0x64701);
        assert(emu->memio == sprite_memory_io);

        // Cross the row 99/100 boundary. A later 8-bit overwrite must win on either side.
        x86emu_write_dword(emu, half - 2, 0x44332211);
        x86emu_write_byte(emu, half - 1, 0x5a);
        x86emu_write_byte(emu, half, 0x6b);
        assert(machine.memory[half - 1] == 0 && machine.memory[half] == 0);
        assert(x86emu_read_dword(emu, half - 2) == 0x446b5a11); // READ forces both bands to finish.
        assert(bands.batches == 1 && bands.parallel_batches == (threaded ? 1u : 0u));

        // Single-band batches must complete without waking or waiting on a second painter.
        x86emu_write_byte(emu, frame, 0xab);
        assert(x86emu_read_byte(emu, frame) == 0xab);
        x86emu_write_byte(emu, end - 1, 0xcd);
        assert(x86emu_read_byte(emu, end - 1) == 0xcd);
        assert(bands.batches == 3 && bands.parallel_batches == (threaded ? 1u : 0u));

        // Boundary-crossing stores first drain earlier commands then delegate the whole access.
        x86emu_write_byte(emu, frame + 2, 0x87);
        x86emu_write_dword(emu, frame - 1, 0x12345678);
        assert(x86emu_read_dword(emu, frame - 1) == 0x12345678);
        x86emu_write_byte(emu, end - 3, 0x65);
        x86emu_write_dword(emu, end - 3, 0xfeedface);
        assert(x86emu_read_dword(emu, end - 3) == 0xfeedface);

        x86emu_write_byte(emu, half - 1, 0x79);
        x86emu_write_byte(emu, half, 0x80);
        sprite_boundary(emu, ctx, 0x64706);
        assert(emu->memio == handle_road_memory_io && !bands.base());
        assert(machine.memory[half - 1] == 0x79 && machine.memory[half] == 0x80);
        assert(bands.batches == 6 && bands.parallel_batches == (threaded ? 2u : 0u));
        sprite_boundary(emu, ctx, 0x64717);
        sprite_boundary(emu, ctx, 0x6471c);
        assert(bands.batches == 6); // Empty pass.
        ctx.road->sprites.reset();
    }
    std::cout << "128 alternating serial/threaded lifetimes passed seam writes, overwrite order, "
                 "read barriers, sparse/empty batches and pass hand-back.\n";
}
