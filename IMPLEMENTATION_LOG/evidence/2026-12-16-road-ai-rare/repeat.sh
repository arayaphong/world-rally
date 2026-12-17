#!/usr/bin/env bash
# Run from repository root with a new scratch directory.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
out=$(realpath -m -- "${1:?new output directory}")
mkdir "$out"
export PYTHONDONTWRITEBYTECODE=1
dosbox=$PWD/game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
archive=$PWD/game/World_Rally_Fever_-_Born_on_the_Road_1996.zip
printf '%s  %s\n' \
    8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374 "$archive" \
    95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24 "$dosbox" | sha256sum -c -
python3 "$here/../2026-12-15-road-contact-matrix/prepare_dos.py" "$archive" "$out/game"
python3 "$here/pool_runs.py" "$out/game" "$dosbox" "$out/dispatch"
python3 "$here/queue_runs.py" "$out/game" "$dosbox" "$out/live"
mapfile -t routes < <(tail -n +2 "$here/grids.csv" | cut -d, -f1)
python3 "$here/grid_runs.py" "$out/game" "$dosbox" "$out/races" --routes "${routes[@]}"
mkdir "$out/results"
mv "$out/dispatch/pool" "$out/live/recorded" "$out/races/grids" "$out/results/"
python3 "$here/validate.py" --fresh "$out/results"
