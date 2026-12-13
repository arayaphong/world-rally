#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
native=$root/src/native
"${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Wpedantic -pthread \
    -I"$native/abi" -I"$native/compat" -I"$root/src/shared" \
    "$native/host/native_main.cpp" "$native/host/module_loader.cpp" "$native/host/module_services.cpp" \
    "$native/host/native_mixer.cpp" "$native/host/native_frontend.cpp" "$root/src/shared/audio_output.cpp" \
    -lX11 -lasound -ldl -o "${1:?specify output executable}"
