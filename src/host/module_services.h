#pragma once

#include "audio_output.h"
#include "game_files.h"
#include "module_abi.h"
#include "native_frontend.h"
#include "native_mixer.h"
#include "resource_cache.h"
#include "world_screen.h"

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

    const wrf_host_v2& host() const { return callbacks.base.base.base.base.base.base; }
    bool closed() const;
    void finish();
    void pump_audio() { mixer.pump(audio); }
    void set_track_loader(std::function<void(unsigned)> loader) { mixer.set_track_loader(std::move(loader)); }
    void track_ready(unsigned number) { mixer.track_ready(number); }
    // Wheel position reported to the scenes until the next call, see wrf_host_with_steering.
    void set_steering(std::int32_t position) { steering = position; }
    // Whether the race shows its pause menu or its result, see wrf_host_with_menu.
    bool race_menu_open() const { return race_menu; }
    // Let the next race use a renderer that needs the graphics card. The screen must live longer than this object.
    void use_world_screen(WorldScreen& screen, std::string renderer);
    void update_gamepad(GamepadMode mode) { if (frontend) steering = frontend->update_gamepad(mode); }
    std::string error() const;

private:
    std::filesystem::path root;
    std::unique_ptr<GameFiles> files;
    wrf_host_with_world callbacks;
    WorldScreen* world_screen = nullptr;
    std::string world_renderer;
    std::int32_t steering = 0;
    bool race_menu = false;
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
    static std::int32_t menu_open(void*, std::uint32_t) noexcept;
    static std::int32_t load_world(void*, const wrf_world_model*, const wrf_world_textures*) noexcept;
    static std::int32_t draw_world(void*, const wrf_world_picture*) noexcept;
    static std::int32_t present(void*, const std::uint8_t*, const std::uint8_t*) noexcept;
    static std::int32_t poll(void*, wrf_key_event*) noexcept;
    static std::int32_t submit(void*, std::uint32_t, const std::uint8_t*, std::uint32_t) noexcept;
};
