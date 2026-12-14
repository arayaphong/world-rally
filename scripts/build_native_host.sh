#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
src=$root/src
"${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Wpedantic -pthread \
    -I"$src/abi" -I"$src/shared" \
    "$src/host/native_main.cpp" "$src/host/module_loader.cpp" "$src/host/module_services.cpp" \
    "$src/host/native_mixer.cpp" "$src/host/native_frontend.cpp" "$src/shared/audio_output.cpp" \
    -lX11 -lasound -ldl -o "${1:?specify output executable}"
