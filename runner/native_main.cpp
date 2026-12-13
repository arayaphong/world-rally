#include "module_loader.h"
#include "module_abi.h"

#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string_view>

int main(int argc, char** argv)
{
    try {
        const auto option = argc > 1 ? std::string_view(argv[1]) : std::string_view();
        const auto root = [] { return std::filesystem::canonical("/proc/self/exe").parent_path(); };
        if (argc == 1) {
            run_native_module(root(), "front");
        } else if (argc == 2 && option == "--opening") {
            run_native_module(root(), "opening");
        } else if (argc == 2 && option == "--version") {
            std::cout << "rally 1\n";
        } else if (argc == 4 && option == "--module") {
            run_native_module(argv[2], argv[3]);
        } else if ((argc == 3 || argc == 4) && option == "--scotland") {
            wrf_state_v1 state{};
            std::ifstream input(argv[argc - 1], std::ios::binary);
            if (!input.read(reinterpret_cast<char*>(state.bytes), sizeof(state.bytes)) ||
                input.peek() != std::ifstream::traits_type::eof()) {
                throw std::runtime_error("expected a 219-byte Scotland handoff file");
            }
            run_native_module(argc == 3 ? root() : std::filesystem::path(argv[2]), "road", &state);
        } else {
            std::cerr << "Usage: rally [--opening | --scotland STATE_FILE | --version]\n"
                      << "       rally --module INSTALL_ROOT MODULE_NAME\n";
            return 2;
        }
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
