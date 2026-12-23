#pragma once

#include "audio_output.h"
#include "game_files.h"
#include "module_abi.h"
#include "native_frontend.h"
#include "native_mixer.h"
#include "resource_cache.h"

#include <chrono>
#include <exception>
#include <filesystem>
#include <functional>
#include <memory>
#include <string>

class NativeServices {
public:
    // The game writes its saves under root. It reads from there too, unless given other files.
    explicit NativeServices(std::filesystem::path root, std::unique_ptr<GameFiles> files = nullptr);
    NativeServices(const NativeServices&) = delete;
    NativeServices& operator=(const NativeServices&) = delete;

    const wrf_host_v2& host() const { return callbacks.base.base.base; }
    bool closed() const;
    void finish();
    void pump_audio() { mixer.pump(audio); }
    void set_track_loader(std::function<void(unsigned)> loader) { mixer.set_track_loader(std::move(loader)); }
    void track_ready(unsigned number) { mixer.track_ready(number); }
    // Wheel position reported to the scenes until the next call, see wrf_host_with_steering.
    void set_steering(std::int32_t position) { steering = position; }
    std::string error() const;

private:
    std::filesystem::path root;
    std::unique_ptr<GameFiles> files;
    wrf_host_with_steering callbacks;
    std::int32_t steering = 0;
    ResourceCache resource_cache;
    std::unique_ptr<NativeFrontend> frontend;
    AudioOutput audio;
    NativeMixer mixer;
    mutable bool window_closed = false;
    std::chrono::steady_clock::time_point last_read_pump{};
    std::exception_ptr last_error;

    template<class Operation>
    static std::int32_t invoke(void* context, Operation operation) noexcept;

    static std::int32_t read(void*, const char*, std::uint64_t, std::uint8_t*, std::uint32_t, std::uint32_t*) noexcept;
    static std::int32_t write(void*, const char*, const std::uint8_t*, std::uint32_t) noexcept;
    static std::int32_t track(void*, std::uint32_t, std::uint32_t) noexcept;
    static std::int32_t engine(void*, std::uint32_t, std::uint32_t) noexcept;
    static std::int32_t effect(void*, std::uint32_t) noexcept;
    static std::int32_t effect_volume(void*, std::uint32_t) noexcept;
    static std::int32_t read_steering(void*, std::int32_t*) noexcept;
    static std::int32_t present(void*, const std::uint8_t*, const std::uint8_t*) noexcept;
    static std::int32_t poll(void*, wrf_key_event*) noexcept;
    static std::int32_t submit(void*, std::uint32_t, const std::uint8_t*, std::uint32_t) noexcept;
};
