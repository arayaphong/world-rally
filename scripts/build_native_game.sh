#!/usr/bin/env bash
set -euo pipefail

mode=all
if [[ ${1:-} == --assets-only ]]; then
    mode=assets
    shift
elif [[ ${1:-} == --code-only ]]; then
    mode=code
fi
if [[ $# != 2 ]]; then
    echo 'Usage: build_native_game.sh [--assets-only] PREPARED_GAME_ROOT INSTALL_DIR' >&2
    echo '       build_native_game.sh --code-only INSTALL_DIR' >&2
    exit 2
fi
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
src=$repo/src
scenes=$src/scenes
assets=
if [[ $mode != code ]]; then
    assets=$(cd -- "$1" && pwd -P)
fi
install_dir=$(realpath -m -- "$2")
if [[ "$assets" == "$install_dir" || -e "$install_dir" && ! -d "$install_dir" ]] ||
   [[ -d "$install_dir" && -n "$(ls -A -- "$install_dir")" && ! -f "$install_dir/modules/front.so" ]]; then
    echo "Use an empty destination or an existing native game installation: $install_dir" >&2
    exit 1
fi

if [[ $mode != all && ! -f "$install_dir/manifest.json" ]]; then
    echo "A partial build requires an existing native installation: $install_dir" >&2
    exit 1
fi

mkdir -p -- "$(dirname -- "$install_dir")"
stage=$(mktemp -d -- "$(dirname -- "$install_dir")/.native-build.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
game=$stage/install
if [[ $mode != assets ]]; then
    mkdir -p -- "$game/modules"
    bash "$repo/scripts/build_native_host.sh" "$game/rally"
    includes=(-I"$src/abi" -I"$src/compat" -I"$scenes/common")
    cc_options=(-std=c11 -D_POSIX_C_SOURCE=200809L -O2 -Wall -Wextra -Wpedantic -fPIC "${includes[@]}")
    cxx_options=(-std=c++17 -O2 -Wall -Wextra -Wpedantic -fPIC "${includes[@]}")
    shared=(-shared -Wl,-z,defs)
    font="$stage/font.o"
    png="$stage/indexed_png.o"
    simd="$stage/simd_blit.o"
    setup="$stage/setup_config.o"
    front="$scenes/front"
    road="$scenes/road"
    "${CC:-cc}" "${cc_options[@]}" -c "$src/compat/setup_config.c" -o "$setup"
    "${CC:-cc}" "${cc_options[@]}" -c "$scenes/common/indexed_png.c" -o "$png"
    "${CC:-cc}" "${cc_options[@]}" -c "$scenes/common/front_font.c" -o "$font"
    "${CXX:-c++}" "${cxx_options[@]}" -DHWY_SHARED_DEFINE -c "$scenes/common/simd_blit.cpp" -o "$simd"
    front_objs=()
    for src_file in "$front/front.c" "$front/front_bigi.c" "$front/front_credits.c" "$front/front_scores.c" "$front/front_setup.c"; do
        obj="$stage/$(basename "$src_file" .c).o"
        "${CC:-cc}" "${cc_options[@]}" -c "$src_file" -o "$obj"
        front_objs+=("$obj")
    done
    "${CXX:-c++}" "${cxx_options[@]}" "${shared[@]}" "${front_objs[@]}" "$font" "$png" "$simd" \
        "$setup" -lpng -lhwy -lm -o "$game/modules/front.so"
    "${CC:-cc}" "${cc_options[@]}" -c "$scenes/selection/selection.c" -o "$stage/selection.o"
    "${CC:-cc}" "${cc_options[@]}" -c "$scenes/selection/post_race.c" -o "$stage/post_race.o"
    "${CC:-cc}" "${cc_options[@]}" -c "$scenes/selection/profile.c" -o "$stage/profile.o"
    "${CXX:-c++}" "${cxx_options[@]}" "${shared[@]}" "$stage/selection.o" "$stage/post_race.o" "$stage/profile.o" "$font" "$png" "$simd" \
        "$setup" -lpng -lhwy -lm -o "$game/modules/selection.so"
    "${CC:-cc}" "${cc_options[@]}" -c "$road/road_physics.c" -o "$stage/physics.o"
    "${CXX:-c++}" "${cxx_options[@]}" "${shared[@]}" \
        "$road"/road*.cpp "$font" "$stage/physics.o" "$png" "$simd" \
        "$setup" -lpng -lhwy -lm -o "$game/modules/road.so"
fi
if [[ $mode != code ]]; then
    for component in front selection road; do
        python3 "$repo/scripts/package_$component.py" "$assets" "$game"
    done
fi
python3 "$repo/scripts/install_native_game.py" "$game" "$install_dir" "$mode"
