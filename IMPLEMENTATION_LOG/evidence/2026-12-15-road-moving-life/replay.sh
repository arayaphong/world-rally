#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
game=$1
dosbox=$2
out=$3
mkdir "$out"
timeout 120s python3 -B "$here/replay.py" "$game" "$dosbox" "$out/repeat"
timeout 100s bash "$here/verify.sh" "$out/check" --repeat "$out/repeat/archive"
