#pragma once

#include "audio_output.h"
#include "module_abi.h"
#include "native_frontend.h"
#include "native_mixer.h"

#include <exception>
#include <filesystem>
#include <memory>
#include <string>

class NativeServices {
public:
    explicit NativeServices(std::filesystem::path root);
    NativeServices(const NativeServices&) = delete;
    NativeServices& operator=(const NativeServices&) = delete;

    const wrf_host_v1& host() const { return callbacks; }
    bool closed() const;
    void finish();
    void pump_audio() { mixer.pump(audio); }
    std::string error() const;

private:
    std::filesystem::path root;
    wrf_host_v1 callbacks;
    std::unique_ptr<NativeFrontend> frontend;
    AudioOutput audio;
    NativeMixer mixer;
    std::uint8_t pending_scan = 0;
    mutable bool window_closed = false;
    std::exception_ptr last_error;

    template<class Operation>
    static std::int32_t invoke(void* context, Operation operation) noexcept;

    static std::int32_t read(void*, const char*, std::uint64_t, std::uint8_t*, std::uint32_t, std::uint32_t*) noexcept;
    static std::int32_t write(void*, const char*, const std::uint8_t*, std::uint32_t) noexcept;
    static std::int32_t track(void*, std::uint32_t, std::uint32_t) noexcept;
    static std::int32_t engine(void*, std::uint32_t, std::uint32_t) noexcept;
    static std::int32_t effect(void*, std::uint32_t) noexcept;
    static std::int32_t present(void*, const std::uint8_t*, const std::uint8_t*) noexcept;
    static std::int32_t poll(void*, std::uint8_t*, std::uint32_t*) noexcept;
    static std::int32_t submit(void*, std::uint32_t, const std::uint8_t*, std::uint32_t) noexcept;
};
