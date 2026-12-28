#pragma once
#include "module_abi.h"
#include "require.h"
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <deque>
#include <map>
#include <memory>
#include <string>
#include <unistd.h>
#include <vector>

// A host in memory. It writes down every call, and can fail one or offer fewer services.
struct FakeHost {
    wrf_host_with_world services{};
    std::map<std::string, std::vector<std::uint8_t>> files;
    std::deque<wrf_key_event> keys;
    std::vector<std::uint8_t> frame, palette;
    std::vector<std::string> calls;
    std::vector<wrf_world_vertex> vertices, moving_vertices;
    std::vector<wrf_world_line> lines, moving_lines;
    wrf_world_textures textures{}; // what they point at is gone after the call
    wrf_world_picture world{}; // what it points at is gone after the call
    std::string failing; // the name of a call that returns 14
    std::uint32_t longest_read = UINT32_MAX;
    std::int32_t wheel = 0;

    wrf_host_v2& base() { return services.base.base.base.base.base.base; }
    std::int32_t record(const std::string& name, const std::string& values = "")
    {
        calls.push_back(name + values);
        return name == failing ? 14 : 0;
    }
    std::string take_calls()
    {
        std::string all;
        for (const auto& call : calls) all += (all.empty() ? "" : ", ") + call;
        calls.clear();
        return all;
    }

    FakeHost()
    {
        static const auto self = [](void* context) -> FakeHost& { return *static_cast<FakeHost*>(context); };
        static const auto text = [](auto... values) { return ((" " + std::to_string(values)) + ...); };
        base() = {WRF_SCENE_ABI_V3, sizeof(services), this,
            [](void* c, const char* path, std::uint64_t offset, std::uint8_t* out, std::uint32_t capacity, std::uint32_t* count) {
                auto& host = self(c);
                const auto file = host.files.find(path);
                if (file == host.files.end()) return -2;
                if (host.failing == "read" && offset > 0) return -2;
                if (host.failing == "first read") return 14;
                const auto left = file->second.size() - std::min<std::size_t>(offset, file->second.size());
                *count = std::uint32_t(std::min<std::size_t>({left, capacity, host.longest_read}));
                std::copy_n(file->second.begin() + std::ptrdiff_t(file->second.size() - left), *count, out);
                return 0;
            },
            [](void* c, const std::uint8_t* pixels, const std::uint8_t* rgb) {
                self(c).frame.assign(pixels, pixels + 64000);
                self(c).palette.assign(rgb, rgb + 768);
                return self(c).record("present");
            },
            [](void* c, wrf_key_event* event) {
                auto& host = self(c);
                *event = {};
                if (!host.keys.empty()) {
                    *event = host.keys.front();
                    host.keys.pop_front();
                }
                return host.failing == "poll" ? 14 : 0;
            },
            [](void*, std::uint32_t, const std::uint8_t*, std::uint32_t) { return 0; },
            [](void* c, const char* path, const std::uint8_t* data, std::uint32_t size) {
                const auto status = self(c).record("write", " " + std::string(path));
                if (!status) self(c).files[path].assign(data, data + size);
                return status;
            },
            [](void* c, std::uint32_t track, std::uint32_t volume) { return self(c).record("track", text(track, volume)); },
            [](void* c, std::uint32_t speed, std::uint32_t throttle) { return self(c).record("engine", text(speed, throttle)); },
            [](void* c, std::uint32_t id) { return self(c).record("effect", text(id)); }};
        services.base.base.base.base.set_effect_volume = [](void* c, std::uint32_t percent) { return self(c).record("volume", text(percent)); };
        services.base.base.base.read_steering = [](void* c, std::int32_t* position) {
            *position = self(c).wheel;
            return self(c).record("wheel");
        };
        services.base.base.rumble = [](void* c, std::uint32_t percent) { return self(c).record("rumble", text(percent)); };
        services.base.set_menu_open = [](void* c, std::uint32_t open) { return self(c).record("menu", text(open)); };
        services.load_world = [](void* c, const wrf_world_model* model, const wrf_world_textures* textures) {
            auto& host = self(c);
            host.vertices.assign(model->triangles, model->triangles + model->triangle_vertex_count);
            host.lines.assign(model->lines, model->lines + model->line_count);
            host.textures = *textures;
            return host.record("load world");
        };
        services.draw_world = [](void* c, const wrf_world_picture* picture) {
            auto& host = self(c);
            host.world = *picture;
            const auto& moving = picture->moving;
            host.moving_vertices.assign(moving.triangles, moving.triangles + moving.triangle_vertex_count);
            host.moving_lines.assign(moving.lines, moving.lines + moving.line_count);
            return host.record("draw world");
        };
    }
    FakeHost(const FakeHost&) = delete;
    FakeHost& operator=(const FakeHost&) = delete;
};

template <class Error, class Action>
std::string error_of(Action action)
{
    try {
        action();
    } catch (const Error& error) {
        return error.what();
    }
    return "no error";
}

// Run the action and return what it printed to stderr.
template <class Action>
std::string printed(Action action)
{
    std::fflush(stderr);
    const int terminal = dup(2);
    const std::unique_ptr<std::FILE, int (*)(std::FILE*)> file(std::tmpfile(), &std::fclose);
    require(terminal >= 0 && file && dup2(fileno(file.get()), 2) == 2, "stderr goes to a file");
    action();
    std::fflush(stderr);
    dup2(terminal, 2);
    close(terminal);
    std::rewind(file.get());
    std::string text;
    for (int c; (c = std::fgetc(file.get())) != EOF;) text += char(c);
    return text;
}
