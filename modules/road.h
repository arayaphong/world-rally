#pragma once
#include "module_abi.h"
#include <array>
#include <cstdint>
#include <vector>

namespace scotland {
constexpr int width = 320, height = 200, section = 64, cars = 8;

struct Image {
    unsigned w{}, h{};
    std::vector<uint8_t> pixels;
};
struct Segment {
    unsigned group;
    int elevation;
    std::array<unsigned, 3> surface;
    int heading;
};
struct Object {
    unsigned id;
    int x, y, z;
};
struct Course {
    std::vector<Segment> rows;
    std::vector<std::vector<Object>> groups;
    std::vector<uint8_t> minimap_positions;
    Image ground, sky, skyline;
    std::vector<Image> body, objects, textures;
    std::array<std::vector<Image>, cars> driver;
    std::array<uint8_t, 768> palette{};
    std::array<uint8_t, 6> bindings{};
    uint8_t music_volume{};
    bool effects_enabled{};
    std::vector<uint8_t> font8, lap_digits, speed_digits, icons, font16, outline;
    void load(const wrf_host_v1 &host);
    int length() const { return (int)rows.size() * section; }
    const Segment& segment_at(int index) const;
    double elevation_at(double position) const;
    double heading_at(double position) const;
};
struct Car {
    int id{}, lap{};
    double progress{}, lateral{}, steer{};
    uint32_t speed{}, lap_start{}, best_lap{};
};
struct Race {
    Course course;
    std::array<Car, cars> field{};
    int player{}, ticks{}, countdown{210}, limit{4}, rank{8}, credits{1};
    bool paused{}, quit_selected{}, finished{};
    std::array<uint8_t, 256> keys{};
    std::array<uint8_t, width * height> frame{};
    uint32_t input{};
    void step();
    void draw();
};
}
