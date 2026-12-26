#include "setup_labels.h"
#include <stdexcept>

namespace wrf::front {
namespace {
// The texts between quotation marks in a file, without the first ones.
std::vector<std::string> load_quoted(const Host& host, const std::string& path, std::size_t skip, std::size_t count)
{
    const Bytes file = host.read(path);
    const std::string text(file.begin(), file.end());
    std::vector<std::string> found;
    for (std::size_t i = 0, at = 0; i < skip + count; ++i) {
        const auto begin = text.find('"', at);
        const auto end = begin == std::string::npos ? begin : text.find('"', begin + 1);
        if (end == std::string::npos) throw std::runtime_error("missing texts in " + path);
        if (i >= skip) found.push_back(text.substr(begin + 1, end - begin - 1));
        at = end + 1;
    }
    return found;
}
}  // namespace

SetupLabels SetupLabels::load(const Host& host, const Setup& setup)
{
    constexpr std::size_t descriptions = 14; // of sound cards, which nothing shows
    return {load_quoted(host, setup.language ? "assets/SETUP/FRENCH.LNG" : "assets/SETUP/ENGLISH.LNG", descriptions, 140),
            load_quoted(host, setup.keyboard ? "assets/SETUP/BE.KB" : "assets/SETUP/UK.KB", 0, 96)};
}

}  // namespace wrf::front
