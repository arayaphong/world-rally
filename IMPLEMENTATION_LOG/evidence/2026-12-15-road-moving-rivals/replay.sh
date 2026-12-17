#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
game=$1
dosbox=$2
out=$3
mkdir "$out"
for task in rebuild moving overlap rivals chain; do
    timeout 120s python3 -B "$here/$task.py" "$game" "$dosbox" "$out/$task"
done
timeout 120s bash "$here/verify.sh" "$out/check" --moving "$out/moving/batches" \
    --overlap "$out/overlap/batches" --rivals "$out/rivals/batches" --chain "$out/chain"
