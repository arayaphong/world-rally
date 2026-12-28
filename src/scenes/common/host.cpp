#include "host.h"
#include <algorithm>
#include <format>
#include <utility>

namespace wrf {
namespace {
constexpr std::int32_t missing_status = -2, failed_status = -1;

void check(std::int32_t status, const char* what)
{
    if (status) throw HostError(status, what);
}

[[noreturn]] void fail(const std::string& path, ReadError error)
{
    if (error.reason == ReadError::Reason::too_large) throw std::runtime_error("oversized file " + path);
    throw HostError(error.status, (error.missing() ? "missing file " : "cannot read ") + path);
}
}  // namespace

Host::Host(const wrf_host_v2& host) : host_(&host)
{
    if (host.abi_version != WRF_SCENE_ABI_V3 || host.struct_size < sizeof(host) || !host.read_resource ||
        !host.present_frame || !host.poll_key || !host.write_resource || !host.set_track || !host.set_engine ||
        !host.play_effect)
        throw std::runtime_error("the host lacks services that the scene needs");
}

template <class Extension>
const Extension* Host::extension() const
{
    return host_->struct_size >= sizeof(Extension) ? reinterpret_cast<const Extension*>(host_) : nullptr;
}

std::expected<Bytes, ReadError> Host::try_read(const std::string& path, std::size_t max_size) const
{
    constexpr std::size_t chunk = 64 * 1024;
    Bytes bytes;
    for (;;) {
        const std::size_t used = bytes.size();
        // One byte more than allowed tells a file that is too large from one that just fits.
        const std::size_t space = std::min(chunk, max_size + 1 - used);
        bytes.resize(used + space);
        std::uint32_t count = 0;
        const std::int32_t status = host_->read_resource(host_->context, path.c_str(), used, bytes.data() + used,
                                                         static_cast<std::uint32_t>(space), &count);
        if (status == missing_status && used == 0) return std::unexpected(ReadError{ReadError::Reason::missing, status});
        if (status) return std::unexpected(ReadError{ReadError::Reason::failed, status});
        if (count > space) return std::unexpected(ReadError{ReadError::Reason::failed, failed_status});
        bytes.resize(used + count);
        if (count == 0) return bytes;
        if (bytes.size() > max_size) return std::unexpected(ReadError{ReadError::Reason::too_large, failed_status});
    }
}

Bytes Host::read(const std::string& path, std::size_t max_size) const
{
    auto bytes = try_read(path, max_size);
    if (!bytes) fail(path, bytes.error());
    return *std::move(bytes);
}

std::optional<Bytes> Host::read_save(const std::string& path) const
{
    auto bytes = try_read(path);
    if (bytes) return *std::move(bytes);
    if (bytes.error().missing()) return std::nullopt;
    fail(path, bytes.error());
}

void Host::write(const std::string& path, std::span<const std::uint8_t> data) const
{
    const auto size = static_cast<std::uint32_t>(data.size());
    if (const auto status = host_->write_resource(host_->context, path.c_str(), data.data(), size))
        throw HostError(status, "cannot write " + path);
}

void Host::present(const Frame& frame, const Palette& palette) const
{
    check(host_->present_frame(host_->context, frame.pixels().data(), &palette[0].r), "cannot show the picture");
}

std::optional<wrf_key_event> Host::poll_key() const
{
    wrf_key_event event{};
    check(host_->poll_key(host_->context, &event), "cannot read the keys");
    if (event.key == WRF_KEY_NONE) return std::nullopt;
    return event;
}

std::span<const std::uint8_t> Host::held_keys() const
{
    const auto* keys = extension<wrf_host_with_keys>();
    return keys ? std::span<const std::uint8_t>(keys->held) : std::span<const std::uint8_t>{};
}

std::int32_t Host::steering() const
{
    std::int32_t position = 0;
    if (const auto* host = extension<wrf_host_with_steering>())
        check(host->read_steering(host_->context, &position), "cannot read the wheel");
    return position;
}

void Host::play_track(unsigned track, unsigned volume) const
{
    check(host_->set_track(host_->context, track, volume), "cannot play music");
}

void Host::stop_track() const noexcept { host_->set_track(host_->context, 0, 0); }

void Host::play_effect(unsigned instrument) const
{
    check(host_->play_effect(host_->context, instrument), "cannot play a sound");
}

void Host::set_engine(unsigned speed_kmh, bool throttle) const
{
    check(host_->set_engine(host_->context, speed_kmh, throttle), "cannot play the engine");
}

void Host::set_effect_volume(unsigned percent) const
{
    if (const auto* host = extension<wrf_host_with_effect_volume>())
        check(host->set_effect_volume(host_->context, percent), "cannot set the volume");
}

void Host::rumble(unsigned percent) const
{
    if (const auto* host = extension<wrf_host_with_rumble>())
        check(host->rumble(host_->context, percent), "cannot rumble");
}

void Host::set_menu_open(bool open) const
{
    if (const auto* host = extension<wrf_host_with_menu>())
        check(host->set_menu_open(host_->context, open), "cannot switch the controls");
}

std::string_view Host::world_renderer() const
{
    const auto* host = extension<wrf_host_with_world>();
    return host && host->world_renderer ? host->world_renderer : "";
}

void Host::load_world(const wrf_world_model& model, const wrf_world_textures& textures) const
{
    const auto* host = extension<wrf_host_with_world>();
    if (!host || !host->load_world) throw std::runtime_error("the host has no graphics card");
    check(host->load_world(host_->context, &model, &textures), "cannot load the world");
}

void Host::draw_world(const wrf_world_picture& picture) const
{
    const auto* host = extension<wrf_host_with_world>();
    if (!host || !host->draw_world) throw std::runtime_error("the host has no graphics card");
    check(host->draw_world(host_->context, &picture), "cannot draw the world");
}

Image load_image(const Host& host, const std::string& path)
{
    constexpr std::size_t max_size = 1024 * 1024;
    auto image = decode_png(host.read(path, max_size));
    if (!image) throw std::runtime_error("invalid indexed PNG " + path);
    return *std::move(image);
}

Image load_image(const Host& host, const std::string& path, int width, int height)
{
    Image image = load_image(host, path);
    if (image.width != width || image.height != height)
        throw std::runtime_error(std::format("{}: expected {} by {} pixels, got {} by {}", path, width, height,
                                             image.width, image.height));
    return image;
}

Strip load_strip(const Host& host, const std::string& path, int width, int height, int count)
{
    return {width, height, count, load_image(host, path, width, height * count).pixels};
}

Strip load_small_font(const Host& host) { return load_strip(host, "assets/DATA/FONT8X82.png", 8, 8, 99); }
Strip load_large_font(const Host& host) { return load_strip(host, "assets/DATA/FON16X16.png", 16, 16, 43); }

}  // namespace wrf
