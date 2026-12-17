#!/usr/bin/env bash
# Optional arguments are a prepared DOS WAV game and a fresh capture root.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
export PYTHONDONTWRITEBYTECODE=1 OPENBLAS_NUM_THREADS=1
py=python3
if ! "$py" -c 'import numpy, PIL' 2>/dev/null; then
    py="$HOME/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3"
fi
if [[ $# == 0 ]]; then
    scratch=$(mktemp -d)
    trap 'rm -rf -- "$scratch"' EXIT
    python3 "$here/../2026-12-15-road-contact-matrix/prepare_dos.py" \
        "$PWD/game/World_Rally_Fever_-_Born_on_the_Road_1996.zip" "$scratch/game"
    set -- "$scratch/game"
fi
"$py" "$here/verify_audio.py" "$@"
