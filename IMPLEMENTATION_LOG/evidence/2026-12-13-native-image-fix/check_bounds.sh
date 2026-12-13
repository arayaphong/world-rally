#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
flags=(-O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined -fno-sanitize-recover=all)
native=$repo/src/native
road=$native/scenes/road
common=$native/scenes/common
cc "${flags[@]}" -c "$common/front_font.c" -o "$scratch/front_font.o"
cc "${flags[@]}" -I"$native/abi" -c "$road/road_physics.c" -o "$scratch/road_physics.o"
c++ -std=c++17 "${flags[@]}" -I"$road" -I"$common" -I"$native/abi" -I"$native/compat" \
    "$here/course_sweep.cpp" "$road"/road*.cpp "$scratch"/*.o -o "$scratch/course_sweep"
"$scratch/course_sweep" "$1"
