#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 ]]; then
    echo 'Usage: build_native_runtime.sh INSTALL_DIR' >&2
    exit 2
fi
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
install_dir=$1
mkdir -p -- "$install_dir/modules" "$install_dir/resources"
bash "$repo/scripts/build_native_host.sh" "$install_dir/rally"
"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Wpedantic -fPIC -shared -Wl,-z,defs \
    -I "$repo/src/native/abi" "$repo/src/native/tests/probe.c" -o "$install_dir/modules/probe.so"
printf 'WRF1\n' > "$install_dir/resources/probe.txt"
