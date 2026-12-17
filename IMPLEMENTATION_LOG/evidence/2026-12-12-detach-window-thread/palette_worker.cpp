#include "frontend.h"

#include <algorithm>
#include <iostream>
#include <string>

int main()
{
    try {
        RealMode machine;
        VideoBios video;
        video.mode = 0x13;
        video.palette[3] = 63; // Index 1 is red.
        video.palette[8] = 63; // Index 2 is blue.
        auto pixels = machine.memory.begin() + 0xa0000;
        std::fill_n(pixels, screen_width * screen_height, 1);

        Frontend frontend(true, true);
        frontend.scene_ready("palette_fixture");
        frontend.publish_frame(machine, video);

        std::string command;
        if (!std::getline(std::cin, command) || command != "palette") {
            return 1;
        }
        video.palette[3] = 0;
        video.palette[4] = 63; // Change index 1 to green.
        std::fill_n(pixels, screen_width * screen_height, 2);
        frontend.refresh(machine, video, false, true);

        if (!std::getline(std::cin, command) || command != "publish") {
            return 1;
        }
        frontend.publish_frame(machine, video);
        for (;;) {
            frontend.refresh(machine, video, true, true);
        }
    } catch (const Frontend::Closed&) {
        std::cout << "worker_closed=1" << std::endl;
        return 0;
    }
}
