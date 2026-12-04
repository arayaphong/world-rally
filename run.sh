#!/bin/sh
set -eu
GAME_ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
exec "$GAME_ROOT/play-world-rally.sh" "$@"
