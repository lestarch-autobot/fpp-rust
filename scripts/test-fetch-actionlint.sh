#!/bin/bash
# scripts/fetch-actionlint.sh asks for the archive of the platform it runs
# on, refuses an archive with another checksum and a platform without one.
# Tested with a `uname` and a `curl` that stand in for the real ones, so
# every platform is tested on each and nothing is downloaded.
#
# usage: scripts/test-fetch-actionlint.sh
set -euo pipefail
cd "$(dirname "$0")/.."

scratch=$PWD/target/test-fetch-actionlint
scripts/remove-tree.sh "$scratch"
mkdir -p "$scratch/bin"
cat > "$scratch/bin/uname" <<'STUB'
#!/bin/sh
case "$1" in -s) echo "$TEST_SYSTEM" ;; -m) echo "$TEST_MACHINE" ;; *) exit 2 ;; esac
STUB
cat > "$scratch/bin/curl" <<'STUB'
#!/bin/sh
while test $# -gt 1; do
  if test "$1" = -o; then echo "not an archive" > "$2"; fi
  shift
done
STUB
chmod +x "$scratch/bin/uname" "$scratch/bin/curl"

failures=0
check() # system, machine, expected message
{
  status=0
  said=$(TEST_SYSTEM=$1 TEST_MACHINE=$2 PATH="$scratch/bin:$PATH" \
    scripts/fetch-actionlint.sh "$scratch/dest" 2>&1) || status=$?
  case "$status $said" in
    "1 error: $3") echo "PASSED $1 $2" ;;
    *) echo "FAILED $1 $2: status $status: $said"; failures=$((failures + 1)) ;;
  esac
}
url=https://github.com/rhysd/actionlint/releases/download/v1.7.7/actionlint_1.7.7
check Linux x86_64 "checksum mismatch for ${url}_linux_amd64.tar.gz"
check Linux aarch64 "checksum mismatch for ${url}_linux_arm64.tar.gz"
check Darwin arm64 "checksum mismatch for ${url}_darwin_arm64.tar.gz"
check Darwin x86_64 "checksum mismatch for ${url}_darwin_amd64.tar.gz"
check Linux riscv64 "no pinned actionlint for Linux riscv64"

# The part `cli` takes it from there
if ! grep -q 'scripts/fetch-actionlint.sh' scripts/ci-differential.sh; then
  echo "FAILED scripts/ci-differential.sh does not use scripts/fetch-actionlint.sh"
  failures=$((failures + 1))
fi
test "$failures" = 0
