#include "asset_files.h"

#include <cstdio>
#include <stdexcept>

namespace {

class AssetFile : public GameFile {
public:
    AssetFile(AAsset* asset, std::string path) : asset(asset), path(std::move(path)) {}
    ~AssetFile() override { AAsset_close(asset); }
    std::uint64_t size() const override { return static_cast<std::uint64_t>(AAsset_getLength64(asset)); }
    void read(std::uint64_t offset, void* out, std::size_t count) override
    {
        bool ok = offset == position || AAsset_seek64(asset, static_cast<off64_t>(offset), SEEK_SET) >= 0;
        for (std::size_t done = 0; ok && done < count;) {
            const int got = AAsset_read(asset, static_cast<char*>(out) + done, count - done);
            ok = got > 0;
            if (ok) done += static_cast<std::size_t>(got);
        }
        if (!ok) throw std::runtime_error("cannot read resource: " + path);
        position = offset + count;
    }

private:
    AAsset* asset;
    std::string path;
    std::uint64_t position = 0;
};

} // namespace

std::unique_ptr<GameFile> AssetFiles::open(const std::string& path) const
{
    if (path.compare(0, 5, "data/") == 0)
        if (auto save = saves.open(path)) return save;
    auto* asset = AAssetManager_open(manager, path.c_str(), AASSET_MODE_RANDOM);
    if (!asset) return nullptr;
    return std::make_unique<AssetFile>(asset, path);
}
