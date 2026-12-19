#include "module_services.h"
#include "setup_config.h"

#include <array>
#include <filesystem>
#include <fstream>
#include <stdexcept>

namespace {
void require(bool ok, const char* message)
{
    if (!ok) throw std::runtime_error(message);
}

void check_host(const std::filesystem::path& root)
{
    std::filesystem::create_directories(root);
    NativeServices services(root);
    const auto& host = services.host();
    std::array<uint8_t, SETUP_SIZE> cfg{}, out{};
    uint32_t got = 0;
    for (uint8_t volume : {30, 60}) {
        cfg[0] = SETUP_VERSION;
        cfg[SETUP_MUSIC_VOLUME] = volume;
        require(host.write_resource(host.context, WRF_SETUP_PATH, cfg.data(), cfg.size()) == 0, "save setup");
        require(host.read_resource(host.context, "data/./SETUP/SETUP.CFG", 0, out.data(), out.size(), &got) == 0 &&
                got == cfg.size() && out == cfg, "read updated setup through normalized path");
    }

    constexpr auto offset = ResourceCache::byte_limit;
    {
        std::ofstream large(root / "large", std::ios::binary);
        large.seekp(offset);
        large.write("abc", 3);
    }
    require(host.read_resource(host.context, "large", offset + 1, out.data(), out.size(), &got) == 0 &&
            got == 2 && out[0] == 'b' && out[1] == 'c', "oversized file short read");
    require(host.read_resource(host.context, "large", offset + 3, out.data(), out.size(), &got) == 0 &&
            got == 0, "oversized file EOF");
    std::filesystem::remove(root / "large");
    require(host.read_resource(host.context, "large", 0, out.data(), out.size(), &got) == -2 && !got,
            "oversized file bypasses cache");
}
}  // namespace

int main(int argc, char** argv)
{
    require(argc == 2, "expected temporary test directory");
    check_host(argv[1]);
}
