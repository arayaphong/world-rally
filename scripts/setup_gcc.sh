#!/usr/bin/env bash
# Install a pinned g++ 16 under build/gcc16 for a system whose own g++ is older. Needs x86-64 Linux.
# It uses the headers and libraries of the system, and scripts/find_cxx.sh finds it by itself.
# Programs built with it load libstdc++ from build/gcc16, so keep that folder.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
gcc=$root/build/gcc16
if [[ ! -x $gcc/g++ ]]; then
    mkdir -p "$root/build"
    stage=$(mktemp -d -- "$root/build/.gcc-setup.XXXXXX")
    trap 'rm -rf -- "$stage"' EXIT
    curl -fsSL --retry 4 --retry-all-errors -o "$stage/micromamba.tar.bz2" \
        https://conda.anaconda.org/conda-forge/linux-64/micromamba-2.10.0-0.tar.bz2
    echo "9a97976244929bbae28fb1fae504e74a3e7e6d1932870e3a03321f01b7fbd07b  $stage/micromamba.tar.bz2" | sha256sum --check --quiet -
    tar -xjf "$stage/micromamba.tar.bz2" -C "$stage" bin/micromamba
    rm -rf -- "$gcc" # what an interrupted run left behind
    MAMBA_ROOT_PREFIX=$stage/root "$stage/bin/micromamba" create --no-rc -qy -p "$gcc" --file "$root/scripts/gcc16.lock"
    multiarch=$(gcc -print-multiarch 2>/dev/null || echo x86_64-linux-gnu)
    cat > "$stage/g++" <<WRAPPER
#!/bin/sh
exec "$gcc/bin/x86_64-conda-linux-gnu-g++" --sysroot=/ -B/usr/lib/$multiarch \\
    -idirafter /usr/include/$multiarch -idirafter /usr/include -L/usr/lib/$multiarch -Wl,-rpath,"$gcc/lib" "\$@"
WRAPPER
    chmod +x "$stage/g++"
    mv "$stage/g++" "$gcc/g++" # last, so that it marks a complete installation
fi
"$gcc/g++" --version | head -1
