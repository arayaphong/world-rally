#!/usr/bin/env bash
set -euo pipefail

ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT="${1:-$ROOT/build/rally}"
mkdir -p -- "$(dirname -- "$OUTPUT")"
"${CXX:-c++}" -std=c++17 -O2 -march=x86-64 -mtune=generic -Wall -Wextra -Wpedantic -pthread \
    -I"$ROOT/shared" \
    "$ROOT/runner/main.cpp" "$ROOT/runner/real_mode.cpp" "$ROOT/runner/dos.cpp" \
    "$ROOT/runner/mz.cpp" "$ROOT/runner/protected_mode.cpp" "$ROOT/runner/frontend.cpp" \
    "$ROOT/shared/audio_output.cpp" -static-libstdc++ -static-libgcc \
    '-Wl,-rpath,$ORIGIN/lib' -lx86emu -lX11 -lasound -o "$OUTPUT"
