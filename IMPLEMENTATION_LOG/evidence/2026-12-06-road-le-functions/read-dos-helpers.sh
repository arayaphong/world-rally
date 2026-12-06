#!/usr/bin/env bash
set -euo pipefail

road=$1
expected=3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a
actual=$(sha256sum < "$road")
if [[ ${actual%% *} != "$expected" ]]; then
    echo "Expected the prepared WAV build of ROAD.EXE" >&2
    exit 1
fi

# Split the inline DOS error strings away from the code ranges.
for range in 0xdfba:0xe020 0xe03a:0xe054 0xe054:0xe095 0xe095:0xe0a7 0x311bb:0x311e8; do
    objdump -D -b binary -m i386 -Mintel \
        --start-address="${range%:*}" --stop-address="${range#*:}" "$road" |
        sed 's/[[:blank:]]*$//'
done
xxd -g1 -l16 -s 0x30d3d "$road"
