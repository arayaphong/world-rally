#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 ]]; then
    echo 'Usage: build_native_game.sh PREPARED_GAME_ROOT INSTALL_DIR' >&2
    exit 2
fi
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
source_raw=$1/wrf/START/BG_LOGO.RAW
install_dir=$2
if [[ ! -r "$source_raw" ]]; then
    echo "Missing game resource: $source_raw" >&2
    exit 1
fi
# Keep the DOS installation and the diagnostic probe installation separate.
if [[ -e "$install_dir" && ! -d "$install_dir" ]] ||
   [[ -d "$install_dir" && -n "$(ls -A -- "$install_dir")" &&
      ! -f "$install_dir/modules/opening.so" ]]; then
    echo "Use an empty destination or a previously built native game installation: $install_dir" >&2
    exit 1
fi

mkdir -p -- "$install_dir"
stage=$(mktemp -d -- "$install_dir/.build.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
bash "$repo/scripts/build_runner.sh" "$stage/wrf-runner"
"${CC:-cc}" -std=c11 -D_POSIX_C_SOURCE=200809L -O2 -Wall -Wextra -Wpedantic -fPIC -shared -Wl,-z,defs \
    -I "$repo/runner" -I "$repo/decomp/src/dos" "$repo/modules/opening.c" \
    "$repo/decomp/src/dos/indexed_media.c" -o "$stage/opening.so"
cp -- "$source_raw" "$stage/BG_LOGO.RAW"
install -m 755 -- "$repo/scripts/play_native_game.sh" "$stage/launcher"
mkdir -p -- "$install_dir/modules" "$install_dir/wrf/START"
mv -f -- "$stage/BG_LOGO.RAW" "$install_dir/wrf/START/BG_LOGO.RAW"
mv -f -- "$stage/opening.so" "$install_dir/modules/opening.so"
mv -f -- "$stage/wrf-runner" "$install_dir/wrf-runner"
mv -f -- "$stage/launcher" "$install_dir/play-world-rally.sh"
