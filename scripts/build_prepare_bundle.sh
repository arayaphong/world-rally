#!/usr/bin/env bash
set -euo pipefail
GAME_ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
export PYTHONDONTWRITEBYTECODE=1
export PYTHONPATH="$GAME_ROOT/scripts"
exec python3 "$GAME_ROOT/tools/prepare-world-rally/build_bundle.py" "$GAME_ROOT" "$@"
