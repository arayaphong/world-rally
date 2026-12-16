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
python3 "$here/origins.py" "$out/game" "$out/intro.asm"
cmp "$out/intro.asm" "$here/intro.asm"
python3 "$here/profiles.py" "$out" "$dosbox" --jobs 5
cmp "$out/writes/patch.json" "$here/save-patch.json"
python3 "$here/restart.py" "$out" "$dosbox" --jobs 7
cmp "$out/reads/patch.json" "$here/menu-patch.json"
python3 "$here/persist.py" "$out" "$dosbox"
cmp "$out/seq-build/keys.json" "$here/key-patch.json"
python3 "$here/file_events.py" "$out" "$dosbox" --jobs 6
python3 "$here/verify.py" --fresh "$out"
mkdir "$out/replay"
python3 "$here/../2026-12-15-road-contact-matrix/prepare_dos.py" "$archive" "$out/replay/game"
python3 "$here/persist.py" "$out/replay" "$dosbox"
python3 "$here/recheck.py" --fresh "$out/replay"
