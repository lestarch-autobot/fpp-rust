#!/bin/sh
# ----------------------------------------------------------------------
# Tests of the `xml` part of the Differential check: every script of the
# part must fail (exit status 1) when `fpp-from-xml` is defective. Two
# planted defects stand in for our tool (through FPP_RUST_BIN):
#
#   silent  a tool that prints nothing and succeeds
#   near    the real tool with one more line feed at the end of what it
#           prints (standard error if it wrote any, else standard output)
#
# usage: scripts/test-differential-xml.sh   (needs both tool sets; see AGENTS.md)
# ----------------------------------------------------------------------
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
real=${FPP_RUST_BIN:-$root/target/release}
work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-xml-test.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
trap '"$root/scripts/remove-tree.sh" "$work"' EXIT
failures=0

mkdir "$work/silent" "$work/near"
printf '#!/bin/sh\nexit 0\n' > "$work/silent/fpp-from-xml"
cat > "$work/near/fpp-from-xml" << STUB
#!/bin/sh
"$real/fpp-from-xml" "\$@" 2> "$work/near/error.\$\$"
status=\$?
if test -s "$work/near/error.\$\$"
then
  cat "$work/near/error.\$\$" 1>&2
  echo 1>&2
else
  echo
fi
rm -f "$work/near/error.\$\$"
exit \$status
STUB
chmod +x "$work/silent/fpp-from-xml" "$work/near/fpp-from-xml"

# must_fail <defect> <script and arguments ...>
must_fail()
{
  defect=$1
  script=$2
  shift 2
  FPP_RUST_BIN="$work/$defect" python3 "$root/scripts/$script" "$@" > "$work/log" 2>&1
  got=$?
  if test "$got" = 1
  then
    echo "PASSED $script reports the defect '$defect'"
  else
    echo "FAILED $script with the defect '$defect': exit status $got, expected 1"
    tail -n 5 "$work/log" | sed 's/^/  /'
    failures=$((failures + 1))
  fi
}

for defect in silent near
do
  must_fail $defect differential-xml-buffers.py --seed 1 --cases 12
  must_fail $defect differential-xml-charsets.py --seed 1 --cases 1
  must_fail $defect differential-xml-generated.py --seed 1 --syntax 12 --semantics 12 --charsets 0
done
must_fail silent differential-xml-charset-names.py
must_fail silent bench-from-xml.py --items 1000 --runs 1 --gate

# ... and the scripts pass with the real tool on the same small runs, so that
# the failures above are those of the defects
python3 "$root/scripts/differential-xml-buffers.py" --seed 1 --cases 12 > "$work/log" 2>&1 &&
python3 "$root/scripts/differential-xml-generated.py" --seed 1 --syntax 12 --semantics 12 --charsets 0 >> "$work/log" 2>&1
if test $? = 0
then
  echo "PASSED the scripts accept the real tool"
else
  echo "FAILED the scripts reject the real tool"
  tail -n 5 "$work/log" | sed 's/^/  /'
  failures=$((failures + 1))
fi

test "$failures" = 0
