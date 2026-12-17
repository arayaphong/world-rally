#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 ]]; then
    echo "Usage: bash replay.sh path/to/candidate/WorldRal/ROAD.EXE new-output-directory" >&2
    exit 2
fi

evidence=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
road=$(realpath -- "$1")
output=$(realpath -m -- "$2")
mkdir -- "$output"
mkdir "$output/src"
if [[ -n ${BASE_SOURCE:-} ]]; then
    mkdir "$output/src/scripts"
    cp -a "$BASE_SOURCE/runner" "$output/src/runner"
    cp "$BASE_SOURCE/scripts/build_runner.sh" "$output/src/scripts"
else
    git -C "$evidence" archive b147d0e2 runner scripts/build_runner.sh | tar -x -C "$output/src"
fi
gzip -dc "$evidence/headless-harness.patch.gz" | patch --fuzz=0 -d "$output/src" -p1
bash "$output/src/scripts/build_runner.sh" "$output/inspect-road"
"${CXX:-c++}" -std=c++17 -O2 "$evidence/compare_direct.cpp" -lx86emu -o "$output/compare-direct"
"$output/compare-direct"
cd "$output"
core=${CPU_CORE:-4}
for tag in count-1 normal-d1 delegate-1 delegate-2 normal-d2 normal-d3 delegate-3 delegate-4 normal-d4 normal-4 fetch-1 fast-4 fast-5 fetch-2 normal-5 normal-6 fetch-3 fast-6; do
    mode=()
    case "${tag%-*}" in
        count) mode=(RAM_COUNT=1);;
        delegate) mode=(RAM_DELEGATE=1);;
        fetch) mode=(RAM_FETCH=1);;
        fast) mode=(RAM_FAST=1);;
    esac
    env -u DISPLAY -u TEST_SLOW -u RAM_COUNT -u RAM_DELEGATE -u RAM_FETCH -u RAM_FAST "${mode[@]}" \
        taskset -c "$core" ./inspect-road --inspect-boink "$road" "$evidence/../scotland-handoff.bin" > "$tag.log" 2>&1
    rg '^ram_measure' "$tag.log"
done
