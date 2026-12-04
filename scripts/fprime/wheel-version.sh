#!/bin/bash
# Print the version that the tools of the `fprime-fpp` wheel report: the
# version of the package in fpp/pyproject.toml, as the reference tools write
# it (`v4.0.0a2`), without the local version label.
set -euo pipefail

version=$(sed -n 's/^version = "\([^"+]*\).*"$/\1/p' "$(dirname "$0")/../../fpp/pyproject.toml")
test -n "$version" || { echo "error: no version in fpp/pyproject.toml" >&2; exit 1; }
echo "v$version"
