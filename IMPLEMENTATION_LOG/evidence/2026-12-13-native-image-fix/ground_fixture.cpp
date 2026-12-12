// Render from the packaged native assets and the camera of an archived DOSBox fixture.
#include "road_ground.h"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>

namespace fs = std::filesystem;

static int32_t read_asset(void* context, const char* relative, uint64_t offset, uint8_t* data,
                          uint32_t size, uint32_t* read)
{
    std::ifstream f(*static_cast<fs::path*>(context) / relative, std::ios::binary);
    if (!f || !f.seekg(offset)) return -1;
    f.read(reinterpret_cast<char*>(data), size);
    *read = f.gcount();
    return f.bad() ? -1 : 0;
}

int main(int argc, char** argv)
{
    if (argc != 9) return 2;
    fs::path game(argv[1]), out(argv[2]);
    wrf_host_v1 host{};
    host.context = &game;
    host.read_resource = read_asset;
    scotland::Course course;
    course.load(host);
    scotland::RoadGeometry geometry(course, std::stoi(argv[3]), std::stoi(argv[4]), std::stoi(argv[5]),
                                    std::stoi(argv[6]), std::stoi(argv[7]));
    bool textured = std::stoi(argv[8]) != 0;
    std::ofstream metadata(out / "rows.txt"), edges(out / "edges.txt");
    std::array<uint8_t, 320*200> pixels;
    constexpr uint8_t seed[] = {0xc3, 0x3c, 0xa5, 0x5a};
    for (size_t i = 0; i < pixels.size(); ++i) pixels[i] = seed[i % 4];
    for (size_t y = 0; y < geometry.rows.size(); ++y) {
        const auto& row = geometry.rows[y];
        if (row.track)
            metadata << y << ' ' << row.track->surface[0] << ' ' << row.track->surface[1] << ' '
                     << row.track->surface[2] << ' ' << row.texture_y << ' ' << row.width << ' '
                     << row.left << ' ' << row.shade << '\n';
        std::array<float, 320> depths{};
        scotland::paint_ground_row(row, course.ground, textured, pixels.data()+320*y, depths.data());
    }
    for (int z = 0; z <= scotland::RoadGeometry::view_distance; ++z)
        edges << geometry.clip_y(z) << '\n';
    std::ofstream(out / "pixels.bin", std::ios::binary).write(reinterpret_cast<const char*>(pixels.data()), pixels.size());
}
