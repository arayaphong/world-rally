#pragma once

#include "module_abi.h"

#include <cstdint>
#include <memory>

class NativeFrontend {
public:
    struct Closed {};

    explicit NativeFrontend(bool trace);
    ~NativeFrontend();

    void present(const std::uint8_t* indices, const std::uint8_t* palette);
    bool poll(wrf_key_event& event);
    void check() const;

private:
    struct Window;
    std::unique_ptr<Window> window;
};
