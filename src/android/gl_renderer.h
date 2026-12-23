#pragma once

#include <GLES3/gl3.h>

#include <cstdint>

struct Area {
    int x, y, width, height; // y runs down from the top
};

// The picture keeps the 4:3 shape of a CRT, centred between the two control panels.
Area picture_area(int width, int height);

// Draws the 320x200 picture with OpenGL ES 3. Create it with a current context and destroy it
// before that context. It calls nothing from Android, so tests/android runs it on a PC.
class GlRenderer {
public:
    GlRenderer();
    ~GlRenderer();
    GlRenderer(const GlRenderer&) = delete;
    GlRenderer& operator=(const GlRenderer&) = delete;

    // Palette indices and the 256 RGB colours they stand for.
    void set_picture(const std::uint8_t* indices, const std::uint8_t* palette);
    // Fill a screen of this size: the picture in the middle and black around it.
    void draw(int width, int height) const;

private:
    GLuint program = 0, vertices = 0, textures[2]{};
    GLint area = -1;
};
