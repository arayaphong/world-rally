#!/usr/bin/env bash
# From the project root, provide a new output path. Runs only the DOS game.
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
python3 "$here/origins.py" "$out/game" "$out/origin"
for name in ROAD RALLY START; do
    cmp "$here/origin/$name.asm" "$out/origin/$name.asm"
done
if [[ ${2:-} == --all ]]; then
    python3 "$here/observe.py" "$out/game" "$dosbox" "$out/full" --all --timeout 100
    python3 "$here/verify.py" --fresh "$out/full" --all
    exit
fi
python3 "$here/observe.py" "$out/game" "$dosbox" "$out/smoke" --cases continue quit lose queued minus69 minus70 --timeout 100
python3 "$here/verify.py" --fresh "$out/smoke"
