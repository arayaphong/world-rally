#include "module_services.h"
#include "setup_config.h"

#include <algorithm>
#include <cerrno>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <unistd.h>
#include <iostream>
#include <stdexcept>

namespace fs = std::filesystem;

NativeServices::NativeServices(fs::path installation_root, std::unique_ptr<GameFiles> game_files)
    : root(fs::absolute(installation_root)),
      files(game_files ? std::move(game_files) : std::make_unique<FolderFiles>(root)),
      callbacks{}, mixer(*files)
{
    callbacks.base.base.base = {{{{WRF_SCENE_ABI_V3, sizeof(wrf_host_with_steering), this, read, present, poll,
                              submit, write, track, engine, effect}, {}}, effect_volume}, read_steering};
    callbacks.base.base.base.base.base.base.struct_size = sizeof(callbacks);
    callbacks.base.set_menu_open = menu_open;
    callbacks.base.base.rumble = [](void* ctx, uint32_t percent) noexcept {
        return invoke(ctx, [&](NativeServices& s) {
            if (percent > 100) throw std::invalid_argument("invalid rumble strength");
            if (s.frontend) s.frontend->rumble(percent);
        });
    };
}

template<class Operation>
std::int32_t NativeServices::invoke(void* context, Operation operation) noexcept
{
    if (!context) {
        return -1;
    }
    auto& service = *static_cast<NativeServices*>(context);
    try {
        if (service.window_closed) {
            return 1;
        }
        service.last_error = nullptr;
        operation(service);
        return 0;
    } catch (const NativeFrontend::Closed&) {
        service.window_closed = true;
        return 1;
    } catch (...) {
        // Store the exception without allocating an error string in a C callback.
        service.last_error = std::current_exception();
        return -1;
    }
}

std::int32_t NativeServices::read(void* context, const char* path, std::uint64_t offset, std::uint8_t* out,
                                  std::uint32_t capacity, std::uint32_t* bytes_read) noexcept
{
    if (bytes_read) {
        *bytes_read = 0;
    }
    bool missing = false;
    auto status = invoke(context, [&](NativeServices& service) {
        if (!path || !*path || !bytes_read || (!out && capacity)) {
            throw std::invalid_argument("invalid resource read arguments");
        }
        const auto relative = fs::path(path).lexically_normal();
        if (relative.empty() || relative.is_absolute() || *relative.begin() == "..") {
            throw std::invalid_argument("resource path must be relative to the installation root");
        }
        const auto key = relative.generic_string();
        const auto* data = service.resource_cache.find(key);
        if (!data) {
            const auto file = service.files->open(key);
            if (!file) {
                missing = true;
                throw std::runtime_error("resource does not exist: " + service.files->name(key));
            }
            const auto length = file->size();
            if (length > ResourceCache::byte_limit) {
                // Read only the requested slice, without evicting the working set.
                if (capacity && offset < length) {
                    const auto count = std::min<std::uint64_t>(capacity, length - offset);
                    file->read(offset, out, static_cast<std::size_t>(count));
                    *bytes_read = static_cast<std::uint32_t>(count);
                }
            } else {
                ResourceCache::Bytes loaded(static_cast<std::size_t>(length));
                file->read(0, loaded.data(), loaded.size());
                data = &service.resource_cache.insert(key, std::move(loaded));
            }
        }
        if (data && capacity && offset < data->size()) {
            const auto count = std::min<std::size_t>(capacity, data->size() - static_cast<std::size_t>(offset));
            std::memcpy(out, data->data() + static_cast<std::size_t>(offset), count);
            *bytes_read = static_cast<std::uint32_t>(count);
        }
        if (std::getenv("WRF_TRACE")) {
            std::cout << "native_asset_read=" << service.files->name(key) << " offset=" << std::dec << offset
                      << " bytes=" << *bytes_read << std::endl;
        }
        const auto now = std::chrono::steady_clock::now();
        if (service.last_read_pump == std::chrono::steady_clock::time_point{} ||
            now - service.last_read_pump >= std::chrono::milliseconds(5)) {
            service.last_read_pump = now;
            service.mixer.pump(service.audio);
        }
    });
    return missing ? -2 : status;
}

std::int32_t NativeServices::write(void* context, const char* path, const std::uint8_t* data,
                                   std::uint32_t size) noexcept
{
    return invoke(context, [&](NativeServices& service) {
        const std::string name = path ? path : "";
        if (!data || !((name == WRF_SETUP_PATH && size == SETUP_SIZE) ||
                       (name == "data/HISCORE/HISCORE.DAT" && size == 512) ||
                       (name == WRF_PROFILE_PATH && size <= 128))) {
            throw std::runtime_error("invalid game save " + name);
        }
        const auto target = service.root / name;
        fs::create_directories(target.parent_path());
        std::string temp = target.string() + ".XXXXXX";
        int fd = mkstemp(temp.data());
        if (fd < 0) throw std::runtime_error("cannot create temporary save for " + name);
        std::size_t done = 0;
        while (done < size) {
            auto written = ::write(fd, data + done, size - done);
            if (written < 0 && errno == EINTR) continue;
            if (written <= 0) break;
            done += written;
        }
        // Reach the storage before the name changes, or a dead battery could leave an empty save.
        const bool stored = done == size && !::fsync(fd);
        if (::close(fd) || !stored || std::rename(temp.c_str(), target.c_str())) {
            std::remove(temp.c_str());
            throw std::runtime_error("cannot save " + name);
        }
        service.resource_cache.erase(name);
    });
}

std::int32_t NativeServices::track(void* ctx, std::uint32_t track, std::uint32_t volume) noexcept
{
    return invoke(ctx, [&](NativeServices& s) { s.mixer.track(track, volume); });
}
std::int32_t NativeServices::engine(void* ctx, std::uint32_t speed, std::uint32_t throttle) noexcept
{
    return invoke(ctx, [&](NativeServices& s) { s.mixer.engine(speed, throttle != 0); });
}
std::int32_t NativeServices::effect(void* ctx, std::uint32_t instrument) noexcept
{
    return invoke(ctx, [&](NativeServices& s) { s.mixer.effect(instrument); });
}
std::int32_t NativeServices::effect_volume(void* ctx, std::uint32_t percent) noexcept
{
    return invoke(ctx, [&](NativeServices& s) { s.mixer.set_effect_volume(percent); });
}
std::int32_t NativeServices::read_steering(void* ctx, std::int32_t* position) noexcept
{
    if (!position) return -1;
    return invoke(ctx, [&](NativeServices& s) { *position = s.steering; });
}
std::int32_t NativeServices::menu_open(void* ctx, std::uint32_t open) noexcept
{
    return invoke(ctx, [&](NativeServices& s) { s.race_menu = open != 0; });
}

void NativeServices::use_world_screen(WorldScreen& screen, std::string renderer)
{
    world_screen = &screen;
    world_renderer = std::move(renderer);
    callbacks.world_renderer = world_renderer.c_str();
    callbacks.load_world = load_world;
    callbacks.draw_world = draw_world;
}
std::int32_t NativeServices::load_world(void* ctx, const wrf_world_model* model, const wrf_world_textures* textures) noexcept
{
    return invoke(ctx, [&](NativeServices& s) {
        if (!model || (!model->triangles && model->triangle_vertex_count) || (!model->lines && model->line_count) || !textures)
            throw std::invalid_argument("invalid world");
        s.world_screen->load(*model, *textures);
    });
}
std::int32_t NativeServices::draw_world(void* ctx, const wrf_world_picture* picture) noexcept
{
    return invoke(ctx, [&](NativeServices& s) {
        if (!picture || !picture->bends || !picture->bend_count) throw std::invalid_argument("invalid view of the world");
        s.world_screen->draw(*picture);
    });
}

std::int32_t NativeServices::present(void* context, const std::uint8_t* indices,
                                     const std::uint8_t* palette_rgb) noexcept
{
    return invoke(context, [&](NativeServices& service) {
        if (!indices || !palette_rgb) {
            throw std::invalid_argument("frame requires indices and an RGB palette");
        }
        if (!service.frontend) {
            service.frontend = std::make_unique<NativeFrontend>(std::getenv("WRF_TRACE") != nullptr);
        }
        service.frontend->present(indices, palette_rgb);
    });
}

std::int32_t NativeServices::poll(void* context, wrf_key_event* event) noexcept
{
    if (event) *event = {};
    return invoke(context, [&](NativeServices& service) {
        if (!event) {
            throw std::invalid_argument("key poll requires an event output");
        }
        if (!service.frontend || !service.frontend->poll(*event))
            return;
        if (event->key > WRF_KEY_NONE && event->key < WRF_KEY_COUNT)
            service.callbacks.base.base.base.base.base.held[event->key] = event->pressed;
        if (std::getenv("WRF_TRACE")) {
            std::cout << "native_key=" << unsigned(event->key)
                      << " pressed=" << unsigned(event->pressed) << std::endl;
        }
    });
}

std::int32_t NativeServices::submit(void* context, std::uint32_t rate, const std::uint8_t* samples,
                                    std::uint32_t count) noexcept
{
    return invoke(context, [&](NativeServices& service) {
        if (!rate || (!samples && count)) {
            throw std::invalid_argument("PCM requires a sample rate and sample buffer");
        }
        service.audio.submit(rate, samples, count);
    });
}

bool NativeServices::closed() const
{
    if (frontend && !window_closed) {
        try {
            frontend->check();
        } catch (const NativeFrontend::Closed&) {
            window_closed = true;
        }
    }
    return window_closed;
}

void NativeServices::finish()
{
    audio.finish();
    if (std::getenv("WRF_TRACE")) audio.print_trace(std::cout);
}

std::string NativeServices::error() const
{
    if (last_error) {
        try {
            std::rethrow_exception(last_error);
        } catch (const std::exception& e) {
            return e.what();
        } catch (...) {
            return "unknown native service failure";
        }
    }
    return {};
}
