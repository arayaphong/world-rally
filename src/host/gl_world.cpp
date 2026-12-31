#include "gl_world.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <initializer_list>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace {

constexpr float nearest = 8; // way ahead
constexpr int bend_columns = 64;

// Both programs begin with this. The bends lie in a texture of 64 columns, because one row could be too long.
constexpr char header[] = R"(#version 300 es
precision highp float;
precision highp int;
precision highp isampler2D;
uniform isampler2D bends;
uniform vec3 eye;
uniform vec3 lens;    // the center and the scale, in pixels of the 320x200 picture
uniform vec2 turn;    // cosine and sine
uniform vec2 depths;  // the nearest and the farthest
uniform vec4 pixel;   // the size of the picture in pixels, and that of a pixel of the 320x200 picture

// The place in that picture before the division by the depth, which comes last.
vec3 project(vec3 place)
{
    float depth = place.z - eye.z;
    ivec2 size = textureSize(bends, 0);
    int at = clamp(int(floor(depth)), 0, size.x * size.y - 1);
    float bend = float(texelFetch(bends, ivec2(at % size.x, at / size.x), 0).r);
    vec2 aside = vec2(place.x + bend - eye.x, eye.y - place.y) * lens.z;
    return vec3(lens.xy * depth + aside * turn.x + vec2(aside.y, -aside.x) * turn.y, depth);
}
vec4 on_card(vec3 point)
{
    float n = depths.x, f = depths.y;
    return vec4(point.x / 160. - point.z, point.z - point.y / 100., ((f + n) * point.z - 2. * f * n) / (f - n), point.z);
}
)";

constexpr char surface_shader[] = R"(
layout(location = 0) in vec3 place;
layout(location = 1) in vec4 color;
layout(location = 2) in vec3 texture_place;
out vec4 paint;
out float ahead;
out vec3 spot;
void main()
{
    paint = color;
    spot = texture_place;
    vec3 point = project(place);
    ahead = point.z;
    gl_Position = on_card(point);
    // ROAD leaves out a thing whose middle is this near, or that reaches behind the eye. A sign that hangs over the road
    // would fill the whole picture. The card cuts off what lies before the nearest depth, which costs less than a
    // condition for each pixel.
    if (int(color.a * 255. + .5) == 253) {
        float middle = ahead - (color.g * 255. - 128.);
        if (middle < 53.5 || middle + color.b * 255. - 128. < .5) gl_Position.z = -2. * gl_Position.w;
    }
}
)";

// One triangle that covers the picture.
constexpr char sky_shader[] = R"(
void main() { gl_Position = vec4(gl_VertexID == 1 ? 3. : -1., gl_VertexID == 2 ? 3. : -1., 0., 1.); }
)";

// Each line is a thin rectangle on the screen, since the width of GL_LINES is one pixel on most cards.
constexpr char stroke_shader[] = R"(
layout(location = 0) in vec3 from;
layout(location = 1) in vec3 to;
layout(location = 2) in vec4 color;
layout(location = 3) in vec2 width_and_reach;
uniform vec3 background;
uniform vec2 widths; // draw the lines from the first width up to the second
flat out vec4 paint;
void main()
{
    float width = width_and_reach.x, reach = width_and_reach.y;
    float ahead = min(from.z, to.z) - eye.z;
    float faint = reach > 0. ? smoothstep(.5, 1., ahead / reach) : 0.;
    paint = vec4(mix(color.rgb, background, faint), 1.);
    if (faint >= 1. || width < widths.x || width >= widths.y) { gl_Position = vec4(2., 2., 2., 1.); return; }
    vec3 a = project(from), b = project(to);
    if (max(a.z, b.z) <= depths.x) { gl_Position = vec4(2., 2., 2., 1.); return; }
    if (a.z < depths.x) a = mix(a, b, (depths.x - a.z) / (b.z - a.z));
    if (b.z < depths.x) b = mix(b, a, (depths.x - b.z) / (a.z - b.z));
    vec2 along = (b.xy / b.z - a.xy / a.z) * pixel.zw;
    float size = length(along);
    along = size > 0. ? along / size : vec2(1., 0.);
    // A little more than a pixel, or a line just between two columns of pixels could miss both.
    float half_width = max(width * pixel.w, 1.01) * .5;
    vec3 end = (gl_VertexID & 1) == 0 ? a : b;
    vec2 aside = vec2(-along.y, along.x) * ((gl_VertexID & 2) == 0 ? -half_width : half_width);
    aside += along * ((gl_VertexID & 1) == 0 ? -half_width : half_width); // fills the corner between two lines
    end.xy += aside / pixel.zw * end.z;
    gl_Position = on_card(end);
}
)";

constexpr char paint_shader[] = R"(#version 300 es
precision mediump float;
uniform float light;
flat in vec4 paint;
out vec4 result;
void main() { result = vec4(paint.rgb * light, 1.); }
)";

// The backdrop at a pixel, before the picture turns.
constexpr char backdrop_shader[] = R"(#version 300 es
precision highp float;
uniform float light;
uniform vec3 lens;
uniform vec2 turn;
uniform vec4 pixel;
uniform sampler2D backdrop;
uniform vec2 backdrop_center;
out vec4 result;
vec3 behind(float level)
{
    vec2 off = vec2(gl_FragCoord.x, pixel.y - gl_FragCoord.y) / pixel.zw - lens.xy;
    vec2 place = vec2(off.x * turn.x - off.y * turn.y, off.x * turn.y + off.y * turn.x) / dot(turn, turn) + backdrop_center;
    return textureLod(backdrop, place / vec2(textureSize(backdrop, 0)), level).rgb;
}
)";
constexpr char sky_paint_shader[] = R"(
void main() { result = vec4(behind(0.) * light, 1.); }
)";
constexpr char surface_paint_shader[] = R"(
uniform vec2 depths;
uniform float fade_from; // 0 without a backdrop
uniform highp sampler2DArray ground;
uniform sampler2D things;
uniform vec3 shades; // of each tile: how many, where the last one begins, and how long one is
in vec4 paint;
in float ahead;
in vec3 spot;
void main()
{
    // The card compares neighbouring pixels for the size of the picture to use, which works only outside of conditions.
    // Reading the pictures does take time, so each pixel reads no more than it shows.
    int kind = int(paint.a * 255. + .5);
    vec2 place = kind == 253 ? vec2(spot.x, spot.y / max(spot.z, 1e-6)) : spot.xy, to_right = dFdx(place), up = dFdy(place);
    vec3 color = paint.rgb;
    if (kind == 254) {
        float shade = clamp(shades.x - 1. - (ahead - shades.y) / shades.z, 0., shades.x - 1.), first = min(floor(shade), max(shades.x - 2., 0.));
        float layer = spot.z * shades.x + first;
        color = textureGrad(ground, vec3(place, layer), to_right, up).rgb;
        if (shade > first) color = mix(color, textureGrad(ground, vec3(place, layer + 1.), to_right, up).rgb, shade - first);
    } else if (kind == 253) {
        color = textureGrad(things, place, to_right, up).rgb * paint.r * (255. / 128.);
    }
    if (fade_from > 0. && ahead > fade_from) {
        // A hill must hide the mountains behind it as long as it shows. So it turns into a blurred backdrop, which has
        // the right color but no details, and only at the very end into the real one.
        color = mix(color, behind(5.), smoothstep(fade_from, mix(fade_from, depths.y, .9), ahead));
        color = mix(color, behind(0.), smoothstep(mix(fade_from, depths.y, .85), depths.y, ahead));
    }
    result = vec4(color * light, 1.);
}
)";

GLuint compile(GLenum kind, std::initializer_list<const char*> parts)
{
    const GLuint shader = glCreateShader(kind);
    glShaderSource(shader, static_cast<GLsizei>(parts.size()), parts.begin(), nullptr);
    glCompileShader(shader);
    GLint good = 0;
    glGetShaderiv(shader, GL_COMPILE_STATUS, &good);
    if (!good) {
        char log[1024] = "";
        glGetShaderInfoLog(shader, sizeof log, nullptr, log);
        glDeleteShader(shader);
        throw std::runtime_error(std::string("cannot compile the shader of the world: ") + log);
    }
    return shader;
}

constexpr std::uint8_t white[4] = {255, 255, 255, 255}; // where there is no picture

// From EXT_texture_filter_anisotropic, which keeps the ground clear where it lies flat to the eye.
constexpr GLenum texture_anisotropy = 0x84FE, max_texture_anisotropy = 0x84FF;

float anisotropy_of(bool software)
{
    if (software) return 1;
    GLint count = 0;
    glGetIntegerv(GL_NUM_EXTENSIONS, &count);
    for (GLint i = 0; i < count; ++i) {
        const std::string_view name = reinterpret_cast<const char*>(glGetStringi(GL_EXTENSIONS, static_cast<GLuint>(i)));
        if (!name.ends_with("EXT_texture_filter_anisotropic")) continue;
        float most = 1;
        glGetFloatv(max_texture_anisotropy, &most);
        return std::min(most, 4.f);
    }
    return 1;
}

const void* offset(std::size_t bytes) { return reinterpret_cast<const void*>(bytes); }

} // namespace

GlWorld::Program GlWorld::build(const char* vertex_shader, const char* fragment_shader)
{
    Program program;
    const GLuint vertex = compile(GL_VERTEX_SHADER, {header, vertex_shader});
    const GLuint fragment = fragment_shader ? compile(GL_FRAGMENT_SHADER, {backdrop_shader, fragment_shader}) : compile(GL_FRAGMENT_SHADER, {paint_shader});
    program.id = glCreateProgram();
    for (const GLuint shader : {vertex, fragment}) {
        glAttachShader(program.id, shader);
        glDeleteShader(shader);
    }
    glLinkProgram(program.id);
    GLint good = 0;
    glGetProgramiv(program.id, GL_LINK_STATUS, &good);
    if (!good) throw std::runtime_error("cannot link the shaders of the world");
    program.eye = glGetUniformLocation(program.id, "eye");
    program.lens = glGetUniformLocation(program.id, "lens");
    program.depths = glGetUniformLocation(program.id, "depths");
    program.pixel = glGetUniformLocation(program.id, "pixel");
    program.turn = glGetUniformLocation(program.id, "turn");
    program.light = glGetUniformLocation(program.id, "light");
    program.widths = glGetUniformLocation(program.id, "widths");
    program.background = glGetUniformLocation(program.id, "background");
    program.backdrop = glGetUniformLocation(program.id, "backdrop");
    program.backdrop_center = glGetUniformLocation(program.id, "backdrop_center");
    program.fade_from = glGetUniformLocation(program.id, "fade_from");
    program.ground = glGetUniformLocation(program.id, "ground");
    program.things = glGetUniformLocation(program.id, "things");
    program.shades = glGetUniformLocation(program.id, "shades");
    return program;
}

GlWorld::GlWorld(bool software)
    : surfaces(build(surface_shader, surface_paint_shader)), strokes(build(stroke_shader, nullptr)), sky(build(sky_shader, sky_paint_shader)),
      anisotropy(anisotropy_of(software))
{
    glGenTextures(1, &bends);
    glBindTexture(GL_TEXTURE_2D, bends);
    for (const GLenum filter : {GL_TEXTURE_MIN_FILTER, GL_TEXTURE_MAG_FILTER}) glTexParameteri(GL_TEXTURE_2D, filter, GL_NEAREST);
    for (const GLenum side : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T}) glTexParameteri(GL_TEXTURE_2D, side, GL_CLAMP_TO_EDGE);
    glGenTextures(1, &backdrop);
    glBindTexture(GL_TEXTURE_2D, backdrop);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    const GLubyte black[4] = {0, 0, 0, 255};
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 1, 1, 0, GL_RGBA, GL_UNSIGNED_BYTE, black);
    glGenTextures(1, &ground);
    glGenTextures(1, &things);
    glGenVertexArrays(1, &nothing);
    course = make_buffers();
    moving = make_buffers();
    load({}, {});
}

GlWorld::~GlWorld()
{
    glDeleteProgram(surfaces.id);
    glDeleteProgram(strokes.id);
    glDeleteProgram(sky.id);
    glDeleteTextures(1, &bends);
    glDeleteTextures(1, &backdrop);
    glDeleteTextures(1, &ground);
    glDeleteTextures(1, &things);
    glDeleteVertexArrays(1, &nothing);
    for (const Buffers& buffers : {course, moving}) {
        glDeleteBuffers(1, &buffers.triangles);
        glDeleteBuffers(1, &buffers.lines);
        glDeleteVertexArrays(1, &buffers.surface_layout);
        glDeleteVertexArrays(1, &buffers.stroke_layout);
    }
}

GlWorld::Buffers GlWorld::make_buffers()
{
    Buffers buffers;
    glGenBuffers(1, &buffers.triangles);
    glGenBuffers(1, &buffers.lines);
    glGenVertexArrays(1, &buffers.surface_layout);
    glGenVertexArrays(1, &buffers.stroke_layout);

    glBindVertexArray(buffers.surface_layout);
    glBindBuffer(GL_ARRAY_BUFFER, buffers.triangles);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, sizeof(wrf_world_vertex), offset(offsetof(wrf_world_vertex, place)));
    glEnableVertexAttribArray(1);
    glVertexAttribPointer(1, 4, GL_UNSIGNED_BYTE, GL_TRUE, sizeof(wrf_world_vertex), offset(offsetof(wrf_world_vertex, color)));
    glEnableVertexAttribArray(2);
    glVertexAttribPointer(2, 3, GL_FLOAT, GL_FALSE, sizeof(wrf_world_vertex), offset(offsetof(wrf_world_vertex, texture)));
    glBindVertexArray(0);
    return buffers;
}

void GlWorld::fill(Buffers& buffers, const wrf_world_model& model, GLenum usage)
{
    glBindBuffer(GL_ARRAY_BUFFER, buffers.triangles);
    glBufferData(GL_ARRAY_BUFFER, static_cast<GLsizeiptr>(model.triangle_vertex_count * sizeof(wrf_world_vertex)), model.triangles, usage);
    glBindBuffer(GL_ARRAY_BUFFER, buffers.lines);
    glBufferData(GL_ARRAY_BUFFER, static_cast<GLsizeiptr>(model.line_count * sizeof(wrf_world_line)), model.lines, usage);
    buffers.widest = 0;
    for (std::uint32_t i = 0; i < model.line_count; ++i) buffers.widest = std::max(buffers.widest, model.lines[i].width);
}

void GlWorld::load(const wrf_world_model& model, const wrf_world_textures& textures)
{
    fill(course, model, GL_STATIC_DRAW);
    load_ground(textures);
    load_things(textures);
}

// Each tile is a layer of its own, so that the smaller pictures for the distance do not mix it with others.
void GlWorld::load_ground(const wrf_world_textures& textures)
{
    const wrf_world_textures one{white, 1, 1, 1, 1, 0, 1, nullptr, 0, 0};
    const wrf_world_textures& all = textures.ground ? textures : one;
    glActiveTexture(GL_TEXTURE2);
    glBindTexture(GL_TEXTURE_2D_ARRAY, ground);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
    glTexImage3D(GL_TEXTURE_2D_ARRAY, 0, GL_RGBA8, static_cast<GLsizei>(all.ground_width), static_cast<GLsizei>(all.ground_height),
                 static_cast<GLsizei>(all.ground_count * all.ground_shades), 0, GL_RGBA, GL_UNSIGNED_BYTE, all.ground);
    glGenerateMipmap(GL_TEXTURE_2D_ARRAY);
    shades[0] = static_cast<float>(all.ground_shades), shades[1] = all.shades_from, shades[2] = all.shade_length;
    glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_WRAP_S, GL_REPEAT);
    glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
    if (anisotropy > 1) glTexParameterf(GL_TEXTURE_2D_ARRAY, texture_anisotropy, anisotropy);
}

void GlWorld::load_things(const wrf_world_textures& textures) const
{
    const bool some = textures.things;
    glActiveTexture(GL_TEXTURE3);
    glBindTexture(GL_TEXTURE_2D, things);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, some ? static_cast<GLsizei>(textures.things_width) : 1, some ? static_cast<GLsizei>(textures.things_height) : 1,
                 0, GL_RGBA, GL_UNSIGNED_BYTE, some ? textures.things : white);
    // Smaller ones would mix pictures that lie next to each other.
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAX_LEVEL, 3);
    glGenerateMipmap(GL_TEXTURE_2D);
    for (const GLenum side : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T}) glTexParameteri(GL_TEXTURE_2D, side, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
    if (anisotropy > 1) glTexParameterf(GL_TEXTURE_2D, texture_anisotropy, anisotropy);
}

void GlWorld::draw_surfaces(const Buffers& buffers, std::uint32_t first, std::uint32_t count)
{
    if (!count) return;
    glBindVertexArray(buffers.surface_layout);
    glDrawArrays(GL_TRIANGLES, static_cast<GLint>(first), static_cast<GLsizei>(count));
}

// OpenGL ES cannot start at a later instance, so the layout starts there.
void GlWorld::draw_strokes(const Buffers& buffers, std::uint32_t first, std::uint32_t count)
{
    if (!count) return;
    glBindVertexArray(buffers.stroke_layout);
    glBindBuffer(GL_ARRAY_BUFFER, buffers.lines);
    const std::size_t start = first * sizeof(wrf_world_line);
    const auto attribute = [&](GLuint index, GLint size, GLenum type, GLboolean normalized, std::size_t at) {
        glEnableVertexAttribArray(index);
        glVertexAttribPointer(index, size, type, normalized, sizeof(wrf_world_line), offset(start + at));
        glVertexAttribDivisor(index, 1);
    };
    attribute(0, 3, GL_FLOAT, GL_FALSE, offsetof(wrf_world_line, from.place));
    attribute(1, 3, GL_FLOAT, GL_FALSE, offsetof(wrf_world_line, to.place));
    attribute(2, 4, GL_UNSIGNED_BYTE, GL_TRUE, offsetof(wrf_world_line, from.color));
    static_assert(offsetof(wrf_world_line, reach) == offsetof(wrf_world_line, width) + sizeof(float));
    attribute(3, 2, GL_FLOAT, GL_FALSE, offsetof(wrf_world_line, width));
    glDrawArraysInstanced(GL_TRIANGLE_STRIP, 0, 4, static_cast<GLsizei>(count));
}

void GlWorld::use(const Program& program, const wrf_world_picture& picture, int width, int height) const
{
    glUseProgram(program.id);
    glUniform3fv(program.eye, 1, picture.eye);
    glUniform3f(program.lens, picture.center[0], picture.center[1], picture.scale);
    glUniform2fv(program.turn, 1, picture.turn);
    glUniform1f(program.light, picture.light);
    glUniform3f(program.background, picture.background[0] / 255.f, picture.background[1] / 255.f, picture.background[2] / 255.f);
    glUniform2f(program.depths, nearest, picture.farthest);
    glUniform1i(program.backdrop, 1);
    glUniform1i(program.ground, 2);
    glUniform1i(program.things, 3);
    glUniform3fv(program.shades, 1, shades);
    glUniform2fv(program.backdrop_center, 1, picture.backdrop_center);
    glUniform1f(program.fade_from, picture.backdrop ? picture.fade_from : 0);
    const auto w = static_cast<float>(width), h = static_cast<float>(height);
    glUniform4f(program.pixel, w, h, w / WRF_FRAME_WIDTH, h / WRF_FRAME_HEIGHT);
}

void GlWorld::load_backdrop(const wrf_world_picture& picture) const
{
    glActiveTexture(GL_TEXTURE1);
    glBindTexture(GL_TEXTURE_2D, backdrop);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
    if (!picture.backdrop) return;
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, WRF_FRAME_WIDTH, WRF_FRAME_HEIGHT, 0, GL_RGBA, GL_UNSIGNED_BYTE, picture.backdrop);
    glGenerateMipmap(GL_TEXTURE_2D);
}

void GlWorld::draw(const wrf_world_picture& picture, int width, int height, int origin_x, int origin_y)
{
    load_backdrop(picture);
    glActiveTexture(GL_TEXTURE2);
    glBindTexture(GL_TEXTURE_2D_ARRAY, ground);
    glActiveTexture(GL_TEXTURE3);
    glBindTexture(GL_TEXTURE_2D, things);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, bends);
    // Whole rows of the texture, where the last bend goes on.
    const int bend_rows = (static_cast<int>(picture.bend_count) + bend_columns - 1) / bend_columns;
    std::vector<std::int16_t> table(picture.bends, picture.bends + picture.bend_count);
    table.resize(static_cast<std::size_t>(bend_rows * bend_columns), table.back());
    glPixelStorei(GL_UNPACK_ALIGNMENT, 2);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_R16I, bend_columns, bend_rows, 0, GL_RED_INTEGER, GL_SHORT, table.data());

    glViewport(origin_x, origin_y, width, height);
    glDisable(GL_BLEND);
    glDisable(GL_CULL_FACE);
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LEQUAL);
    glDepthMask(GL_TRUE);
    const auto shade = [&](int channel) { return static_cast<float>(picture.background[channel]) / 255 * picture.light; };
    glClearColor(shade(0), shade(1), shade(2), 1);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

    if (picture.backdrop) {
        glDisable(GL_DEPTH_TEST);
        use(sky, picture, width, height);
        glBindVertexArray(nothing);
        glDrawArrays(GL_TRIANGLES, 0, 3);
        glEnable(GL_DEPTH_TEST);
    }

    fill(moving, picture.moving, GL_STREAM_DRAW);
    const float widest = std::max(course.widest, moving.widest);

    // Push the surfaces back by what their depth changes over the width of a line, or they would hide half of it.
    glEnable(GL_POLYGON_OFFSET_FILL);
    glPolygonOffset(1 + widest * static_cast<float>(height) / WRF_FRAME_HEIGHT / 2, 1);
    use(surfaces, picture, width, height);
    draw_surfaces(course, picture.first_vertex, picture.vertex_count);
    draw_surfaces(moving, 0, picture.moving.triangle_vertex_count);
    glDisable(GL_POLYGON_OFFSET_FILL);

    // Only surfaces hide a line. The widest ones come last, so that they show where many share a row of pixels.
    use(strokes, picture, width, height);
    glDepthMask(GL_FALSE);
    for (const auto& [from, to] : {std::pair{0.f, course.widest}, std::pair{course.widest, 1e9f}}) {
        glUniform2f(strokes.widths, from, to);
        draw_strokes(course, picture.first_line, picture.line_count);
    }
    glUniform2f(strokes.widths, 0, 1e9f);
    draw_strokes(moving, 0, picture.moving.line_count);
    glDepthMask(GL_TRUE);
    glBindVertexArray(0);
}
