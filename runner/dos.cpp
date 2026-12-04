#include "dos.h"
#include "mz.h"

#include <algorithm>
#include <iostream>
#include <stdexcept>
#include <utility>

namespace {

constexpr unsigned file_handle = 5;

std::string uppercase(std::string name)
{
    for (auto& ch : name) {
        if (ch >= 'a' && ch <= 'z') {
            ch = static_cast<char>(ch - 'a' + 'A');
        }
    }
    return name;
}

void reply(RealMode& machine, unsigned ax, bool carry = false)
{
    machine.set_reg(RealMode::ax, ax);
    machine.cpu.carry = carry;
}

} // namespace

std::string guest_string(const RealMode& machine, std::uint16_t offset, char terminator)
{
    std::string result;
    for (unsigned i = 0; i < 0x10000; ++i) {
        const auto ch = static_cast<char>(machine.read(RealMode::ds, offset++));
        if (ch == terminator) {
            return result;
        }
        result.push_back(ch);
    }
    throw std::runtime_error("unterminated DOS string");
}

Dos::Dos(std::filesystem::path directory, std::uint16_t program_segment,
         std::uint16_t program_paragraphs)
    : drive_root(directory.parent_path()),
      directory(std::move(directory)),
      program_segment(program_segment),
      program_paragraphs(program_paragraphs),
      dta_segment(program_segment)
{}

std::optional<std::filesystem::path> Dos::relative_path(std::string name) const
{
    if (name.size() >= 2 && name[1] == ':') {
        if (name[0] != 'C' && name[0] != 'c') {
            return {};
        }
        name.erase(0, 2);
    }
    if (name.empty() || name.find(':') != std::string::npos) {
        return {};
    }
    std::replace(name.begin(), name.end(), '\\', '/');
    const std::filesystem::path parsed(name);
    auto relative = parsed.is_absolute() ? std::filesystem::path{} : directory.lexically_relative(drive_root);
    for (const auto& component : parsed.relative_path()) {
        auto part = component.string();
        // Some of ROAD's DOS filenames come from space-padded table entries.
        const auto last = part.find_last_not_of(' ');
        part.resize(last == std::string::npos ? 0 : last + 1);
        relative /= part;
    }
    relative = relative.lexically_normal();
    if (!relative.empty() && *relative.begin() == "..") {
        return {};
    }
    return relative == "." ? std::filesystem::path{} : relative;
}

std::optional<std::filesystem::path> Dos::host_path(const std::filesystem::path& relative) const
{
    auto path = drive_root;
    for (const auto& component : relative) {
        if (component.empty()) {
            continue;
        }
        if (!std::filesystem::is_directory(path)) {
            return {};
        }
        auto match = path / component;
        if (!std::filesystem::exists(match)) {
            const auto wanted = uppercase(component.string());
            const std::filesystem::directory_iterator end;
            auto entry = std::filesystem::directory_iterator(path);
            for (; entry != end; ++entry) {
                if (uppercase(entry->path().filename().string()) == wanted) {
                    match = entry->path();
                    break;
                }
            }
            if (entry == end || !std::filesystem::exists(match)) {
                return {};
            }
        }
        path = std::move(match);
    }
    return path;
}

std::string Dos::absolute_guest_path(std::string name) const
{
    const auto path = relative_path(std::move(name));
    if (!path) {
        throw std::runtime_error("EXEC request has an invalid DOS path");
    }
    auto relative = path->generic_string();
    std::replace(relative.begin(), relative.end(), '/', '\\');
    return "C:\\" + relative;
}

void Dos::change_directory(RealMode& machine)
{
    const auto relative = relative_path(guest_string(machine, machine.reg(RealMode::dx), '\0'));
    const auto path = relative ? host_path(*relative) : std::nullopt;
    if (!path || !std::filesystem::is_directory(*path)) {
        reply(machine, 3, true);
        return;
    }
    directory = *path;
    machine.cpu.carry = false;
}

void Dos::record(FileOperation operation, unsigned bytes)
{
    last_file_event = FileEvent{operation, open_path.lexically_relative(drive_root), file_handle, bytes};
}

void Dos::open(RealMode& machine, bool create)
{
    const auto relative = relative_path(guest_string(machine, machine.reg(RealMode::dx), '\0'));
    if (!relative) {
        reply(machine, 3, true);
        return;
    }
    if (file.is_open()) {
        reply(machine, 4, true);
        return;
    }
    auto path = host_path(*relative);
    if (!path && create) {
        const auto directory_path = host_path(relative->parent_path());
        if (directory_path && std::filesystem::is_directory(*directory_path) &&
            !relative->filename().empty()) {
            path = *directory_path / relative->filename();
        }
    }
    if (!path) {
        reply(machine, 2, true);
        return;
    }

    const auto mode = machine.reg(RealMode::ax, 1) & 7;
    if (!create && mode != 0 && mode != 1 && mode != 2) {
        reply(machine, 12, true);
        return;
    }
    if (create && (!std::filesystem::exists(*path) || std::filesystem::is_regular_file(*path))) {
        file.open(*path, std::ios::binary | std::ios::in | std::ios::out | std::ios::trunc);
    } else if (!create && std::filesystem::is_regular_file(*path)) {
        // Opening write-only must preserve the original contents.
        const auto access = mode == 0 ? std::ios::in : std::ios::in | std::ios::out;
        file.open(*path, access | std::ios::binary);
    }
    if (file.is_open()) {
        open_path = *path;
        file_access = create ? 2 : mode;
        record(create ? FileOperation::truncate : FileOperation::open);
        reply(machine, file_handle);
    } else {
        reply(machine, 5, true);
    }
}

void Dos::read(RealMode& machine)
{
    if (!file.is_open() || machine.reg(RealMode::bx) != file_handle) {
        reply(machine, 6, true);
        return;
    }
    if (file_access == 1) {
        reply(machine, 5, true);
        return;
    }
    const auto count = machine.reg(RealMode::cx);
    const auto destination = address(machine.cpu.segments[RealMode::ds], machine.reg(RealMode::dx));
    if (destination > machine.memory.size() || count > machine.memory.size() - destination) {
        throw std::runtime_error("DOS read buffer is outside guest memory");
    }
    const auto position = static_cast<std::streamoff>(file.tellg());
    file.read(reinterpret_cast<char*>(machine.memory.data() + destination), count);
    if (file.bad()) {
        reply(machine, 5, true);
        return;
    }
    last_read = {static_cast<std::uint32_t>(position), destination, static_cast<unsigned>(file.gcount())};
    record(FileOperation::read, last_read.bytes);
    reply(machine, last_read.bytes);
}

void Dos::write(RealMode& machine)
{
    if (!file.is_open() || machine.reg(RealMode::bx) != file_handle) {
        reply(machine, 6, true);
        return;
    }
    if (file_access == 0) {
        reply(machine, 5, true);
        return;
    }
    const auto count = machine.reg(RealMode::cx);
    const auto source = address(machine.cpu.segments[RealMode::ds], machine.reg(RealMode::dx));
    if (source > machine.memory.size() || count > machine.memory.size() - source) {
        throw std::runtime_error("DOS write buffer is outside guest memory");
    }
    if (count == 0) {
        file.flush();
        const auto position = static_cast<std::streamoff>(file.tellp());
        std::error_code error;
        if (position >= 0) {
            std::filesystem::resize_file(open_path, position, error);
        }
        if (position < 0 || error) {
            reply(machine, 5, true);
            return;
        }
    } else {
        file.write(reinterpret_cast<const char*>(machine.memory.data() + source), count);
        file.flush();
        if (!file) {
            reply(machine, 5, true);
            return;
        }
    }
    record(FileOperation::write, count);
    reply(machine, count);
}

void Dos::seek(RealMode& machine)
{
    if (!file.is_open() || machine.reg(RealMode::bx) != file_handle) {
        reply(machine, 6, true);
        return;
    }
    constexpr std::array origins{std::ios::beg, std::ios::cur, std::ios::end};
    const auto origin = machine.reg(RealMode::ax, 1);
    if (origin >= origins.size()) {
        reply(machine, 1, true);
        return;
    }
    const auto raw = (machine.reg(RealMode::cx) << 16) | machine.reg(RealMode::dx);
    const auto offset = static_cast<std::int64_t>(raw) - (raw & 0x80000000u ? 0x100000000ll : 0);
    file.clear();
    file.seekg(offset, origins[origin]);
    const auto position = static_cast<std::streamoff>(file.tellg());
    if (position < 0 || position > 0xffffffffll) {
        reply(machine, 1, true);
        return;
    }
    machine.set_reg(RealMode::dx, position >> 16);
    reply(machine, position & 0xffff);
}

std::optional<unsigned> Dos::interrupt(RealMode& machine, std::uint8_t vector, std::uint64_t ticks)
{
    if (vector != 0x21) {
        throw std::runtime_error("unsupported interrupt " + std::to_string(vector));
    }
    const auto service = machine.reg(RealMode::ax) >> 8;
    last_file_event.reset();
    switch (service) {
    case 0x09:
        std::cout << guest_string(machine, machine.reg(RealMode::dx), '$');
        machine.set_reg(RealMode::ax, '$', 1);
        break;
    case 0x0c:
        if (machine.reg(RealMode::ax, 1) != 0xff) {
            throw std::runtime_error("unsupported DOS console input after flushing");
        }
        machine.set_reg(RealMode::ax, 0, 1); // Flush the empty input buffer and return.
        machine.cpu.carry = false;
        break;
    case 0x0e:
        // The only mounted drive is C:, the default for every call.
        machine.set_reg(RealMode::ax, 3, 1);
        break;
    case 0x1a:
        dta_segment = machine.cpu.segments[RealMode::ds];
        dta_offset = machine.reg(RealMode::dx);
        break;
    case 0x25: {
        const auto entry = machine.reg(RealMode::ax, 1) * 4;
        const auto offset = machine.reg(RealMode::dx);
        const auto segment = machine.cpu.segments[RealMode::ds];
        machine.memory[entry] = offset & 0xff;
        machine.memory[entry + 1] = offset >> 8;
        machine.memory[entry + 2] = segment & 0xff;
        machine.memory[entry + 3] = segment >> 8;
        machine.cpu.carry = false;
        break;
    }
    case 0x2c: {
        constexpr auto ticks_per_second = 1'193'182;
        const auto seconds = ticks / ticks_per_second;
        const auto hundredths = (ticks % ticks_per_second) * 100 / ticks_per_second;
        machine.set_reg(RealMode::cx, ((seconds / 3600 % 24) << 8) | (seconds / 60 % 60));
        machine.set_reg(RealMode::dx, ((seconds % 60) << 8) | hundredths);
        machine.set_reg(RealMode::ax, 0, 1);
        machine.cpu.carry = false;
        break;
    }
    case 0x2f:
        machine.cpu.segments[RealMode::es] = dta_segment;
        machine.set_reg(RealMode::bx, dta_offset);
        break;
    case 0x30:
        // The DOS compatibility version exposed to guest programs is 5.0.
        reply(machine, 0x0005);
        machine.set_reg(RealMode::bx, 0xff00);
        machine.set_reg(RealMode::cx, 0);
        break;
    case 0x35: {
        const auto entry = machine.reg(RealMode::ax, 1) * 4;
        machine.set_reg(RealMode::bx, word(machine.memory[entry], machine.memory[entry + 1]));
        machine.cpu.segments[RealMode::es] = word(machine.memory[entry + 2], machine.memory[entry + 3]);
        machine.cpu.carry = false;
        break;
    }
    case 0x3b: change_directory(machine); break;
    case 0x3c: open(machine, true); break;
    case 0x3d: open(machine, false); break;
    case 0x3e:
        if (!file.is_open() || machine.reg(RealMode::bx) != file_handle) {
            reply(machine, 6, true);
        } else {
            file.clear();
            file.close();
            machine.cpu.carry = file.fail();
            if (machine.cpu.carry) {
                reply(machine, 5, true);
            } else {
                record(FileOperation::close);
            }
            open_path.clear();
        }
        break;
    case 0x3f: read(machine); break;
    case 0x40: write(machine); break;
    case 0x42: seek(machine); break;
    case 0x44:
        if (machine.reg(RealMode::ax, 1) != 0) {
            reply(machine, 1, true);
        } else if (machine.reg(RealMode::bx) == file_handle && file.is_open()) {
            machine.set_reg(RealMode::dx, 2); // Disk file on drive C:.
            machine.cpu.carry = false;
        } else if (machine.reg(RealMode::bx) <= 2) {
            machine.set_reg(RealMode::dx, 0x80d3); // Standard console handles.
            machine.cpu.carry = false;
        } else {
            reply(machine, 6, true);
        }
        break;
    case 0x48: allocate(machine); break;
    case 0x49: free(machine); break;
    case 0x4a: resize(machine); break;
    case 0x4b:
        if (machine.reg(RealMode::ax, 1) != 0) {
            reply(machine, 1, true);
        } else {
            execute(machine);
        }
        break;
    case 0x4c: return machine.reg(RealMode::ax, 1);
    case 0x4d: reply(machine, std::exchange(child_status, 0)); break;
    case 0x51: machine.set_reg(RealMode::bx, program_segment); break;
    default: throw std::runtime_error("unsupported DOS service " + std::to_string(service));
    }
    return {};
}

void Dos::allocate(RealMode& machine)
{
    const auto requested = machine.reg(RealMode::bx);
    unsigned next = program_segment + program_paragraphs + 1;
    unsigned largest = 0;
    for (auto block = allocations.begin(); ; ++block) {
        const auto limit = block == allocations.end() ? memory_end : block->segment - 1;
        const auto capacity = next < limit ? limit - next : 0;
        if (next <= limit && requested <= capacity) {
            allocations.insert(block, {next, requested});
            reply(machine, next);
            return;
        }
        largest = std::max(largest, capacity);
        if (block == allocations.end()) {
            break;
        }
        next = block->segment + block->paragraphs + 1;
    }
    machine.set_reg(RealMode::bx, largest);
    reply(machine, 8, true);
}

void Dos::free(RealMode& machine)
{
    const auto segment = machine.cpu.segments[RealMode::es];
    const auto block = std::find_if(allocations.begin(), allocations.end(), [segment](const Allocation& candidate) {
        return candidate.segment == segment;
    });
    if (block == allocations.end()) {
        reply(machine, 9, true);
        return;
    }
    allocations.erase(block);
    machine.cpu.carry = false;
}

void Dos::resize(RealMode& machine)
{
    if (machine.cpu.segments[RealMode::es] != program_segment) {
        reply(machine, 7, true);
        return;
    }

    // The program can grow up to the next allocated block or the conventional limit.
    const auto end = allocations.empty() ? memory_end : allocations.front().segment - 1;
    const auto capacity = end - program_segment;
    const auto requested = machine.reg(RealMode::bx);
    program_paragraphs = static_cast<std::uint16_t>(std::min(requested, capacity));
    if (requested > program_paragraphs) {
        machine.set_reg(RealMode::bx, program_paragraphs);
        reply(machine, 8, true);
    } else {
        reply(machine, program_segment);
    }
}

void Dos::execute(RealMode& machine)
{
    const auto name = guest_string(machine, machine.reg(RealMode::dx), '\0');
    const auto relative = relative_path(name);
    const auto path = relative ? host_path(*relative) : std::nullopt;
    if (!path || !std::filesystem::is_regular_file(*path)) {
        reply(machine, 2, true);
        return;
    }
    const auto parameters = machine.reg(RealMode::bx);
    if (parent || !allocations.empty() || machine.read(RealMode::es, parameters, 2) ||
        machine.read(RealMode::es, parameters + 2, 4) ||
        machine.read(RealMode::es, parameters + 6, 4) ||
        machine.read(RealMode::es, parameters + 10, 4)) {
        throw std::runtime_error("unsupported DOS EXEC context");
    }

    // Allow one paragraph for the DOS memory block header between parent and child.
    const auto child_psp = program_segment + program_paragraphs + 1;
    const auto executable_name = absolute_guest_path(name);
    // Empty environment, two NULs, a word counting trailing strings, then the EXEC path.
    const auto environment_size = 4 + executable_name.size() + 1;
    const auto environment_paragraphs = (environment_size + paragraph_size - 1) / paragraph_size;
    const auto environment_segment = conventional_end_segment - environment_paragraphs;
    if (static_cast<std::size_t>(child_psp) >= environment_segment) {
        reply(machine, 8, true);
        return;
    }
    const SuspendedProgram saved{machine.cpu, program_segment, program_paragraphs,
                                 memory_end, dta_segment, dta_offset};
    const auto paragraphs = load_mz(machine, *path, child_psp, environment_segment,
                                    program_segment);
    const auto environment = machine.memory.begin() + address(environment_segment, 0);
    std::fill_n(environment, environment_paragraphs * paragraph_size, 0);
    environment[2] = 1;
    std::copy(executable_name.begin(), executable_name.end(), environment + 4);
    machine.write(RealMode::ds, 0x2c, environment_segment, 2);
    parent = saved;
    program_segment = static_cast<std::uint16_t>(child_psp);
    program_paragraphs = paragraphs;
    memory_end = static_cast<std::uint16_t>(environment_segment);
    dta_segment = program_segment;
    dta_offset = 0x80;
}

void Dos::resume_parent(RealMode& machine, unsigned child_exit)
{
    if (!parent) {
        throw std::logic_error("no suspended DOS parent to resume");
    }
    if (file.is_open()) {
        file.close();
    }
    open_path.clear();
    allocations.clear();
    machine.cpu = parent->cpu;
    machine.cpu.carry = false; // The EXEC itself succeeded, regardless of the child's exit code.
    program_segment = parent->psp;
    program_paragraphs = parent->paragraphs;
    memory_end = parent->memory_end;
    dta_segment = parent->dta_segment;
    dta_offset = parent->dta_offset;
    child_status = child_exit; // Normal termination (AH=0), with the child's status in AL.
    parent.reset();
}
