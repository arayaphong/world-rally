#include "module_services.h"

#include <cerrno>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <unistd.h>
#include <iostream>
#include <stdexcept>

namespace fs = std::filesystem;

namespace {
// ABI v1 and SETUP.CFG keep the game's Set 1 codes at the module boundary.
unsigned scan_code(NativeKey key)
{
    switch (key) {
    case NativeKey::up: return 0xe048;
    case NativeKey::down: return 0xe050;
    case NativeKey::left: return 0xe04b;
    case NativeKey::right: return 0xe04d;
    case NativeKey::enter: return 0x1c;
    case NativeKey::space: return 0x39;
    case NativeKey::escape: return 0x01;
    case NativeKey::none: return 0;
    }
    return 0;
}
}

NativeServices::NativeServices(fs::path installation_root)
    : root(fs::absolute(installation_root)),
      callbacks{WRF_SCENE_ABI_V1, sizeof(wrf_host_v1), this, read, present, poll, submit, write, track, engine, effect}, mixer(root)
{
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
        if (relative.is_absolute() || *relative.begin() == "..") {
            throw std::invalid_argument("resource path must be relative to the installation root");
        }
        const auto file = service.root / relative;
        if (!fs::exists(file)) {
            missing = true;
            throw std::runtime_error("resource does not exist: " + file.string());
        }
        if (!fs::is_regular_file(file)) {
            throw std::runtime_error("resource is not a regular file: " + file.string());
        }
        std::ifstream input(file, std::ios::binary | std::ios::ate);
        const auto size = input.tellg();
        if (size < 0) {
            throw std::runtime_error("cannot open resource: " + file.string());
        }
        if (capacity && offset < static_cast<std::uint64_t>(size)) {
            input.seekg(static_cast<std::streamoff>(offset));
            input.read(reinterpret_cast<char*>(out), capacity);
            if (input.bad() || (input.fail() && !input.eof())) {
                throw std::runtime_error("cannot read resource: " + file.string());
            }
            *bytes_read = static_cast<std::uint32_t>(input.gcount());
        }
        if (std::getenv("WRF_TRACE")) {
            std::cout << "native_asset_read=" << file.string() << " offset=" << std::dec << offset
                      << " bytes=" << *bytes_read << std::endl;
        }
    });
    return missing ? -2 : status;
}

std::int32_t NativeServices::write(void* context, const char* path, const std::uint8_t* data,
                                   std::uint32_t size) noexcept
{
    return invoke(context, [&](NativeServices& service) {
        const std::string name = path ? path : "";
        if (!data || !((name == "WorldRal/SETUP/SETUP.CFG" && size == 68) ||
                       (name == "WorldRal/HISCORE/HISCORE.DAT" && size == 512))) {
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
        if (::close(fd) || done != size || std::rename(temp.c_str(), target.c_str())) {
            std::remove(temp.c_str());
            throw std::runtime_error("cannot save " + name);
        }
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

std::int32_t NativeServices::poll(void* context, std::uint8_t* scan, std::uint32_t* has_key) noexcept
{
    if (has_key) {
        *has_key = 0;
    }
    return invoke(context, [&](NativeServices& service) {
        if (!scan || !has_key) {
            throw std::invalid_argument("key poll requires scan and has_key outputs");
        }
        *scan = 0;
        if (service.pending_scan) {
            *scan = service.pending_scan;
            service.pending_scan = 0;
        } else {
            NativeKeyEvent event{};
            if (!service.frontend || !service.frontend->poll(event)) return;
            const unsigned code = scan_code(event.key);
            *scan = static_cast<std::uint8_t>(code | (event.pressed ? 0 : 0x80));
            if (code > 0xff) {
                service.pending_scan = *scan;
                *scan = static_cast<std::uint8_t>(code >> 8);
            }
        }
        *has_key = 1;
        if (std::getenv("WRF_TRACE"))
            std::cout << "keyboard_scan=" << std::hex << unsigned(*scan) << std::dec << std::endl;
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
