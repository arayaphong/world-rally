#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
out=$1
shift
mkdir "$out"
python3 -B "$here/verify_contacts.py" "$out/catalog" "$@"
diff -ru "$here/catalog" "$out/catalog"
python3 -B "$here/negative.py"
echo "Verified DOS moving-object and rival contacts"
