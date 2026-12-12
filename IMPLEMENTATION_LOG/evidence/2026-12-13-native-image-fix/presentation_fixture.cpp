#include "road.h"
#include <cstdlib>
#include <fstream>
#include <iostream>

// Feed archived pre-presentation pixels directly into the production sampler.
int main(int argc, char** argv)
{
    if (argc != 4) return 2;
    scotland::Course course;
    course.graphics_mode = std::stoi(argv[1]);
    const int angle = std::stoi(argv[2]);
    std::ifstream table(argv[3], std::ios::binary);
    for (auto& value : course.view_sine) {
        unsigned char raw[2];
        if (!table.read(reinterpret_cast<char*>(raw), 2)) return 2;
        value = static_cast<int16_t>(raw[0] | (raw[1] << 8));
    }
    scotland::RoadFrame input, output;
    if (!std::cin.read(reinterpret_cast<char*>(input.data()), input.size())) return 2;
    scotland::present_road_view(input, output, course, angle / 2.);
    return std::cout.write(reinterpret_cast<const char*>(output.data()), output.size()) ? 0 : 1;
}
