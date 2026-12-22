#!/bin/sh -e
# ----------------------------------------------------------------------
# Build the VS Code extension for this platform, with the fpp-rust
# language server inside it.
#
# usage: scripts/package-vsix.sh [OUTPUT.vsix]
#
# Builds fpp_lsp_server in release mode, copies it to editors/code/server
# (where the extension looks first, after the fpp.serverPath setting) and
# packages a platform-specific VSIX (default: editors/code/fpp-<target>.vsix).
# Install it with "Extensions: Install from VSIX...".
#
# With FPP_LSP_SERVER=<file> that language server is packaged and none is
# built (a release packages the one built for the oldest supported glibc).
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) target=linux-x64 ;;
  Linux-aarch64) target=linux-arm64 ;;
  Darwin-arm64) target=darwin-arm64 ;;
  Darwin-x86_64) target=darwin-x64 ;;
  *) echo "unsupported platform: $(uname -s) $(uname -m)" >&2; exit 1 ;;
esac
out=${1:-$root/editors/code/fpp-$target.vsix}

cd "$root"
server=${FPP_LSP_SERVER:-${CARGO_TARGET_DIR:-$root/target}/release/fpp_lsp_server}
if test -z "${FPP_LSP_SERVER:-}"; then cargo build --release -p fpp_lsp_server; fi
case "$server" in /*) ;; *) server=$root/$server ;; esac
cd editors/code
"$root/scripts/remove-tree.sh" --below "$root/editors/code" server
mkdir server
cp "$server" server/
yarn install --frozen-lockfile
yarn vsix --target "$target" --out "$out"
"$root/scripts/remove-tree.sh" --below "$root/editors/code" server
echo "$out"
