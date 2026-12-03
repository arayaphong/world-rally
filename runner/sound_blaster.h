#pragma once

#include "real_mode.h"

#include <array>
#include <ostream>
#include <stdexcept>

// The auto-init 8-bit PCM path used by the game's Sound Blaster Pro drivers.
class SoundBlaster {
public:
    bool io(unsigned port, bool writing, std::uint32_t& value, std::uint64_t now, const RealMode& machine)
    {
        switch (port) {
        case 0x02: case 0x03: case 0x0a: case 0x0b: case 0x0c: case 0x83:
            advance(now, machine);
            return dma_io(port, writing, value);
        case 0x224: case 0x225: case 0x226: case 0x22a: case 0x22c: case 0x22e:
            advance(now, machine);
            return dsp_io(port, writing, value, now, machine);
        default: return false;
        }
    }

    void finish(std::uint64_t now, const RealMode& machine)
    {
        advance(now, machine);
    }

    bool has_played() const
    {
        return stopped && sampled == sample.size();
    }

    void print_trace(std::ostream& output) const
    {
        std::uint32_t hash = 2166136261u;
        for (std::size_t i = 0; i < sampled; ++i) {
            hash = (hash ^ sample[i]) * 16777619u;
        }
        output << std::hex << "bigi_dma=channel=1 address=" << started_address
               << std::dec << " ring=" << started_size << " rate=" << rate
               << " transferred=" << transferred << " speaker_bytes=" << speaker_bytes
               << " count_reads=" << count_reads
               << " sample_bytes=" << sampled << " sample_hash=" << std::hex << hash
               << " stopped=" << stopped << '\n';
    }

private:
    std::uint16_t address = 0;
    std::uint16_t count = 0xffff;
    std::uint16_t block_count = 0;
    std::uint8_t page = 0;
    std::uint8_t mode = 0;
    bool high_byte = false;
    bool masked = true;
    bool active = false;
    bool stopped = false;
    bool speaker = false;
    bool reset = false;
    bool reset_reply = false;
    std::array<std::uint8_t, 256> mixer{0, 0, 0, 0, 0xff};
    std::uint8_t mixer_index = 0;
    unsigned rate = 0;
    unsigned pending = 0;
    unsigned parameters = 0;
    unsigned cursor = 0;
    std::uint64_t last_tick = 0;
    std::uint64_t remainder = 0;
    unsigned started_address = 0;
    unsigned started_size = 0;
    std::uint64_t transferred = 0;
    std::uint64_t speaker_bytes = 0;
    unsigned count_reads = 0;
    std::array<std::uint8_t, 1024> sample{};
    std::size_t sampled = 0;

    void advance(std::uint64_t now, const RealMode& machine)
    {
        const auto elapsed = now - last_tick;
        last_tick = now;
        if (!active || masked) {
            return;
        }
        constexpr std::uint64_t pit_clock = 1'193'182;
        const auto scaled = elapsed * rate + remainder;
        const auto bytes = scaled / pit_clock;
        remainder = scaled % pit_clock;
        for (std::uint64_t i = 0; i < bytes; ++i) {
            const auto physical = (unsigned(page) << 16) | std::uint16_t(address + cursor);
            const auto pcm = machine.memory[physical];
            if (sampled < sample.size()) {
                sample[sampled++] = pcm;
            }
            cursor = cursor == count ? 0 : cursor + 1;
        }
        transferred += bytes;
        if (speaker) {
            speaker_bytes += bytes;
        }
    }

    bool dma_io(unsigned port, bool writing, std::uint32_t& value)
    {
        if (port == 0x02 || port == 0x03) {
            auto& reg = port == 0x02 ? address : count;
            const auto shift = high_byte ? 8 : 0;
            if (writing) {
                reg = (reg & ~(0xffu << shift)) | ((value & 0xff) << shift);
            } else {
                const auto live = port == 0x02 ? std::uint16_t(address + cursor) : count - cursor;
                value = (live >> shift) & 0xff;
                count_reads += port == 0x03;
            }
            high_byte = !high_byte;
            return true;
        }
        if (!writing) {
            return false;
        }
        switch (port) {
        case 0x0a:
            if ((value & 3) != 1) return false;
            masked = (value & 4) != 0;
            return true;
        case 0x0b:
            if ((value & 3) != 1) return false;
            mode = value;
            return true;
        case 0x0c: high_byte = false; return true;
        case 0x83: page = value; return true;
        default: return false;
        }
    }

    void command(unsigned value, std::uint64_t now, const RealMode& machine)
    {
        if (parameters) {
            if (pending == 0x40) {
                rate = 1'000'000 / (256 - value);
            } else if (parameters == 2) {
                block_count = value;
            } else {
                block_count |= value << 8;
            }
            --parameters;
            return;
        }
        switch (value) {
        case 0x40: pending = value; parameters = 1; break;
        case 0x48: pending = value; parameters = 2; break;
        case 0xd1: speaker = true; break;
        case 0xd3: speaker = false; break;
        case 0xd0:
            stopped |= active;
            active = false;
            break;
        case 0x1c:
            started_address = (unsigned(page) << 16) | address;
            started_size = unsigned(count) + 1;
            // BIGI uses one DSP block per DMA ring. START uses two.
            if (!rate || mode != 0x59 || masked || started_size % (unsigned(block_count) + 1) != 0 ||
                started_address + started_size > machine.memory.size() ||
                unsigned(address) + started_size > 0x10000) {
                throw std::runtime_error("invalid Sound Blaster DMA channel 1 setup");
            }
            cursor = 0;
            remainder = 0;
            last_tick = now;
            active = true;
            break;
        default:
            throw std::runtime_error("unsupported Sound Blaster DSP command " + std::to_string(value));
        }
    }

    bool dsp_io(unsigned port, bool writing, std::uint32_t& value, std::uint64_t now, const RealMode& machine)
    {
        switch (port) {
        case 0x224:
            if (writing) mixer_index = value;
            else value = mixer_index;
            return true;
        case 0x225:
            if (writing) mixer[mixer_index] = value;
            else value = mixer[mixer_index];
            return true;
        case 0x226:
            if (writing) {
                reset_reply = reset && !(value & 1);
                reset = (value & 1) != 0;
                if (reset_reply) {
                    active = false;
                    speaker = false;
                    parameters = 0;
                }
            } else {
                value = 0;
            }
            return true;
        case 0x22a:
            if (writing) return false;
            value = reset_reply ? 0xaa : 0;
            reset_reply = false;
            return true;
        case 0x22c:
            if (writing) command(value & 0xff, now, machine);
            else value = 0;
            return true;
        case 0x22e:
            if (writing) return false;
            value = reset_reply ? 0x80 : 0;
            return true;
        default: return false;
        }
    }
};
