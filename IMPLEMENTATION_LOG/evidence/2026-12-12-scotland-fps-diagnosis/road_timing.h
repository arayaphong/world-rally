#pragma once

#include <array>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <ctime>
#include <iostream>

namespace road_timing {

using Clock = std::chrono::steady_clock;

enum Section {
    guest_other, race_tick_wait, present_hud, update, prepare, backdrop, sprites,
    ground, effects, irq7, events, rgb, pack, x11, sleep, audio, section_count
};

inline constexpr std::array names{
    "guest_other", "race_tick_wait", "present_hud", "update", "prepare", "backdrop",
    "sprites", "ground", "effects", "irq7", "events", "rgb", "pack", "x11", "sleep", "audio"
};
static_assert(names.size() == section_count);

struct Stamp {
    Clock::time_point wall;
    std::uint64_t cpu_ns;

    static Stamp now()
    {
        timespec cpu{};
        clock_gettime(CLOCK_THREAD_CPUTIME_ID, &cpu);
        return {Clock::now(), cpu.tv_sec * std::uint64_t{1'000'000'000} + cpu.tv_nsec};
    }
};

struct Probe {
    bool active = false;
    bool in_guest = false;
    bool mixer = false;
    bool fixed_rate = false;
    Section phase = guest_other;
    Stamp guest_start{};
    std::array<std::uint64_t, section_count> wall_ns{}, cpu_ns{};
    std::array<unsigned, 3> rates{};
    unsigned late = 0, puts = 0, retrace_reads = 0;

    void add(Section key, Stamp start, Stamp end)
    {
        wall_ns[key] +=
            std::chrono::duration_cast<std::chrono::nanoseconds>(end.wall - start.wall).count();
        cpu_ns[key] += end.cpu_ns - start.cpu_ns;
    }

    void start(bool mixing)
    {
        active = true;
        mixer = mixing;
        fixed_rate = std::getenv("WRF_DIAG_FIXED_8") != nullptr;
        guest_start = Stamp::now();
    }

    void split_guest()
    {
        if (active && in_guest) {
            const auto end = Stamp::now();
            add(mixer ? irq7 : phase, guest_start, end);
            guest_start = end;
        }
    }

    void guest(bool running)
    {
        if (running && active) {
            guest_start = Stamp::now();
        } else if (!running) {
            split_guest();
        }
        in_guest = running;
    }

    void change_phase(Section next)
    {
        if (next != phase) {
            split_guest();
            phase = next;
        }
    }

    void mixing(bool next)
    {
        if (active) {
            split_guest();
            mixer = next;
        }
    }

    void mark(std::uint32_t offset)
    {
        // Caller addresses in the LE object, so retargeted calls still delimit the same work.
        if (offset != 0x22afa && offset != 0x22aff && (offset < 0x64683 || offset > 0x6473b)) {
            return;
        }
        switch (offset) {
        case 0x22afa: change_phase(race_tick_wait); break;
        case 0x22aff: change_phase(guest_other); break;
        case 0x64683: change_phase(present_hud); break;
        case 0x64688: change_phase(update); break;
        case 0x646c8: change_phase(prepare); break;
        case 0x646f5: change_phase(backdrop); break;
        case 0x646fa: change_phase(prepare); break;
        case 0x64701: case 0x64717: change_phase(sprites); break;
        case 0x64706: change_phase(ground); break;
        case 0x6470b: case 0x6471c: change_phase(effects); break;
        case 0x6473b: change_phase(guest_other); break;
        }
    }

    void refresh(unsigned rate, bool missed)
    {
        ++rates[rate == 8 ? 2 : rate == 4 ? 1 : 0];
        late += missed;
    }

    void report(std::int64_t wall_ms)
    {
        split_guest();
        std::cerr << std::dec << "road_timing wall_ms=" << wall_ms;
        for (unsigned i = 0; i < section_count; ++i) {
            std::cerr << ' ' << names[i] << "_wall_us=" << wall_ns[i] / 1000
                      << ' ' << names[i] << "_cpu_us=" << cpu_ns[i] / 1000;
        }
        std::cerr << " rate2=" << rates[0] << " rate4=" << rates[1] << " rate8=" << rates[2]
                  << " late=" << late << " xputs=" << puts << " retrace_reads=" << retrace_reads << '\n';
    }
};

inline Probe probe;

struct HostScope {
    Section section;
    bool active = probe.active;
    Stamp start = active ? Stamp::now() : Stamp{};

    ~HostScope()
    {
        if (active) {
            probe.add(section, start, Stamp::now());
        }
    }
};

} // namespace road_timing
