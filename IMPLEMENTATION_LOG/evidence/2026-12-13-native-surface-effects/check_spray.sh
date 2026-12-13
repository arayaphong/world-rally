#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
native=$repo/src/native
road=$native/scenes/road
common=$native/scenes/common
flags=(-O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined -fno-sanitize-recover=all)
cc "${flags[@]}" -c "$common/front_font.c" -o "$scratch/front_font.o"
cc "${flags[@]}" -I"$native/abi" -c "$road/road_physics.c" -o "$scratch/road_physics.o"
c++ -std=c++17 "${flags[@]}" -no-pie -I"$road" -I"$common" -I"$native/abi" -I"$native/compat" \
    "$here/check_spray.cpp" "$road"/road*.cpp "$scratch"/*.o -o "$scratch/check_spray"
timeout 30 "$scratch/check_spray" "$1" "$2"
