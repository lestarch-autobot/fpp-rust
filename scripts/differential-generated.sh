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
# from the seed modulo $max_sweep. The time of the reference tools grows
# faster than the square of that number (4 s for 100 definitions, 18 s
# for 200, 79 s for 300), so a larger bound turns a run of 40 seeds into
# hours; the supplemental tests r4_ord_* hold sweeps of up to 257.
#
# A model that fails the semantic checks compares two error messages and
# never reaches the writer of the tool. The script counts, for each model
# generator, the comparisons whose model passes the checks, prints the
# counts and the share, and fails if the share of a generator is below
# its floor (min_valid below). Whether a model passes the checks is the
# answer of the reference fpp-check, not of the tool under test: a model
# that the Rust tools wrongly accept or reject must not count as they say.
# layout_random and dict_sweep are written to give valid models only. The
# others give some invalid models on purpose; their floors are well under
# the shares measured in two runs of 20 seeds (dict_random 85% and 75%,
# dict_collisions 55% and 75%), so that a run of 20 seeds does not fail by
# chance, and still fail a generator that stops reaching the writer.
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
generators=$root/tests/generators/unit-d
reference_bin=${FPP_REFERENCE_BIN:-$root/target/reference/bin}
# The reference is the pinned release of the JDK only
"$root/scripts/check-reference-jdk.sh" || exit 1
seeds=${1:-20}
first=${2:-1}
last=$((first + seeds - 1))
max_sweep=150

# min_valid <generator>: the least share of valid models, in percent
min_valid() {
  case $1 in
    layout_random) echo 90 ;;
    dict_sweep) echo 90 ;;
    dict_random) echo 60 ;;
    dict_collisions) echo 35 ;;
    *) echo "error: no floor for the valid models of $1.py" >&2; echo 101 ;;
  esac
}
counts=$(mktemp "${TMPDIR:-/tmp}/fpp-differential-generated-counts.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }

identical=0
different=0

# compare <tool> <tool options> -- <generator> <generator arguments ...>
compare() {
  tool=$1
  options=$2
  generator=$4
  shift 4
  work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-generated.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
  cp "$generators/prelude.fpp" "$work"
  python3 "$generators/$generator.py" "$@" > "$work/model.fpp" || exit 2
  if (cd "$work" && "$reference_bin/fpp-check" prelude.fpp model.fpp > /dev/null 2>&1)
  then
    echo "$generator valid" >> "$counts"
  else
    echo "$generator invalid" >> "$counts"
  fi
  if (cd "$work" && "$root/scripts/differential.sh" "$tool" $options -i prelude.fpp model.fpp < /dev/null > "$work.log" 2>&1)
  then
    identical=$((identical + 1))
  else
    different=$((different + 1))
    echo "DIFFERENT: $tool $options -i prelude.fpp model.fpp, model from: $generator.py $*"
    cat "$work.log"
  fi
  "$root/scripts/remove-tree.sh" "$work" "$work.log"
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
status=0
test $different -eq 0 || status=1
for generator in $(cut -d ' ' -f 1 "$counts" | sort -u)
do
  valid=$(grep -c "^$generator valid$" "$counts")
  total=$(grep -c "^$generator " "$counts")
  percent=$((valid * 100 / total))
  floor=$(min_valid "$generator")
  echo "$generator: $valid of $total comparisons on a model that passes the reference checks ($percent%, floor $floor%)"
  if test "$percent" -lt "$floor"
  then
    echo "error: fewer than $floor% of the models of $generator.py are valid"
    status=1
  fi
done
rm -f "$counts"
exit $status
