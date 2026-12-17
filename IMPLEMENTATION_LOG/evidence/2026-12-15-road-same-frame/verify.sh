#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
out=${1:?provide an unused output directory}
shift
mkdir "$out"
python3 -B "$here/verify.py" "$out/catalog" "$@"
diff -ru "$here/catalog" "$out/catalog"
python3 -B "$here/negative.py"
