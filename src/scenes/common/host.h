#pragma once
#include "image.h"
#include "module_abi.h"
#include <cstddef>
#include <cstdint>
#include <expected>
#include <optional>
#include <span>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

namespace wrf {

using Bytes = std::vector<std::uint8_t>;

// A call to the host failed, or the player closed the window. The scene stops and returns this status.
class HostError : public std::runtime_error {
public:
    HostError(std::int32_t status, const std::string& what) : std::runtime_error(what), status_(status) {}
    std::int32_t status() const noexcept { return status_; }

private:
    std::int32_t status_;
};

struct ReadError {
    enum class Reason { missing, failed, too_large };
    Reason reason;
    std::int32_t status; // from the host; not 0

    // Only this case means that a save does not exist yet. After any other the old save must survive.
    bool missing() const { return reason == Reason::missing; }
};

// The services of the program that runs the scene. Older hosts lack the newest ones: they do nothing then.
class Host {
public:
    // Throws if the host is too old or incomplete. The host must outlive this object.
    explicit Host(const wrf_host_v2& host);

    std::expected<Bytes, ReadError> try_read(const std::string& path, std::size_t max_size = 2 * 1024 * 1024) const;
    // For files that the game cannot do without. Throws if it cannot read one.
    Bytes read(const std::string& path, std::size_t max_size = 2 * 1024 * 1024) const;
    // Nothing means that there is no save yet. Throws if it exists but cannot be read, so that it survives.
    std::optional<Bytes> read_save(const std::string& path) const;
    void write(const std::string& path, std::span<const std::uint8_t> data) const;

    void present(const Frame& frame, const Palette& palette) const;
    // The next key or button that went down or up, or nothing.
    std::optional<wrf_key_event> poll_key() const;
    // Whether each key was down when the scene started. Empty on an older host.
    std::span<const std::uint8_t> held_keys() const;
    // The position of a stick or slider, from -WRF_STEERING_FULL to WRF_STEERING_FULL.
    std::int32_t steering() const;

    void play_track(unsigned track, unsigned volume) const;
    // For destructors, which cannot report an error.
    void stop_track() const noexcept;
    void play_effect(unsigned instrument) const;
    void set_engine(unsigned speed_kmh, bool throttle) const;
    void set_effect_volume(unsigned percent) const;
    void rumble(unsigned percent) const;
    void set_menu_open(bool open) const;

    // The renderer that the player chose for the world of a race. Empty for the usual one.
    std::string_view world_renderer() const;
    // For a graphics card, see wrf_host_with_world. These throw if the host has none.
    void load_world(const wrf_world_model& model, const wrf_world_textures& textures = {}) const;
    void draw_world(const wrf_world_picture& picture) const;

private:
    template <class Extension> const Extension* extension() const;

    const wrf_host_v2* host_;
};

// Images from files that the game cannot do without. These throw an exception that names the file.
Image load_image(const Host& host, const std::string& path);
// Also checks the size.
Image load_image(const Host& host, const std::string& path, int width, int height);
Strip load_strip(const Host& host, const std::string& path, int width, int height, int count);
Strip load_small_font(const Host& host); // 8 by 8
Strip load_large_font(const Host& host); // 16 by 16

}  // namespace wrf
