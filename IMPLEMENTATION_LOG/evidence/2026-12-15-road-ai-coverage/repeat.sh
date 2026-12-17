#!/usr/bin/env bash
# Run from the repository root. The output must be a new directory.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
out=$(realpath -m -- "${1:?supply a new output directory}")
dosbox=$PWD/game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
archive=$PWD/game/World_Rally_Fever_-_Born_on_the_Road_1996.zip
export PYTHONDONTWRITEBYTECODE=1
mkdir "$out"
python3 "$here/../2026-12-15-road-contact-matrix/prepare_dos.py" "$archive" "$out/game"
python3 "$here/origins.py" "$out/game" "$out/origin"
cmp "$here/origin/tables.json" "$out/origin/tables.json"
python3 "$here/queue_cases.py" "$out/game" "$dosbox" "$out/check" --jobs 4
for file in "$here"/matrix/??/OPPTEST.OUT.gz; do
    cmp <(gzip -dc "$file") <(gzip -dc "$out/check/matrix/${file#*"/matrix/"}")
done
python3 "$here/replay.py" "$out/game" "$dosbox" "$out/clocked" --sync-ai --cycles 60000 --courses 03 11-queue 21
