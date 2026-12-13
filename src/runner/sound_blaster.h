#pragma once

#include "real_mode.h"

#include <algorithm>
#include <array>
#include <limits>
#include <ostream>
#include <stdexcept>
#include <vector>

// The auto-init 8-bit PCM path used by the game's Sound Blaster Pro drivers.
class SoundBlaster {
public:
    void enable_capture() { capture_enabled = true; }
    void enable_irq() { irq_enabled = true; }
    void enable_output() { enable_capture(); enable_irq(); }
    const auto& output() const { return pcm; }
    void clear_output() { pcm.clear(); }
    unsigned sample_rate() const { return rate; }
    unsigned dma_address() const { return started_address; }
    bool irq_requested() const { return irq_latched; }
    unsigned completed_blocks() const { return blocks; }
    std::uint64_t presented_samples() const { return speaker_bytes; }
    std::uint64_t presented_samples_at(std::uint64_t now) const
    {
        if (!active || masked || !speaker) {
            return speaker_bytes;
        }
        const auto pending = ((now - last_tick) * rate + remainder) / pit_clock;
        return speaker_bytes + (bytes_to_stop ? std::min<std::uint64_t>(pending, bytes_to_stop) : pending);
    }
    std::uint64_t next_block_tick() const { return block_tick; }
    void write_dma_prefix(std::ostream& output) const
    {
        output.write(reinterpret_cast<const char*>(sample.data()), sampled);
    }

    bool io(unsigned port, bool writing, std::uint32_t& value, std::uint64_t now, const RealMode& machine)
    {
        bool handled;
        switch (port) {
        case 0x02: case 0x03: case 0x0a: case 0x0b: case 0x0c: case 0x83:
            advance(now, machine);
            handled = dma_io(port, writing, value);
            break;
        case 0x224: case 0x225: case 0x226: case 0x22a: case 0x22c: case 0x22e:
            advance(now, machine);
            handled = dsp_io(port, writing, value, now, machine);
            break;
        default: return false;
        }
        if (writing) {
            update_block_tick(now);
        }
        return handled;
    }

    void finish(std::uint64_t now, const RealMode& machine)
    {
        advance(now, machine);
    }

    bool has_played() const
    {
        return stopped && sampled == sample.size();
    }

    void print_trace(std::ostream& output, const char* scene = "bigi") const
    {
        std::uint32_t hash = 2166136261u;
        for (std::size_t i = 0; i < sampled; ++i) {
            hash = (hash ^ sample[i]) * 16777619u;
        }
        output << std::hex << scene << "_dma=channel=1 address=" << started_address
               << std::dec << " ring=" << started_size << " rate=" << rate
               << " transferred=" << transferred << " speaker_bytes=" << speaker_bytes
               << " count_reads=" << count_reads
               << " sample_bytes=" << sampled << " sample_hash=" << std::hex << hash
               << " stopped=" << stopped << '\n';
    }

    void print_road_trace(std::ostream& output) const
    {
        output << std::hex << "road_dma=channel=1 address=" << started_address
               << std::dec << " ring=" << started_size << " block=" << unsigned(block_count) + 1
               << " rate=" << rate << " blocks=" << blocks << " acks=" << irq_acks
               << " samples=" << speaker_bytes << '\n';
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
    unsigned bytes_to_stop = 0;
    std::uint64_t last_tick = 0;
    std::uint64_t remainder = 0;
    unsigned started_address = 0;
    unsigned started_size = 0;
    std::uint64_t transferred = 0;
    std::uint64_t speaker_bytes = 0;
    unsigned count_reads = 0;
    std::array<std::uint8_t, 1024> sample{};
    std::size_t sampled = 0;
    static constexpr std::uint64_t pit_clock = 1'193'182;
    static constexpr auto no_deadline = std::numeric_limits<std::uint64_t>::max();
    bool irq_enabled = false;
    bool capture_enabled = false;
    bool irq_latched = false;
    unsigned blocks = 0;
    unsigned irq_acks = 0;
    unsigned block_cursor = 0;
    std::uint64_t block_tick = no_deadline;
    std::vector<std::uint8_t> pcm{};

    void update_block_tick(std::uint64_t now)
    {
        block_tick = no_deadline;
        if (irq_enabled && active && !masked) {
            const auto left = unsigned(block_count) + 1 - block_cursor;
            block_tick = now + (left * pit_clock - remainder + rate - 1) / rate;
        }
    }

    void advance(std::uint64_t now, const RealMode& machine)
    {
        const auto elapsed = now - last_tick;
        last_tick = now;
        if (!active || masked) {
            return;
        }
        const auto scaled = elapsed * rate + remainder;
        auto bytes = scaled / pit_clock;
        remainder = scaled % pit_clock;
        if (bytes_to_stop) {
            bytes = std::min<std::uint64_t>(bytes, bytes_to_stop);
            bytes_to_stop -= bytes;
            if (!bytes_to_stop) {
                active = false;
                stopped = true;
            }
        }
        for (std::uint64_t i = 0; i < bytes; ++i) {
            const auto physical = (unsigned(page) << 16) | std::uint16_t(address + cursor);
            const auto value = machine.memory[physical];
            if (sampled < sample.size()) {
                sample[sampled++] = value;
            }
            if (capture_enabled && speaker) {
                pcm.push_back(value);
            }
            cursor = cursor == count ? 0 : cursor + 1;
        }
        if (irq_enabled) {
            const auto size = unsigned(block_count) + 1;
            const auto completed = (block_cursor + bytes) / size;
            block_cursor = (block_cursor + bytes) % size;
            if (completed) {
                blocks += completed;
                irq_latched = true;
            }
            update_block_tick(now);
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
            bytes_to_stop = 0;
            break;
        case 0xda: // Finish the current 8-bit DSP block and leave auto-init mode.
            if (active) {
                const unsigned block_size = unsigned(block_count) + 1;
                bytes_to_stop = block_size - cursor % block_size;
            }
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
            block_cursor = 0;
            irq_latched = false;
            bytes_to_stop = 0;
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
                    bytes_to_stop = 0;
                    speaker = false;
                    parameters = 0;
                    irq_latched = false;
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
            value = reset_reply || irq_latched ? 0x80 : 0;
            if (irq_latched) {
                irq_latched = false;
                ++irq_acks;
            }
            return true;
        default: return false;
        }
    }
};
