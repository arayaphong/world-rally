#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 ]]; then
    echo 'Usage: build_native_game.sh PREPARED_GAME_ROOT INSTALL_DIR' >&2
    exit 2
fi
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
src=$repo/src
scenes=$src/scenes
assets=$(cd -- "$1" && pwd -P)
install_dir=$(realpath -m -- "$2")
if [[ "$assets" == "$install_dir" || -e "$install_dir" && ! -d "$install_dir" ]] ||
   [[ -d "$install_dir" && -n "$(ls -A -- "$install_dir")" && ! -f "$install_dir/modules/front.so" ]]; then
    echo "Use an empty destination or an existing native game installation: $install_dir" >&2
    exit 1
fi

mkdir -p -- "$(dirname -- "$install_dir")"
stage=$(mktemp -d -- "$(dirname -- "$install_dir")/.native-build.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
game=$stage/install
mkdir -p -- "$game/modules" "$game/assets/START"
bash "$repo/scripts/build_native_host.sh" "$game/rally"
includes=(-I"$src/abi" -I"$src/compat" -I"$scenes/common")
cc_options=(-std=c11 -D_POSIX_C_SOURCE=200809L -O2 -Wall -Wextra -Wpedantic -fPIC "${includes[@]}")
shared=(-shared -Wl,-z,defs)
font="$scenes/common/front_font.c"
png="$stage/indexed_png.o"
front="$scenes/front"
road="$scenes/road"
"${CC:-cc}" "${cc_options[@]}" -c "$scenes/common/indexed_png.c" -o "$png"
"${CC:-cc}" "${cc_options[@]}" "${shared[@]}" "$front/front.c" "$front/front_bigi.c" "$font" \
    "$front/front_scores.c" "$front/front_setup.c" "$png" -lpng -lm -o "$game/modules/front.so"
"${CC:-cc}" "${cc_options[@]}" "${shared[@]}" "$scenes/selection/selection.c" "$font" \
    "$png" -lpng -lm -o "$game/modules/selection.so"
"${CC:-cc}" "${cc_options[@]}" -c "$font" -o "$stage/font.o"
"${CC:-cc}" "${cc_options[@]}" -c "$road/road_physics.c" -o "$stage/physics.o"
"${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Wpedantic -fPIC "${shared[@]}" \
    "${includes[@]}" "$road"/road*.cpp "$stage/font.o" "$stage/physics.o" "$png" \
    -lpng -lm -o "$game/modules/road.so"
for component in front selection road; do
    python3 "$repo/scripts/package_$component.py" "$assets" "$game"
done
python3 "$repo/scripts/install_native_game.py" "$game" "$install_dir"
