#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <memory>
#include <string>

// One open game file. Reading past its end is an error.
class GameFile {
public:
    virtual ~GameFile() = default;
    virtual std::uint64_t size() const = 0;
    virtual void read(std::uint64_t offset, void* out, std::size_t count) = 0;
};

// Where the game reads its files. Paths are relative, such as assets/SFX/engine.wav.
class GameFiles {
public:
    virtual ~GameFiles() = default;
    // Null when the file does not exist.
    virtual std::unique_ptr<GameFile> open(const std::string& path) const = 0;
    // The full name for traces and error messages.
    virtual std::string name(const std::string& path) const = 0;
};

class FolderFiles : public GameFiles {
public:
    explicit FolderFiles(std::filesystem::path root) : root(std::move(root)) {}
    std::unique_ptr<GameFile> open(const std::string& path) const override;
    std::string name(const std::string& path) const override { return (root / path).string(); }

private:
    std::filesystem::path root;
};
