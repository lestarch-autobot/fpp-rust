#!/bin/sh
# ----------------------------------------------------------------------
# Generate models with the seeded generators of tests/generators/unit-d
# and run fpp-to-dict and fpp-to-layout on each of them through both
# implementations (scripts/differential.sh), comparing standard output,
# standard error, the exit status and the generated files.
#
# usage: scripts/differential-generated.sh [<seeds> [<first seed>]]
#        (default: 20 seeds from seed 1)
#
# The generators are deterministic: seed N gives the same model on every
# machine, so a difference is reproduced by the command line printed
# with it. CI runs the default on every pull request, a fixed regression
# corpus; the scheduled workflow differential-generated.yml explores a
# new range of seeds on every run and prints it.
#
# The size of a model does not grow with its seed: the random generators
# take a size, and the ordering sweep takes its number of definitions
# from the seed modulo $max_sweep (the reference tools need minutes for
# a sweep of a few thousand definitions).
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
generators=$root/tests/generators/unit-d
seeds=${1:-20}
first=${2:-1}
last=$((first + seeds - 1))
max_sweep=400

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

# sweep_size <n>: a number of definitions from 1 to $max_sweep
sweep_size() {
  echo $(((($1 - 1) % max_sweep) + 1))
}

echo "seeds $first to $last (to reproduce: $0 $seeds $first)"
seed=$first
while test "$seed" -le "$last"
do
  for size in 3 12
  do
    compare fpp-to-dict "-p v1" -- dict_random "$seed" "$size"
    compare fpp-to-layout "" -- dict_random "$seed" "$size"
    compare fpp-to-layout "" -- layout_random "$seed" "$size"
  done
  compare fpp-to-dict "" -- dict_collisions "$seed"
  compare fpp-to-dict "" -- dict_sweep "$(sweep_size "$seed")"
  compare fpp-to-dict "" -- dict_sweep "$(sweep_size "$((seed * 17))")"
  seed=$((seed + 1))
done

echo "$identical identical, $different different"
test $different -eq 0
