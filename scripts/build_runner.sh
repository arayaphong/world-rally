#!/usr/bin/env bash
set -euo pipefail

ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT="${1:-$ROOT/build/rally}"
mkdir -p -- "$(dirname -- "$OUTPUT")"
src="$ROOT/src"
"${CXX:-c++}" -std=c++17 -O2 -march=x86-64 -mtune=generic -Wall -Wextra -Wpedantic -pthread \
    -I"$src/shared" \
    "$src/runner/main.cpp" "$src/runner/real_mode.cpp" "$src/runner/dos.cpp" \
    "$src/runner/mz.cpp" "$src/runner/protected_mode.cpp" "$src/runner/frontend.cpp" \
    "$src/shared/audio_output.cpp" -static-libstdc++ -static-libgcc \
    '-Wl,-rpath,$ORIGIN/lib' -lx86emu -lX11 -lasound -o "$OUTPUT"
