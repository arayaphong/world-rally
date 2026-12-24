#pragma once

#include "module_abi.h"
#include "scene_ids.h"

#include <cstdint>
#include <memory>

enum class GamepadMode { Menu, Setup, Race };
constexpr GamepadMode gamepad_mode(std::uint32_t scene)
{
    return scene == WRF_SCENE_ROAD ? GamepadMode::Race :
           scene == WRF_SCENE_SETUP ? GamepadMode::Setup : GamepadMode::Menu;
}

class NativeFrontend {
public:
    struct Closed {};

    explicit NativeFrontend(bool trace);
    ~NativeFrontend();

    void present(const std::uint8_t* indices, const std::uint8_t* palette);
    bool poll(wrf_key_event& event);
    std::int32_t update_gamepad(GamepadMode mode);
    void rumble(unsigned percent);
    void check() const;

private:
    struct Window;
    std::unique_ptr<Window> window;
};
