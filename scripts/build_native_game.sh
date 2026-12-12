#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 ]]; then
    echo 'Usage: build_native_game.sh PREPARED_GAME_ROOT INSTALL_DIR' >&2
    exit 2
fi
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
assets=$(cd -- "$1" && pwd -P)
install_dir=$(realpath -m -- "$2")
if [[ "$assets" == "$install_dir" || -e "$install_dir" && ! -d "$install_dir" ]] ||
   [[ -d "$install_dir" && -n "$(ls -A -- "$install_dir")" && ! -f "$install_dir/modules/opening.so" ]]; then
    echo "Use an empty destination or an existing native game installation: $install_dir" >&2
    exit 1
fi

mkdir -p -- "$(dirname -- "$install_dir")"
stage=$(mktemp -d -- "$(dirname -- "$install_dir")/.native-build.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
game=$stage/install
mkdir -p -- "$game/modules" "$game/wrf/START"
bash "$repo/scripts/build_native_host.sh" "$game/wrf-runner"
cc_options=(-std=c11 -D_POSIX_C_SOURCE=200809L -O2 -Wall -Wextra -Wpedantic -fPIC -I"$repo/runner"
    -I"$repo/modules" -I"$repo/decomp/src/dos")
shared=(-shared -Wl,-z,defs)
indexed="$repo/decomp/src/dos/indexed_media.c"
"${CC:-cc}" "${cc_options[@]}" "${shared[@]}" "$repo/modules/opening.c" "$indexed" -o "$game/modules/opening.so"
"${CC:-cc}" "${cc_options[@]}" "${shared[@]}" "$repo"/modules/front*.c "$indexed" -lm -o "$game/modules/front.so"
"${CC:-cc}" "${cc_options[@]}" "${shared[@]}" "$repo"/modules/selection*.c "$repo/modules/front_font.c" \
    "$indexed" -lm -o "$game/modules/selection.so"
"${CC:-cc}" "${cc_options[@]}" -c "$repo/modules/front_font.c" -o "$stage/font.o"
"${CC:-cc}" "${cc_options[@]}" -c "$repo/modules/road_physics.c" -o "$stage/physics.o"
"${CXX:-c++}" -std=c++17 -O2 -Wall -Wextra -Wpedantic -fPIC "${shared[@]}" \
    -I"$repo/runner" -I"$repo/modules" "$repo"/modules/road*.cpp "$stage/font.o" "$stage/physics.o" \
    -lm -o "$game/modules/road.so"
for component in front selection road; do
    python3 "$repo/scripts/package_$component.py" "$assets" "$game"
done
install -m 755 -- "$repo/scripts/play_native_game.sh" "$game/play-world-rally.sh"
python3 "$repo/scripts/install_native_game.py" "$game" "$install_dir"
