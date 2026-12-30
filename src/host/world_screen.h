#pragma once

#include "module_abi.h"

// Draws the world of a race with a graphics card, see wrf_host_with_world.
class WorldScreen {
public:
    virtual ~WorldScreen() = default;
    virtual void load(const wrf_world_model& model, const wrf_world_textures& textures) = 0;
    virtual void draw(const wrf_world_picture& picture) = 0;
};
