#!/usr/bin/env bash
# Print the C++ compiler for the native build: CXX if it is set, else c++, else the one of setup_gcc.sh.
# The code needs C++23 with std::mdspan, which g++ has since version 16.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
candidates=(c++ "$root/build/gcc16/g++")
[[ -z ${CXX:-} ]] || candidates=("$CXX")
for cxx in "${candidates[@]}"; do
    if "$cxx" -std=c++23 -fsyntax-only -include mdspan -x c++ /dev/null 2>/dev/null; then
        printf '%s\n' "$cxx"
        exit
    fi
done
found=$("${CXX:-c++}" --version 2>/dev/null | head -1 || true)
echo "This game needs g++ 16 or newer, but ${CXX:-c++} is ${found:-missing}." >&2
echo 'Set CXX to a newer compiler, or run scripts/setup_gcc.sh to install one under build/.' >&2
exit 1
