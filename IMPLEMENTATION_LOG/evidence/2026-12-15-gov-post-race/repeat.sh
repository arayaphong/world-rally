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
python3 "$here/origins.py" "$out/game" "$out/origins.asm"
cmp "$out/origins.asm" "$here/origins.asm"
python3 "$here/retries.py" "$out/game" "$dosbox" "$out"
for cycles in 62000 60000 57000 55500 48000 64000 52000 59000 41000; do
    if python3 "$here/play.py" "$out/game" "$dosbox" "$out/series$cycles" \
        --series --cycles "$cycles" --timeout 145; then
        break
    fi
done
python3 "$here/pack.py" "$out" "$out/pack"
for file in patch.json series-patch.json; do
    cmp "$here/recorded/$file" "$out/pack/recorded/$file"
done
python3 "$here/verify.py" --fresh "$out/pack"
python3 "$here/compare.py" "$out/pack" "$out/pack/diagnostics"
