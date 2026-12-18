#pragma once

#include <cstdint>
#include <list>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

// Raw file bytes only. Keep a working set roughly the size of one course.
// A second limit bounds metadata even for tiny or empty files.
class ResourceCache {
public:
    using Bytes = std::vector<std::uint8_t>;
    static constexpr std::size_t byte_limit = 256 * 1024;
    static constexpr std::size_t entry_limit = 256;

    ResourceCache() = default;
    ResourceCache(const ResourceCache&) = delete;
    ResourceCache& operator=(const ResourceCache&) = delete;

    const Bytes* find(const std::string& key)
    {
        const auto it = index.find(key);
        if (it == index.end()) return nullptr;
        recent.splice(recent.begin(), recent, it->second);
        return &it->second->data;
    }

    void erase(const std::string& key)
    {
        const auto it = index.find(key);
        if (it == index.end()) return;
        bytes -= it->second->data.size();
        recent.erase(it->second);
        index.erase(it);
    }

    const Bytes& insert(const std::string& key, Bytes data)
    {
        if (data.size() > byte_limit)
            throw std::length_error("resource exceeds cache budget");
        erase(key);
        while (bytes + data.size() > byte_limit || recent.size() >= entry_limit)
            erase(recent.back().key);
        recent.push_front({key, std::move(data)});
        try {
            index.emplace(key, recent.begin());
        } catch (...) {
            recent.pop_front();
            throw;
        }
        bytes += recent.front().data.size();
        return recent.front().data;
    }

    std::size_t size_bytes() const { return bytes; }

private:
    struct File { std::string key; Bytes data; };
    std::list<File> recent;
    std::unordered_map<std::string, std::list<File>::iterator> index;
    std::size_t bytes{};
};
