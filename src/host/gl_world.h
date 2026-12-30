#pragma once

#include "module_abi.h"

#include <GLES3/gl3.h>

#include <cstdint>

// Draws the world of a race with OpenGL ES 3 or WebGL 2, see wrf_host_with_world. Create it with a current context and
// destroy it before that context.
class GlWorld {
public:
    // Whether a program draws instead of a card, which then leaves out what takes it half of its time.
    explicit GlWorld(bool software = false);
    ~GlWorld();
    GlWorld(const GlWorld&) = delete;
    GlWorld& operator=(const GlWorld&) = delete;

    void load(const wrf_world_model& model, const wrf_world_textures& textures);
    // Fill the framebuffer in use, which has this size and a depth buffer.
    // The default origin draws from the lower-left corner, as before. origin_x/y place a partial viewport.
    void draw(const wrf_world_picture& picture, int width, int height, int origin_x = 0, int origin_y = 0);

private:
    struct Program {
        GLuint id = 0;
        GLint eye = -1, lens = -1, depths = -1, pixel = -1, turn = -1, light = -1, widths = -1, background = -1;
        GLint backdrop = -1, backdrop_center = -1, fade_from = -1, ground = -1, shades = -1, things = -1;
    };
    static Program build(const char* vertex_shader, const char* fragment_shader);
    void use(const Program& program, const wrf_world_picture& picture, int width, int height) const;

    // Triangles and lines on the card, with the way to read them.
    struct Buffers {
        GLuint triangles = 0, lines = 0, surface_layout = 0, stroke_layout = 0;
        float widest = 0; // line
    };
    static Buffers make_buffers();
    static void fill(Buffers& buffers, const wrf_world_model& model, GLenum usage);
    static void draw_surfaces(const Buffers& buffers, std::uint32_t first, std::uint32_t count);
    static void draw_strokes(const Buffers& buffers, std::uint32_t first, std::uint32_t count);

    void load_ground(const wrf_world_textures& textures);
    void load_things(const wrf_world_textures& textures) const;
    void load_backdrop(const wrf_world_picture& picture) const;

    Program surfaces, strokes, sky;
    float anisotropy; // how many times the card may read a picture that lies flat to the eye
    GLuint bends = 0, backdrop = 0, ground = 0, things = 0, nothing = 0; // textures and an empty layout
    Buffers course, moving;
    float shades[3] = {1, 0, 1}; // of the ground: how many, where they begin, and how long one is
};
