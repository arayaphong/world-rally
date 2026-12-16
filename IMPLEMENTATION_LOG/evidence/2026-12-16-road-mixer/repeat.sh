#!/usr/bin/env bash
# From repository root. Pick a new directory for each attempt.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
out=$(realpath -m -- "$1")
export PYTHONDONTWRITEBYTECODE=1
dosbox=$PWD/game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
archive=$PWD/game/World_Rally_Fever_-_Born_on_the_Road_1996.zip
mkdir "$out"
printf '%s  %s\n' \
    8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374 "$archive" \
    95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24 "$dosbox" | sha256sum -c -
python3 "$here/../2026-12-15-road-contact-matrix/prepare_dos.py" "$archive" "$out/game"
python3 "$here/road_history.py" "$out/game" "$out"
cmp "$out/ROAD.asm" "$here/ROAD.asm"
cmp "$out/comparison.csv" "$here/comparison.csv"
python3 "$here/road.py" "$out" "$dosbox" nested-6 live-32000 quiet-22500 edge-1 reset-1 single-6 guard-6
python3 "$here/road.py" "$out" "$dosbox" live-22500 live-19500 live-24000 live-27000 nested-4 edge-2 reset-2 wait-6
python3 "$here/validate.py" "$out"
