#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    printf 'Usage: bash %s NATIVE_INSTALL [--speed|--inventory]\n' "$0" >&2
    exit 2
fi

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
native=$repo/src/native
road=$native/scenes/road
common=$native/scenes/common
flags=(-O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined -fno-sanitize-recover=all)
cc "${flags[@]}" -c "$common/front_font.c" -o "$scratch/front-font.o"
cc "${flags[@]}" -I"$native/abi" -c "$road/road_physics.c" -o "$scratch/physics.o"
c++ -std=c++17 "${flags[@]}" -no-pie -I"$road" -I"$native/abi" -I"$native/compat" -I"$common" \
    "$here/probe_native_course_contact.cpp" "$road"/road*.cpp "$scratch"/*.o -o "$scratch/probe"
"$scratch/probe" "$@"
