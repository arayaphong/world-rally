#!/bin/sh
set -eu
GAME_ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
runner="$GAME_ROOT/runtime/rally"
if [ ! -x "$runner" ]; then
    runner="$GAME_ROOT/build/rally"
fi
if [ ! -x "$runner" ]; then
    printf '%s\n' 'rally is missing. Prepare the game again or build the runner from source.' >&2
    exit 127
fi
case "$#" in
    0) set -- --play ;;
    1) if [ "$1" = --version ]; then exec "$runner" "$@"; fi ;;
esac
exec "$runner" "$@" "$GAME_ROOT/WorldRal/RALLY.EXE"
