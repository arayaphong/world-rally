#include "setup.h"
#include "setup_keys.h"
#include <bit>
#include <format>
#include <stdexcept>

namespace wrf {
namespace {
using SetupBytes = std::array<std::uint8_t, SETUP_SIZE>;

void check_buttons(const Setup::PadButtons& buttons)
{
    for (std::size_t i = 0; i < buttons.size(); ++i) {
        const wrf_key button = buttons[i];
        if (button == SETUP_PAD_UNBOUND) continue;
        const auto earlier = std::span(buttons).first(i);
        if (!setup_pad_label(button) || std::ranges::find(earlier, button) != earlier.end())
            throw std::runtime_error(std::format("{}: invalid or duplicate joystick button {} at row {}",
                                                 WRF_SETUP_PATH, button, i + 1));
    }
}
}  // namespace

Setup::PadButtons Setup::pad_buttons() const
{
    // Bit 7 of the first button marks a map of this port. An empty first button has it too.
    if (stored_pad_buttons[0] & 0x80) return stored_pad_buttons;
    return {WRF_PAD_RT, WRF_PAD_LT, WRF_PAD_A, WRF_PAD_X};
}

Setup Setup::load(const Host& host)
{
    const auto file = host.try_read(WRF_SETUP_PATH);
    if (!file) {
        if (!file.error().missing()) throw HostError(file.error().status, "cannot read " WRF_SETUP_PATH);
        const Setup defaults;
        defaults.save(host);
        return defaults;
    }
    if (file->size() != SETUP_SIZE)
        throw std::runtime_error(std::format("{}: expected {} bytes, got {}", WRF_SETUP_PATH, int{SETUP_SIZE}, file->size()));
    SetupBytes bytes;
    std::ranges::copy(*file, bytes.begin());
    const auto setup = std::bit_cast<Setup>(bytes);
    if (setup.version != SETUP_VERSION)
        throw std::runtime_error(std::format("{}: expected version {}, got {}", WRF_SETUP_PATH, int{SETUP_VERSION}, setup.version));
    check_buttons(setup.pad_buttons());
    return setup;
}

void Setup::save(const Host& host) const { host.write(WRF_SETUP_PATH, std::bit_cast<SetupBytes>(*this)); }

}  // namespace wrf
