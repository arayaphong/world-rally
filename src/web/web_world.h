#pragma once

#include "gl_world.h"
#include "world_screen.h"

#include <optional>
#include <vector>

// The world of a race in a WebGL canvas of its own, which the page does not show. NativeFrontend puts it below the frame.
class WebWorld : public WorldScreen {
public:
    // Throws if the browser has no WebGL 2.
    WebWorld();
    ~WebWorld() override;
    void load(const wrf_world_model& model, const wrf_world_textures& textures) override;
    void draw(const wrf_world_picture& picture) override;

private:
    // A phone may take the graphics card away from a page in the background, and give it back empty.
    static bool lost(int event, const void*, void* self);
    static bool restored(int event, const void*, void* self);
    void load_kept();

    int context;
    std::optional<GlWorld> world; // empty without the card
    std::vector<wrf_world_vertex> triangles;
    std::vector<wrf_world_line> lines;
    std::vector<std::uint8_t> ground, things;
    wrf_world_textures textures{};
};

// The color of the next frame that shows the world, or -1 if the frame hides it. Reading it forgets it.
int web_take_see_through();
