#!/bin/sh
# ----------------------------------------------------------------------
# Generate models with the seeded generators of tests/generators/unit-d
# and run fpp-to-dict and fpp-to-layout on each of them through both
# implementations (scripts/differential.sh), comparing standard output,
# standard error, the exit status and the generated files.
#
# usage: scripts/differential-generated.sh [<seeds>]   (default: 20)
#
# The generators are deterministic: seed N gives the same model on every
# machine, so a difference is reproduced by the command line printed
# with it. More seeds widen the search; CI runs the default.
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
generators=$root/tests/generators/unit-d
seeds=${1:-20}

identical=0
different=0

# compare <tool> <tool options> -- <generator> <generator arguments ...>
compare() {
  tool=$1
  options=$2
  generator=$4
  shift 4
  work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-generated.XXXXXX")
  cp "$generators/prelude.fpp" "$work"
  python3 "$generators/$generator.py" "$@" > "$work/model.fpp" || exit 2
  if (cd "$work" && "$root/scripts/differential.sh" "$tool" $options -i prelude.fpp model.fpp < /dev/null > "$work.log" 2>&1)
  then
    identical=$((identical + 1))
  else
    different=$((different + 1))
    echo "DIFFERENT: $tool $options -i prelude.fpp model.fpp, model from: $generator.py $*"
    cat "$work.log"
  fi
  rm -rf "$work" "$work.log"
}

seed=1
while test "$seed" -le "$seeds"
do
  for size in 3 12
  do
    compare fpp-to-dict "-p v1" -- dict_random "$seed" "$size"
    compare fpp-to-layout "" -- dict_random "$seed" "$size"
    compare fpp-to-layout "" -- layout_random "$seed" "$size"
  done
  compare fpp-to-dict "" -- dict_collisions "$seed"
  compare fpp-to-dict "" -- dict_sweep "$seed"
  compare fpp-to-dict "" -- dict_sweep "$((seed * 17))"
  seed=$((seed + 1))
done

echo "$identical identical, $different different"
test $different -eq 0
