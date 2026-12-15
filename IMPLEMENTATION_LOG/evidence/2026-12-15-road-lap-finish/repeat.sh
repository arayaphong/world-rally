#!/usr/bin/env bash
# Run from the project root. Only the second, optional step takes several minutes.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
out=$(realpath -m -- "$1")
dosbox=$PWD/game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox
archive=$PWD/game/World_Rally_Fever_-_Born_on_the_Road_1996.zip
export PYTHONDONTWRITEBYTECODE=1
mkdir "$out"
printf '%s  %s\n' \
    8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374 "$archive" \
    95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24 "$dosbox" | sha256sum -c -
python3 "$here/../2026-12-15-road-contact-matrix/prepare_dos.py" "$archive" "$out/game"
python3 "$here/origins.py" "$out/game" "$out/origin"
python3 "$here/rebuild.py" "$out/game"
for file in ROAD RALLY HISORT GOV; do
    cmp "$here/origin/$file.asm" "$out/origin/$file.asm"
done
python3 "$here/edges.py" "$out/game" "$dosbox" "$out/edges"
for kind in lap writer; do
    cmp "$here/fixtures/$kind/cases.csv" "$out/edges/fixtures/$kind/cases.csv"
done
for mode in 2 4 6; do
    # Retain each failed DOSBox launch in its own directory for diagnosis.
    ok=0
    for cycles in 41000 45500 38500; do
        run="$out/test$mode-$cycles"
        if python3 "$here/run.py" "$out/game" "$dosbox" "$run" --screen --cycles "$cycles" --prepared "$mode" --timeout 100; then
            ok=1
            break
        fi
    done
    test "$ok" = 1
    cmp "$here/recorded/test$mode/patch.json" "$run/recorded/patch.json"
    python3 "$here/check.py" --fresh "$run"
done
if [[ $# -gt 1 && $2 == --grid ]]; then
    python3 "$here/run.py" "$out/game" "$dosbox" "$out/grid" --screen --windows --cycles 22500 --timeout 660
    python3 "$here/check.py" --fresh "$out/grid"
fi
