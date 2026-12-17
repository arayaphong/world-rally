#include "module_loader.h"

#include <filesystem>
#include <iostream>
#include <string_view>

int main(int argc, char** argv)
{
    try {
        const auto option = argc > 1 ? std::string_view(argv[1]) : std::string_view();
        const auto root = [] { return std::filesystem::canonical("/proc/self/exe").parent_path(); };
        if (argc == 1) {
            run_native_module(root(), "front");
        } else if (argc == 2 && option == "--version") {
            std::cout << "rally 1\n";
        } else if (argc == 4 && option == "--module") {
            run_native_module(argv[2], argv[3]);
        } else {
            std::cerr << "Usage: rally [--version]\n"
                      << "       rally --module INSTALL_ROOT MODULE_NAME\n";
            return 2;
        }
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
