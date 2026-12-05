#!/usr/bin/env bash
set -euo pipefail

BUILD_DIR="${1:-/tmp/jemalloc}"

mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

if [ ! -d jemalloc ]; then
    echo "Cloning jemalloc"
    git clone --depth 1 https://github.com/jemalloc/jemalloc.git
fi

cd jemalloc

echo "Running autogen"
./autogen.sh --enable-prof

echo "Building jemalloc"
make -j"$(nproc)"
make install_bin install_lib_shared
strip --strip-unneeded /usr/local/lib/libjemalloc.so*

echo "jemalloc installed"
