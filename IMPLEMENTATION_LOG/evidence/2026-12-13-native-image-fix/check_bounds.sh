#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
flags=(-O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined -fno-sanitize-recover=all)
for src in front_font road_physics; do
    cc "${flags[@]}" -c "$repo/modules/$src.c" -o "$scratch/$src.o"
done
c++ -std=c++17 "${flags[@]}" -I"$repo/modules" -I"$repo/runner" "$here/course_sweep.cpp" \
    "$repo"/modules/road*.cpp "$scratch"/*.o -o "$scratch/course_sweep"
"$scratch/course_sweep" "$1"
