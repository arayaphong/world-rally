#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
out=${1:?provide a new output directory}
shift
mkdir "$out"
python3 -B "$here/audit.py" "$out/catalog" "$@"
diff -ru "$here/catalog" "$out/catalog"
