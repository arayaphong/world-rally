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
python3 "$here/level32_source.py" "$out/game" "$out"
cmp "$here/reference.json" "$out/reference.json"
cmp "$here/ROAD.asm" "$out/ROAD.asm"
python3 "$here/session.py" "$out" "$dosbox" original nested-340 wait-340 guard-340 plain-340 restore-340 nested-920 wait-920
python3 "$here/session.py" "$out" "$dosbox" select-340 replay-340 select-1000 match-340
python3 "$here/check32.py" "$out"
