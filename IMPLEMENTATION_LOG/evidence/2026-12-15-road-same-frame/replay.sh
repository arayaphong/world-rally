#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
game=${1:?provide a prepared game directory}
dosbox=${2:?provide the DOSBox executable}
out=${3:?provide an unused output directory}
mkdir "$out"
timeout 100s python3 -B "$here/repeat.py" "$game" "$dosbox" "$out/isolated"
timeout 130s python3 -B "$here/grid_repeat.py" "$game" "$dosbox" "$out/timing"
timeout 70s bash "$here/verify.sh" "$out/audit" --repeat "$out/isolated" --clock "$out/timing/results"
