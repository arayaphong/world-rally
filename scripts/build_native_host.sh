#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
"${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Wpedantic -pthread \
    "$root/runner/native_main.cpp" "$root/runner/module_loader.cpp" "$root/runner/module_services.cpp" \
    "$root/runner/native_mixer.cpp" "$root/runner/native_frontend.cpp" "$root/runner/audio_output.cpp" \
    -lX11 -lasound -ldl -o "${1:?specify output executable}"
