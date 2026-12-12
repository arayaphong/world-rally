#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
case "$#" in
    0) exec "$root/wrf-runner" --module "$root" front ;;
    1) if [ "$1" = --opening ]; then exec "$root/wrf-runner" --module "$root" opening; fi ;;
    2) if [ "$1" = --scotland ]; then exec "$root/wrf-runner" --scotland "$root" "$2"; fi ;;
esac
echo "Usage: $0 [--opening | --scotland STATE_FILE]" >&2
exit 2
