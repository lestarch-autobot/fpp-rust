#!/bin/sh
# ----------------------------------------------------------------------
# Which `fprime-fpp` does this Python environment build with? The package of
# fpp-rust and the package of nasa/fpp have one name, and `pip install
# --force-reinstall fprime-fpp==4.0.0a2` puts the second in place of the
# first without a word (docs/FPRIME.md, "Reinstalling"). This tells them
# apart: the package of fpp-rust names its implementation, and the tools
# first on PATH must be the ones of the package. The wheel of fpp-rust has
# the same check for itself as the command `fprime-fpp-implementation`.
#
# usage: scripts/fprime/check-implementation.sh             print it
#        scripts/fprime/check-implementation.sh fpp-rust    fail unless it is fpp-rust
#        scripts/fprime/check-implementation.sh nasa        fail unless it is nasa/fpp
# ----------------------------------------------------------------------
set -eu
python=$(command -v python3 || command -v python) ||
  { echo "error: no python on PATH" >&2; exit 1; }
found=$("$python" -c '
import fprime_fpp
print(getattr(fprime_fpp, "IMPLEMENTATION", "nasa"))') ||
  { echo "error: $python has no package fprime-fpp" >&2; exit 1; }
tool=$(command -v fpp-check) ||
  { echo "error: no fpp-check on PATH" >&2; exit 1; }
if test "$(cd "$(dirname "$tool")" && pwd -P)" != "$(cd "$(dirname "$python")" && pwd -P)"
then
  echo "error: fpp-check on PATH is $tool, not the one of the package fprime-fpp of $python" >&2
  exit 1
fi
if test $# -gt 0 && test "$found" != "$1"
then
  echo "error: the installed fprime-fpp is $found, expected $1." >&2
  echo "  install the wheel of fpp-rust with: pip install <wheel>" >&2
  echo "  and the package of nasa/fpp with: pip install --force-reinstall --no-deps fprime-fpp==<version>" >&2
  exit 1
fi
echo "$found"
