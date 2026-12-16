#!/usr/bin/env bash
set -euo pipefail
exe=$1/WorldRal/ROAD.EXE
printf '3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a  %s\n' "$exe" | sha256sum -c - >&2
le=$(mktemp)
trap 'rm -f -- "$le"' EXIT
dd if="$exe" of="$le" bs=1 skip=$((0xde00)) status=none
for range in '0x23879 0x23a5b' '0x23a94 0x23aeb'; do
    read -r start end <<< "$range"
    objdump -b binary -m i386 -D -Mintel --start-address="$start" --stop-address="$end" "$le" |
        sed -n '/^[ ]*[0-9a-f]\+:/p' | sed 's/[[:space:]]*$//'
done
