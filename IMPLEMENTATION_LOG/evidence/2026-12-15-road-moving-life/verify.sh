#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
out=$1
shift
mkdir "$out"
python3 -B "$here/verify_life.py" "$out/catalog" "$@"
for file in cases contacts drives events; do
    diff -u "$here/catalog/$file.csv" "$out/catalog/$file.csv"
done
gzip -cd "$here/catalog/timeline.csv.gz" > "$out/expected.csv"
gzip -cd "$out/catalog/timeline.csv.gz" | cmp "$out/expected.csv" -
python3 -B "$here/negative.py"
echo "Verified DOS object trajectories"
