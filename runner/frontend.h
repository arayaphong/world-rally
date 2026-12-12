#pragma once

#include "video_bios.h"

#include <memory>
#include <string_view>

constexpr unsigned screen_width = 320;
constexpr unsigned screen_height = 200;
using RgbFrame = std::array<std::uint8_t, screen_width * screen_height * 3>;

RgbFrame vga_rgb(const RealMode& machine, const VideoBios& video);

class Frontend {
public:
    struct Closed {};

    Frontend(bool show_window, bool trace);
    ~Frontend();

    bool has_window() const { return window != nullptr; }
    bool tracing() const { return trace; }
    void refresh(const RealMode& machine, const VideoBios& video, bool pace = false);
    void scene_ready(std::string_view name) { input_enabled = true; pending_scene = name; }
    void present_indexed(const std::uint8_t* indices, const std::uint8_t* palette_rgb);
    void pump_events();
    void pause_input();
    bool keyboard_pending() const;
    std::uint8_t read_keyboard();

private:
    struct Window;
    std::unique_ptr<Window> window;
    bool trace;
    bool input_enabled = false;
    std::string_view pending_scene;
};
