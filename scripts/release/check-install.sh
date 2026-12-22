#!/bin/sh -e
# ----------------------------------------------------------------------
# Install what a release attaches, in a container that has nothing of this
# repository, and run it: the checksums, the executables of the archive,
# the fprime-fpp wheel, the fpp-tools wheels and the language server of the
# VS Code extension.
#
# usage: scripts/release/check-install.sh <directory of the release files>
#
# The container is python:3.11-slim-bookworm of the architecture of this
# machine (Debian 12: no Rust, no compiler, no JDK). The files of the other
# architectures are checked against their checksums only.
# ----------------------------------------------------------------------
set -u
files=${1:?usage: $0 <directory of the release files>}
files=$(cd "$files" && pwd)
root=$(cd "$(dirname "$0")/../.." && pwd)
version=$("$root/scripts/fprime/wheel-version.sh")

# A dictionary test whose expected files the reference wrote
dict_test=$root/tests/supplemental/fpp-to-dict/compinst_import

docker run --rm -i -v "$files:/release:ro" -v "$dict_test:/dict-test:ro" -e VERSION="$version" -e ARCH="$(uname -m)" \
  python:3.11-slim-bookworm sh -eu <<'CONTAINER'
fail() { echo "error: $*" >&2; exit 1; }
for absent in cargo rustc cc java; do
  if command -v "$absent" > /dev/null; then fail "the container has $absent"; fi
done

cd /release
sha256sum -c SHA256SUMS
listed=$(wc -l < SHA256SUMS)
present=$(find . -type f ! -name SHA256SUMS | wc -l)
test "$listed" = "$present" || fail "SHA256SUMS lists $listed files, the release has $present"

mkdir /work && cd /work
cat > model.fpp <<'MODEL'
module M {
  port P
  passive component C { sync input port p: P }
  instance c: C base id 0x100
  topology T { instance c }
}
MODEL
echo 'constant a = zz' > bad.fpp

echo "== the executables of the archive"
tar -xzf /release/fpp-rust-*-linux-"$ARCH".tar.gz
bin=$(echo /work/fpp-rust-*-linux-"$ARCH")
test -f "$bin/LICENSE" && test -f "$bin/NOTICE" || fail "no LICENSE or NOTICE in the archive"
for tool in check depend filenames from-xml locate-defs locate-uses syntax to-cpp to-dict to-fpp to-layout; do
  test "$("$bin/fpp-$tool" --help | head -n 1)" = "fpp-$tool $VERSION" || fail "fpp-$tool --help"
done
# The launcher of nasa/fpp for a tool that is gone: a message, status 215
status=0
"$bin/fpp-to-json" > /dev/null 2>&1 || status=$?
test "$status" = 215 || fail "fpp-to-json ends with status $status"
"$bin/fpp-check" model.fpp
"$bin/fpp" check model.fpp
if "$bin/fpp-check" bad.fpp 2> bad.txt; then fail "fpp-check passes an undefined symbol"; fi
grep -q 'symbol zz is not defined' bad.txt || fail "$(cat bad.txt)"
mkdir cpp dict
"$bin/fpp-to-cpp" -d cpp model.fpp
test -s cpp/CComponentAc.cpp || fail "fpp-to-cpp wrote no CComponentAc.cpp"
(cd /dict-test && "$bin/fpp-to-dict" -d /work/dict -i prelude.fpp m.fpp)
diff -r /dict-test/expected/files dict || fail "the dictionaries are not those of the reference"
"$bin/fpp-format" --version
"$bin/fpp-query" --version
"$bin/fpp_lsp_server" --version
"$bin/fpp-diagram" --help > /dev/null

echo "== the fprime-fpp wheel"
python -m venv /venv-fpp
/venv-fpp/bin/pip install -q --no-index /release/fprime_fpp-*manylinux*_"$ARCH".whl
test "$(/venv-fpp/bin/fpp-check --help | head -n 1)" = "fpp-check $VERSION" || fail "fpp-check of the wheel"
/venv-fpp/bin/fpp-check model.fpp
/venv-fpp/bin/python -m fprime_fpp check model.fpp
mkdir wheel-cpp
/venv-fpp/bin/fpp-to-cpp -d wheel-cpp model.fpp
cmp cpp/CComponentAc.cpp wheel-cpp/CComponentAc.cpp
PATH="/venv-fpp/bin:$PATH" /venv-fpp/bin/fprime-fpp-implementation fpp-rust

echo "== the fpp-tools wheels"
python -m venv /venv-tools
/venv-tools/bin/pip install -q --no-index \
  /release/fprime_fpp_lsp-*manylinux*_"$ARCH"*.whl \
  /release/fprime_fpp_format-*manylinux*_"$ARCH"*.whl \
  /release/fprime_fpp_query-*manylinux*_"$ARCH"*.whl \
  /release/fprime_fpp_python-*manylinux*_"$ARCH"*.whl
/venv-tools/bin/fpp_lsp_server --version
/venv-tools/bin/fpp-format --version
/venv-tools/bin/fpp-query --version
/venv-tools/bin/python -c 'import fpp; print("fpp bindings:", fpp.__name__)'

echo "== the VS Code extension"
case "$ARCH" in x86_64) vsix=linux-x64 ;; aarch64) vsix=linux-arm64 ;; esac
mkdir vsix && cd vsix
python -m zipfile -e /release/fpp-*-"$vsix".vsix .
test -f extension/package.json || fail "no package.json in the extension"
chmod +x extension/server/fpp_lsp_server
extension/server/fpp_lsp_server --version
echo "release files install and run"
CONTAINER
