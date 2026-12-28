#!/bin/sh
# Rewrites gpu/code.blood after a change to gpu/kernels.blood, gpu/halves.blood, gpu/long.blood or gpu/swift.blood. Needs Clang with the NVPTX target.
# Usage: gpu/make.sh SCRATCH_DIR [--checked]
set -e
: "${1:?usage: gpu/make.sh SCRATCH_DIR [--checked]}"
mkdir -p "$1"; dir=$(cd "$1" && pwd)
cd "$(dirname "$0")/.."
rm -rf "$dir/ir"
blood build nobleed.gpu.roots.main --emit ir --release -o "$dir/ir"
blood build nobleed.gpu.make.main --release -o "$dir/make.exe"
"$dir/make.exe" "$dir/ir" gpu/code.blood $2
