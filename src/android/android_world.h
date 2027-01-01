#pragma once

#include "gl_world.h"
#include "world_screen.h"

#include <functional>
#include <utility>

// The world drawn during the current game step, and the frame color that the HUD leaves transparent.
extern bool android_world_frame;
extern int android_world_clear_color;

// OpenGL ES world screen for one Android EGL context. Cached model data is re-uploaded into a replacement context.
class AndroidWorld : public WorldScreen {
public:
    explicit AndroidWorld(std::function<std::pair<int, int>()> size);
    ~AndroidWorld() override;

    void load(const wrf_world_model& model, const wrf_world_textures& textures) override;
    void draw(const wrf_world_picture& picture) override;
    // Redraw the most recent world picture when a menu frame does not render the track.
    void draw_saved();

private:
    void upload();
    std::function<std::pair<int, int>()> surface_size;
    GlWorld world;
    wrf_world_picture last_picture{};
    bool has_last_picture = false;
};
