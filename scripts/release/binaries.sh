#!/bin/sh -e
# ----------------------------------------------------------------------
# Build the executables of a release for this platform and pack them.
#
# usage: scripts/release/binaries.sh <label> <platform> <out-dir>
#
# Writes <out-dir>/fpp-rust-<label>-<platform>.tar.gz: `fpp` and every
# `fpp-<tool>` of nasa/fpp, `fpp-format`, `fpp-query`, `fpp-diagram`,
# `fpp_lsp_server`, LICENSE and NOTICE, in the directory
# fpp-rust-<label>-<platform>. Each `fpp-<tool>` starts the `fpp` beside it.
#
# On Linux the build runs in the manylinux_2_28 container, so that the
# executables need the C library of the wheels (glibc 2.28) and no newer
# one. Elsewhere it runs on the machine.
# ----------------------------------------------------------------------
set -u
label=${1:?usage: $0 <label> <platform> <out-dir>}
platform=${2:?usage: $0 <label> <platform> <out-dir>}
out=${3:?usage: $0 <label> <platform> <out-dir>}
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"

# The version that the tools report: that of the fprime-fpp package
FPP_VERSION=$(scripts/fprime/wheel-version.sh)
export FPP_VERSION
target_dir=target/release-binaries
# As in the fprime-fpp wheel, `fpp` holds the tools and each `fpp-<tool>`
# is its launcher (the feature multicall): they must stay in one directory.
build="cargo build --release --locked --features fpp/multicall -p fpp -p fpp_format -p fpp_query -p fpp_diagram -p fpp_lsp_server"

if test "$(uname -s)" = Linux
then
  toolchain=$(rustc --version | cut -d' ' -f2)
  docker run --rm -v "$root:/io" -w /io \
    -e FPP_VERSION -e CARGO_TARGET_DIR="$target_dir" -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
    "quay.io/pypa/manylinux_2_28_$(uname -m)" sh -ec "
      curl --proto '=https' --tlsv1.2 -sSf --retry 5 https://sh.rustup.rs |
        sh -s -- -y --profile minimal --default-toolchain $toolchain > /dev/null
      . \"\$HOME/.cargo/env\"
      status=0
      $build || status=\$?
      chown -R \"\$HOST_UID:\$HOST_GID\" $target_dir
      exit \$status"
else
  CARGO_TARGET_DIR=$target_dir $build
fi

name=fpp-rust-$label-$platform
mkdir -p "$out"
out=$(cd "$out" && pwd)
stage=$target_dir/stage
"$root/scripts/remove-tree.sh" --below "$root/target" "$stage"
mkdir -p "$stage/$name"
for tool in $(ls fpp/src/bin | sed 's/\.rs$//' | grep -v '^fprime-fpp-implementation$') fpp-format fpp-query fpp-diagram fpp_lsp_server
do
  cp "$target_dir/release/$tool" "$stage/$name/"
done
cp LICENSE NOTICE "$stage/$name/"
tar -C "$stage" -czf "$out/$name.tar.gz" "$name"
echo "$out/$name.tar.gz"
