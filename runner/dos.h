#pragma once

#include "mz.h"

#include <filesystem>
#include <fstream>

constexpr std::uint16_t conventional_end_segment = 0xa000;

class Dos {
public:
    struct SuspendedProgram {
        RealMode::CpuState cpu;
        std::uint16_t psp;
        std::uint16_t paragraphs;
        std::uint16_t memory_end;
        std::uint16_t dta_segment;
        std::uint16_t dta_offset;
    };

    struct FileRead {
        std::uint32_t file_offset;
        std::size_t destination;
        unsigned bytes;
    };

    enum class FileOperation { open, read, truncate, write, close };
    struct FileEvent {
        FileOperation operation;
        std::filesystem::path path;
        unsigned handle;
        unsigned bytes;
    };

    Dos(std::filesystem::path directory, std::uint16_t program_segment,
        std::uint16_t program_paragraphs);
    std::optional<unsigned> interrupt(RealMode& machine, std::uint8_t vector, std::uint64_t ticks = 0);
    std::string absolute_guest_path(std::string name) const;
    const std::optional<SuspendedProgram>& suspended_parent() const { return parent; }
    void resume_parent(RealMode& machine, unsigned child_exit);
    FileRead last_read{};
    LoadedMz last_exec{};
    std::optional<FileEvent> last_file_event;

private:
    const std::filesystem::path drive_root;
    std::filesystem::path directory;
    std::uint16_t program_segment;
    std::uint16_t program_paragraphs;
    std::uint16_t memory_end = conventional_end_segment;
    std::uint16_t dta_segment;
    std::uint16_t dta_offset = 0x80;
    std::optional<SuspendedProgram> parent;
    unsigned child_status = 0;
    std::fstream file;
    std::filesystem::path open_path;
    unsigned file_access = 0;
    struct Allocation { unsigned segment; unsigned paragraphs; };
    std::vector<Allocation> allocations;
    std::optional<std::filesystem::path> relative_path(std::string name) const;
    std::optional<std::filesystem::path> host_path(const std::filesystem::path& relative) const;
    void change_directory(RealMode& machine);
    void open(RealMode& machine, bool create);
    void read(RealMode& machine);
    void write(RealMode& machine);
    void seek(RealMode& machine);
    void record(FileOperation operation, unsigned bytes = 0);
    void allocate(RealMode& machine);
    void free(RealMode& machine);
    void resize(RealMode& machine);
    void execute(RealMode& machine);
};

std::string guest_string(const RealMode& machine, std::uint16_t offset, char terminator);
