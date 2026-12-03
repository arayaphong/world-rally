#!/usr/bin/env bash
set -euo pipefail

ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT="${1:-$ROOT/build/wrf-runner}"
mkdir -p -- "$(dirname -- "$OUTPUT")"
"${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Wpedantic \
    "$ROOT/runner/main.cpp" "$ROOT/runner/real_mode.cpp" "$ROOT/runner/dos.cpp" \
    "$ROOT/runner/mz.cpp" "$ROOT/runner/protected_mode.cpp" -lx86emu -o "$OUTPUT"
