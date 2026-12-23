#!/usr/bin/env bash
# Install the pinned Emscripten SDK and Highway sources under build/.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
emsdk_version=7.0.5
highway_version=1.0.7
sdk=${EMSDK_DIR:-$root/build/emsdk}
highway=$root/build/highway
if [[ ! -f $sdk/.wrf-$emsdk_version ]]; then
    [[ -d $sdk ]] || git -c advice.detachedHead=false clone -q --depth 1 -b "$emsdk_version" https://github.com/emscripten-core/emsdk.git "$sdk"
    "$sdk/emsdk" install "$emsdk_version"
    "$sdk/emsdk" activate "$emsdk_version"
    touch "$sdk/.wrf-$emsdk_version"
fi
[[ -d $highway ]] || git -c advice.detachedHead=false clone -q --depth 1 -b "$highway_version" https://github.com/google/highway.git "$highway"
