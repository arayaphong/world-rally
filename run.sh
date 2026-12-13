#!/bin/sh
set -eu
root="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
game="$root"
if [ ! -f "$game/WorldRal/RALLY.EXE" ] && [ -f "$root/game/WorldRal/RALLY.EXE" ]; then
    game="$root/game"
fi

runner="$game/runtime/rally"
if [ ! -x "$runner" ]; then
    runner="$root/build/rally"
fi
if [ ! -x "$runner" ]; then
    printf '%s\n' 'rally is missing. Prepare the game again or build the runner from source.' >&2
    exit 127
fi
case "$#" in
    0) set -- --play ;;
    1) if [ "$1" = --version ]; then exec "$runner" "$@"; fi ;;
esac
exec "$runner" "$@" "$game/WorldRal/RALLY.EXE"
