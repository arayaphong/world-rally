#pragma once

#include "touch_layout.h"

#include <GLES3/gl3.h>

#include <cstdint>

// Draws the 320x200 picture as on a CRT, and the on-screen controls with OpenGL ES 3. Create it with a current context and destroy it
// before that context. It calls nothing from Android, so tests/android runs it on a PC.
class GlRenderer {
public:
    GlRenderer();
    ~GlRenderer();
    GlRenderer(const GlRenderer&) = delete;
    GlRenderer& operator=(const GlRenderer&) = delete;

    // Palette indices and the 256 RGB colours they stand for.
    void set_picture(const std::uint8_t* indices, const std::uint8_t* palette);
    // The images of a control side by side, idle then pressed, each width by height.
    // They are RGBA with the colours already multiplied by alpha.
    void set_control(int control, int width, int height, const void* pixels);
    // Fill a screen of this size: the picture in the middle, black around it and the controls on top.
    void draw(int width, int height, const std::vector<ControlSprite>& controls = {});
    // Draw the HUD and controls over an already-rendered 3D world. see_through is left untouched.
    void draw_overlay(int width, int height, int see_through, const std::vector<ControlSprite>& controls = {});
    // Apply the scanlines to the finished framebuffer just before it is shown.
    void draw_scanlines(int width, int height);

private:
    GLuint rows_program = 0, beam_program = 0, control_program = 0, scanline_program = 0, overlay_program = 0, rows = 0, rows_target = 0, vertices = 0, textures[2]{}, control_textures[CONTROL_COUNT]{};
    int rows_width = 0;
    GLint rows_wide = -1, picture_place = -1, control_place = -1, opacity = -1, overlay_place = -1, overlay_clear = -1, scanline_place = -1;

    void draw_controls(int width, int height, const std::vector<ControlSprite>& controls);

    void size_rows(int width);
};
