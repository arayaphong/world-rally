#include "module_loader.h"
#include "module_abi.h"

#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string_view>

int main(int argc, char** argv)
{
    try {
        if (argc == 4 && std::string_view(argv[1]) == "--module") {
            run_native_module(argv[2], argv[3]);
        } else if (argc == 4 && std::string_view(argv[1]) == "--scotland") {
            wrf_state_v1 state{};
            std::ifstream input(argv[3], std::ios::binary);
            if (!input.read(reinterpret_cast<char*>(state.bytes), sizeof(state.bytes)) ||
                input.peek() != std::ifstream::traits_type::eof()) {
                throw std::runtime_error("expected a 219-byte Scotland handoff file");
            }
            run_native_module(argv[2], "road", &state);
        } else {
            std::cerr << "Usage: wrf-runner --module INSTALL_ROOT MODULE_NAME\n"
                      << "       wrf-runner --scotland INSTALL_ROOT STATE_FILE\n";
            return 2;
        }
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
