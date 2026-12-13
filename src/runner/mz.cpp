#include "mz.h"

#include <algorithm>
#include <fstream>
#include <stdexcept>

LoadedMz load_mz(RealMode& machine, const std::filesystem::path& path,
                 std::uint16_t psp_segment, std::uint16_t memory_end,
                 std::uint16_t parent_psp)
{
    std::ifstream file(path, std::ios::binary);
    if (!file) {
        throw std::runtime_error("cannot open executable: " + path.string());
    }

    std::array<std::uint8_t, 0x1c> header{};
    if (!file.read(reinterpret_cast<char*>(header.data()), header.size()) ||
        header[0] != 'M' || header[1] != 'Z') {
        throw std::runtime_error("invalid MZ header");
    }
    const auto field = [&header](std::size_t offset) {
        return word(header[offset], header[offset + 1]);
    };
    constexpr std::size_t page_size = 512;
    const auto last_page_bytes = field(0x02);
    const auto pages = field(0x04);
    if (pages == 0 || last_page_bytes >= page_size) {
        throw std::runtime_error("invalid MZ file size");
    }
    const auto header_size = field(0x08) * paragraph_size;
    const auto file_size = (pages - 1) * page_size +
                           (last_page_bytes == 0 ? page_size : last_page_bytes);
    if (header_size < header.size() || header_size >= file_size) {
        throw std::runtime_error("invalid MZ image offset");
    }
    const auto image_size = file_size - header_size;
    const auto image_paragraphs = (image_size + paragraph_size - 1) / paragraph_size;
    const auto base_paragraphs = psp_paragraphs + image_paragraphs;
    if (psp_segment >= memory_end || address(memory_end, 0) > machine.memory.size()) {
        throw std::runtime_error("invalid conventional memory range for MZ executable");
    }
    const auto capacity = static_cast<std::size_t>(memory_end - psp_segment);
    const auto paragraphs = std::min(capacity, base_paragraphs + field(0x0c));
    if (paragraphs < base_paragraphs + field(0x0a)) {
        throw std::runtime_error("insufficient conventional memory for MZ executable");
    }
    const auto entry = address(field(0x16), field(0x14));
    const auto stack = address(field(0x0e), field(0x10));
    if (entry >= image_size || stack > (paragraphs - psp_paragraphs) * paragraph_size) {
        throw std::runtime_error("MZ entry or stack is outside the allocated memory");
    }

    std::vector<std::uint8_t> image(image_size);
    file.seekg(static_cast<std::streamoff>(header_size));
    if (!file.read(reinterpret_cast<char*>(image.data()), static_cast<std::streamsize>(image_size))) {
        throw std::runtime_error("truncated MZ image");
    }

    const auto load_segment = static_cast<std::uint16_t>(psp_segment + psp_paragraphs);
    const auto relocation_count = field(0x06);
    std::optional<std::size_t> first_relocation;
    if (relocation_count) {
        const std::size_t table_at = field(0x18);
        if (table_at < header.size() || table_at + relocation_count * 4u > header_size) {
            throw std::runtime_error("MZ relocation table is outside the header");
        }
        file.seekg(static_cast<std::streamoff>(table_at));
        for (unsigned index = 0; index < relocation_count; ++index) {
            std::array<std::uint8_t, 4> entry{};
            if (!file.read(reinterpret_cast<char*>(entry.data()), entry.size())) {
                throw std::runtime_error("truncated MZ relocation table");
            }
            const auto offset = address(word(entry[2], entry[3]), word(entry[0], entry[1]));
            if (offset + 2 > image.size()) {
                throw std::runtime_error("MZ relocation target is outside the image");
            }
            if (index == 0) {
                first_relocation = offset;
            }
            const auto segment = static_cast<std::uint16_t>(word(image[offset], image[offset + 1]) + load_segment);
            image[offset] = static_cast<std::uint8_t>(segment);
            image[offset + 1] = static_cast<std::uint8_t>(segment >> 8);
        }
    }
    std::fill_n(machine.memory.begin() + address(psp_segment, 0), psp_paragraphs * paragraph_size, 0);
    std::copy(image.begin(), image.end(), machine.memory.begin() + address(load_segment, 0));
    machine.cpu = {};
    machine.cpu.segments[RealMode::cs] = static_cast<std::uint16_t>(load_segment + field(0x16));
    machine.cpu.ip = field(0x14);
    machine.cpu.segments[RealMode::ss] = static_cast<std::uint16_t>(load_segment + field(0x0e));
    machine.set_reg(RealMode::sp, field(0x10));
    machine.cpu.segments[RealMode::ds] = psp_segment;
    machine.cpu.segments[RealMode::es] = psp_segment;
    machine.write(RealMode::ds, 0x00, 0x20cd, 2);
    machine.write(RealMode::ds, 0x02, psp_segment + paragraphs, 2);
    machine.write(RealMode::ds, 0x16, parent_psp, 2);
    machine.write(RealMode::ds, 0x81, '\r');
    return {static_cast<std::uint16_t>(paragraphs), image_size, first_relocation};
}
