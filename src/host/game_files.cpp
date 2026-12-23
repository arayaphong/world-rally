#include "game_files.h"

#include <fstream>
#include <stdexcept>

namespace {

class DiskFile : public GameFile {
public:
    explicit DiskFile(const std::filesystem::path& path)
        : path(path.string()), input(path, std::ios::binary | std::ios::ate)
    {
        const auto end = input.tellg();
        if (end < 0) throw std::runtime_error("cannot open resource: " + this->path);
        length = static_cast<std::uint64_t>(end);
        position = length;
    }
    std::uint64_t size() const override { return length; }
    void read(std::uint64_t offset, void* out, std::size_t count) override
    {
        // Seeking discards the stream buffer, so streamed music only seeks when it jumps.
        if (offset != position) input.seekg(static_cast<std::streamoff>(offset));
        if (count) input.read(static_cast<char*>(out), static_cast<std::streamsize>(count));
        if (!input) throw std::runtime_error("cannot read resource: " + path);
        position = offset + count;
    }

private:
    std::string path;
    std::ifstream input;
    std::uint64_t length = 0, position = 0;
};

} // namespace

std::unique_ptr<GameFile> FolderFiles::open(const std::string& path) const
{
    const auto file = root / path;
    if (!std::filesystem::exists(file)) return nullptr;
    if (!std::filesystem::is_regular_file(file))
        throw std::runtime_error("resource is not a regular file: " + file.string());
    return std::make_unique<DiskFile>(file);
}
