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
    CXX=$(bash "$repo/scripts/find_cxx.sh")
    export CXX
    mkdir -p -- "$game/modules"
    jobs=()
    finish() { for job in "${jobs[@]}"; do wait "$job"; done; jobs=(); }
    includes=(-I"$src/abi" -I"$src/compat" -I"$scenes/common")
    cxx_options=(-std=c++23 -O2 -Wall -Wextra -Wpedantic -fPIC "${includes[@]}")
    shared=(-shared -Wl,-z,defs)
    # Each module takes from this library only the parts that it uses.
    common="$stage/common.a"
    for source in "$scenes"/common/*.cpp "$src/compat/setup_config.cpp"; do
        "$CXX" "${cxx_options[@]}" -DHWY_SHARED_DEFINE -c "$source" -o "$stage/$(basename "$source" .cpp).o" & jobs+=($!)
    done
    finish
    ar crD "$common" "$stage"/*.o
    for scene in front selection road; do
        "$CXX" "${cxx_options[@]}" "${shared[@]}" "$scenes/$scene"/*.cpp "$common" \
            -lpng -lhwy -lm -o "$game/modules/$scene.so" & jobs+=($!)
    done
    bash "$repo/scripts/build_native_host.sh" "$game/rally" & jobs+=($!)
    finish
    python3 -B "$repo/scripts/exception_tables.py" "$game/rally" "$game"/modules/*.so
fi
if [[ $mode != code ]]; then
    for component in front selection road; do
        python3 "$repo/scripts/package_$component.py" "$assets" "$game"
    done
fi
python3 "$repo/scripts/install_native_game.py" "$game" "$install_dir" "$mode"
