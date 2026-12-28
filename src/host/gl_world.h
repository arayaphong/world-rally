#pragma once

#include "module_abi.h"

#include <GLES3/gl3.h>

// Draws the world of a race with OpenGL ES 3 or WebGL 2, see wrf_host_with_world. Create it with a current context and
// destroy it before that context.
class GlWorld {
public:
    GlWorld();
    ~GlWorld();
    GlWorld(const GlWorld&) = delete;
    GlWorld& operator=(const GlWorld&) = delete;

    void load(const wrf_world_model& model);
    // Fill the framebuffer in use, which has this size and a depth buffer.
    void draw(const wrf_world_picture& picture, int width, int height);

private:
    struct Program {
        GLuint id = 0;
        GLint eye = -1, lens = -1, depths = -1, pixel = -1, turn = -1, light = -1, widths = -1;
    };
    static Program build(const char* vertex_shader);
    void use(const Program& program, const wrf_world_picture& picture, int width, int height) const;

    Program surfaces, strokes;
    GLuint bends = 0, triangles = 0, lines = 0, surface_layout = 0, stroke_layout = 0;
    float widest = 0; // line
};
