#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
game=${1:?prepared DOS game directory}
dosbox=${2:?DOSBox executable}
out=${3:?provide a new output directory}
mkdir "$out"
timeout 100s python3 -B "$here/hunt.py" "$game" "$dosbox" "$out/confirm" --group confirm --jobs 2
timeout 90s python3 -B "$here/isolate.py" "$game" "$dosbox" "$out/isolated"
timeout 60s bash "$here/verify.sh" "$out/audit" --grid "$out/confirm" --isolated "$out/isolated"
