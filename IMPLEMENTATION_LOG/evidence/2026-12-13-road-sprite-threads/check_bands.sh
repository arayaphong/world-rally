#!/usr/bin/env bash
set -eu
evidence=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd -- "$evidence/../../.." && pwd)
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
"${CXX:-c++}" -std=c++17 -O1 -g -pthread -fno-omit-frame-pointer -fsanitize="${SANITIZERS:-address,undefined}" \
    -I "$repo/runner" "$evidence/check_bands.cpp" \
    "$repo"/runner/{real_mode,dos,mz,frontend,audio_output}.cpp -lx86emu -lX11 -lasound -o "$out/check-bands"
"$out/check-bands"
