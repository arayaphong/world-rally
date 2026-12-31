#include "gl_renderer.h"
#include "module_abi.h"

#include <stdexcept>
#include <string>

namespace {

constexpr char vertex_source[] = R"(#version 300 es
// One triangle that covers the viewport.
void main()
{
    gl_Position = vec4(gl_VertexID == 1 ? 3. : -1., gl_VertexID == 2 ? 3. : -1., 0, 1);
}
)";

// The picture looks like an old CRT. The first pass spreads each game row sideways, as wide as
// the picture on the screen and still 200 rows high. It holds the square root of the light.
constexpr char rows_source[] = R"(#version 300 es
precision highp float;
precision highp int;
uniform lowp sampler2D picture, palette;
uniform float width;
out vec4 light;

void main()
{
    ivec2 size = textureSize(picture, 0);
    float at = gl_FragCoord.x * float(size.x) / width - .5, before = floor(at);
    vec3 sum = vec3(0);
    float weights = 0.;
    for (int i = -1; i <= 2; ++i) {
        ivec2 from = ivec2(clamp(int(before) + i, 0, size.x - 1), int(gl_FragCoord.y));
        vec3 rgb = texelFetch(palette, ivec2(int(texelFetch(picture, from, 0).r * 255. + .5), 0), 0).rgb;
        float away = (at - before - float(i)) / .42, weight = exp(-.5 * away * away);
        sum += pow(rgb, vec3(2.2)) * weight;
        weights += weight;
    }
    light = vec4(sqrt(sum / weights), 1);
}
)";

// The second pass draws each row as a beam that is wider where it is brighter, with dark gaps
// between the rows, through stripes of red, green and blue. The average brightness stays.
constexpr char beam_source[] = R"(#version 300 es
precision highp float;
precision highp int;
uniform highp sampler2D rows;
uniform vec4 area; // left, top, width and height, with y up as in gl_FragCoord
out vec4 color;

void main()
{
    int last = textureSize(rows, 0).y - 1, column = int(gl_FragCoord.x - area.x);
    float at = (area.y - gl_FragCoord.y) * float(last + 1) / area.w - .5, nearest = floor(at + .5);
    vec3 sum = vec3(0);
    for (int i = -1; i <= 1; ++i) {
        vec3 root = texelFetch(rows, ivec2(column, clamp(int(nearest) + i, 0, last)), 0).rgb;
        vec3 spread = .27 + .13 * root, away = (at - nearest - float(i)) / spread;
        sum += root * root * exp(-.5 * away * away) / (spread * 2.5066283);
    }
    vec3 stripe = vec3(.88);
    stripe[column % 3] = 1.24;
    color = vec4(pow(min(sum * stripe, 1.), vec3(1. / 2.2)), 1);
}
)";

constexpr char control_source[] = R"(#version 300 es
precision highp float;
uniform lowp sampler2D image;
uniform vec4 place; // left and top of the image, with y up as in gl_FragCoord
uniform float opacity;
out vec4 color;

void main()
{
    ivec2 at = ivec2(gl_FragCoord.x - place.x, place.y - gl_FragCoord.y);
    color = texelFetch(image, at, 0) * opacity;
}
)";

constexpr char scanline_source[] = R"(#version 300 es
precision highp float;
uniform float height;
out vec4 color;
void main()
{
    float wave = .5 + .5 * cos(6.2831853 * (gl_FragCoord.y / height) * 200.0);
    color = vec4(0.0, 0.0, 0.0, .16 * wave);
}
)";

// HUD and names over 3D world. see_through is the clear color of StripRenderer.
constexpr char overlay_source[] = R"(#version 300 es
precision highp float;
uniform lowp sampler2D picture, palette;
uniform vec4 area;
uniform float clear_color;
out vec4 color;
void main()
{
    vec2 at = vec2((gl_FragCoord.x - area.x) * 320.0 / area.z, (area.y - gl_FragCoord.y) * 200.0 / area.w);
    if (at.x < 0.0 || at.x >= 320.0 || at.y < 0.0 || at.y >= 200.0) discard;
    float index = floor(texelFetch(picture, ivec2(int(at.x), int(at.y)), 0).r * 255.0 + 0.5);
    if (abs(index - clear_color) < 0.5) discard;
    color = vec4(texelFetch(palette, ivec2(int(index), 0), 0).rgb, 1.0);
}
)";

GLuint compile(GLenum type, const char* source)
{
    const GLuint shader = glCreateShader(type);
    glShaderSource(shader, 1, &source, nullptr);
    glCompileShader(shader);
    GLint ok = 0;
    glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
    if (!ok) {
        char log[1024]{};
        glGetShaderInfoLog(shader, sizeof log, nullptr, log);
        throw std::runtime_error(std::string("shader: ") + log);
    }
    return shader;
}

GLuint link(const char* source)
{
    const GLuint program = glCreateProgram();
    for (const auto shader : {compile(GL_VERTEX_SHADER, vertex_source), compile(GL_FRAGMENT_SHADER, source)}) {
        glAttachShader(program, shader);
        glDeleteShader(shader);
    }
    glLinkProgram(program);
    GLint ok = 0;
    glGetProgramiv(program, GL_LINK_STATUS, &ok);
    if (!ok) throw std::runtime_error("cannot link the shaders");
    return program;
}

void sample_exactly()
{
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
}

} // namespace

GlRenderer::GlRenderer() : rows_program(link(rows_source)), beam_program(link(beam_source)), control_program(link(control_source)), overlay_program(link(overlay_source)), scanline_program(link(scanline_source))
{
    glUseProgram(control_program);
    glUniform1i(glGetUniformLocation(control_program, "image"), 0);
    glUseProgram(rows_program);
    glUniform1i(glGetUniformLocation(rows_program, "picture"), 0);
    glUniform1i(glGetUniformLocation(rows_program, "palette"), 1);
    rows_wide = glGetUniformLocation(rows_program, "width");
    picture_place = glGetUniformLocation(beam_program, "area");
    control_place = glGetUniformLocation(control_program, "place");
    overlay_place = glGetUniformLocation(overlay_program, "area");
    overlay_clear = glGetUniformLocation(overlay_program, "clear_color");
    scanline_place = glGetUniformLocation(scanline_program, "height");
    opacity = glGetUniformLocation(control_program, "opacity");
    glGenVertexArrays(1, &vertices);
    glGenTextures(2, textures);
    const struct {
        GLint format;
        GLsizei width, height;
    } layouts[] = {{GL_R8, WRF_FRAME_WIDTH, WRF_FRAME_HEIGHT}, {GL_RGB8, 256, 1}};
    for (int i = 0; i < 2; ++i) {
        glBindTexture(GL_TEXTURE_2D, textures[i]);
        glTexStorage2D(GL_TEXTURE_2D, 1, layouts[i].format, layouts[i].width, layouts[i].height);
        sample_exactly();
    }
    glGenFramebuffers(1, &rows_target);
}

GlRenderer::~GlRenderer()
{
    glDeleteFramebuffers(1, &rows_target);
    glDeleteTextures(1, &rows);
    glDeleteTextures(2, textures);
    glDeleteTextures(CONTROL_COUNT, control_textures);
    glDeleteVertexArrays(1, &vertices);
    glDeleteProgram(rows_program);
    glDeleteProgram(beam_program);
    glDeleteProgram(control_program);
    glDeleteProgram(overlay_program);
    glDeleteProgram(scanline_program);
}

void GlRenderer::set_picture(const std::uint8_t* indices, const std::uint8_t* palette)
{
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glBindTexture(GL_TEXTURE_2D, textures[0]);
    glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, WRF_FRAME_WIDTH, WRF_FRAME_HEIGHT, GL_RED, GL_UNSIGNED_BYTE, indices);
    glBindTexture(GL_TEXTURE_2D, textures[1]);
    glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, 256, 1, GL_RGB, GL_UNSIGNED_BYTE, palette);
}

void GlRenderer::set_control(int control, int width, int height, const void* pixels)
{
    auto& texture = control_textures[control];
    glDeleteTextures(1, &texture);
    glGenTextures(1, &texture);
    glBindTexture(GL_TEXTURE_2D, texture);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, width * 2, height, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
    sample_exactly();
}

// The texture between the two passes follows the width of the picture on the screen.
void GlRenderer::size_rows(int width)
{
    if (width == rows_width) return;
    rows_width = width;
    glDeleteTextures(1, &rows);
    glGenTextures(1, &rows);
    glBindTexture(GL_TEXTURE_2D, rows);
    glTexStorage2D(GL_TEXTURE_2D, 1, GL_RGB10_A2, width, WRF_FRAME_HEIGHT);
    sample_exactly();
    glBindFramebuffer(GL_FRAMEBUFFER, rows_target);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, rows, 0);
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
        throw std::runtime_error("cannot draw into a texture");
}

void GlRenderer::draw(int width, int height, const std::vector<ControlSprite>& controls)
{
    const auto shown = picture_area(width, height);
    const int bottom = height - shown.y - shown.height;
    glActiveTexture(GL_TEXTURE0);
    size_rows(shown.width);
    glBindVertexArray(vertices);
    glBindFramebuffer(GL_FRAMEBUFFER, rows_target);
    glViewport(0, 0, shown.width, WRF_FRAME_HEIGHT);
    glUseProgram(rows_program);
    glUniform1f(rows_wide, float(shown.width));
    for (int i = 0; i < 2; ++i) {
        glActiveTexture(GL_TEXTURE0 + i);
        glBindTexture(GL_TEXTURE_2D, textures[i]);
    }
    glDrawArrays(GL_TRIANGLES, 0, 3);

    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    glViewport(0, 0, width, height);
    glClearColor(0, 0, 0, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glViewport(shown.x, bottom, shown.width, shown.height);
    glUseProgram(beam_program);
    glUniform4f(picture_place, float(shown.x), float(bottom + shown.height), float(shown.width), float(shown.height));
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, rows);
    glDrawArrays(GL_TRIANGLES, 0, 3);

    draw_controls(width, height, controls);
}

void GlRenderer::draw_overlay(int width, int height, int see_through, const std::vector<ControlSprite>& controls)
{
    const auto shown = picture_area(width, height);
    const int bottom = height - shown.y - shown.height;
    glActiveTexture(GL_TEXTURE0);
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    glViewport(0, 0, width, height);
    glDisable(GL_DEPTH_TEST);
    glDisable(GL_CULL_FACE);
    glBindVertexArray(vertices);
    glUseProgram(overlay_program);
    glUniform4f(overlay_place, float(shown.x), float(bottom + shown.height), float(shown.width), float(shown.height));
    glUniform1f(overlay_clear, float(see_through));
    for (int i = 0; i < 2; ++i) {
        glActiveTexture(GL_TEXTURE0 + i);
        glBindTexture(GL_TEXTURE_2D, textures[i]);
    }
    glUniform1i(glGetUniformLocation(overlay_program, "picture"), 0);
    glUniform1i(glGetUniformLocation(overlay_program, "palette"), 1);
    glDrawArrays(GL_TRIANGLES, 0, 3);
    draw_controls(width, height, controls);
    draw_scanlines(width, height);
}

void GlRenderer::draw_scanlines(int width, int height)
{
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    glViewport(0, 0, width, height);
    glDisable(GL_DEPTH_TEST);
    glDisable(GL_CULL_FACE);
    glBindVertexArray(vertices);
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    glUseProgram(scanline_program);
    glUniform1f(scanline_place, static_cast<float>(height));
    glDrawArrays(GL_TRIANGLES, 0, 3);
    glDisable(GL_BLEND);
}

void GlRenderer::draw_controls(int, int height, const std::vector<ControlSprite>& controls)
{
    glActiveTexture(GL_TEXTURE0);
    glUseProgram(control_program);
    glEnable(GL_BLEND);
    glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
    for (const auto& control : controls) {
        const auto& at = control.area;
        if (!control_textures[control.control]) continue;
        glViewport(at.x, height - at.y - at.height, at.width, at.height);
        glBindTexture(GL_TEXTURE_2D, control_textures[control.control]);
        glUniform4f(control_place, float(at.x - (control.pressed ? at.width : 0)), float(height - at.y), 0, 0);
        glUniform1f(opacity, control.over_picture ? .6f : 1.f);
        glDrawArrays(GL_TRIANGLES, 0, 3);
    }
    glDisable(GL_BLEND);
}
