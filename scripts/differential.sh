#!/bin/sh
# ----------------------------------------------------------------------
# Run one tool of the reference (Scala) implementation and of fpp-rust on
# the same command line and compare everything observable: standard
# output, standard error, the exit status and the files written.
#
# usage: scripts/differential.sh [-k] <tool> [tool arguments ...]
#
#   scripts/differential.sh fpp-check model.fpp
#   scripts/differential.sh fpp-to-cpp -d out -p "$PWD" model.fpp
#   scripts/differential.sh fpp-syntax -a < model.fpp
#
# Each implementation runs in a fresh copy of the current directory, so
# relative paths in the arguments (inputs, -d output directories) work,
# and files written below the current directory are compared. The copy
# has the same path for both implementations, one after the other:
# generated code holds absolute paths (include directives and include
# guards without -p), which must not differ because of where a tool ran.
# The path of the copy is replaced by the path of the current directory
# in the output, so the messages read as if the tool ran here. An
# absolute path in the arguments must be below the current directory; it
# is redirected to the copy. A path outside it (absolute, or relative
# with `..`) would be shared by both runs and could not be compared, so
# it is a usage error. Symbolic links are copied and compared as links.
#
# Exit status: 0 if the implementations agree, 1 if they differ, 2 on a
# usage or setup error. With -k the two run directories are kept.
#
# Environment:
#   FPP_REFERENCE_BIN  reference tools  (default: target/reference/bin)
#   FPP_RUST_BIN       fpp-rust tools   (default: target/release)
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
reference_bin=${FPP_REFERENCE_BIN:-$root/target/reference/bin}
rust_bin=${FPP_RUST_BIN:-$root/target/release}

keep=false
if test "$1" = "-k"; then keep=true; shift; fi
if test $# -lt 1
then
  echo "usage: $0 [-k] <tool> [tool arguments ...]" 1>&2
  exit 2
fi
tool=$1
shift

for bin in "$reference_bin" "$rust_bin"
do
  if ! test -x "$bin/$tool"
  then
    echo "error: $bin/$tool does not exist (see AGENTS.md: building the tools)" 1>&2
    exit 2
  fi
done

here=$(pwd -P)

# Absolute paths in the arguments: alone, as an option value (-u=/path) or
# in a comma-separated list (-i /a.fpp,/b.fpp).
for arg in "$@"
do
  # Read line by line: a path may hold spaces.
  printf '%s\n' "$arg" | tr '=:,' '\n\n\n' | grep '^/' | while IFS= read -r path
  do
    case $path in
      "$here"|"$here"/*) ;;
      *)
        echo "error: $path is outside the current directory: the files written there cannot be compared" 1>&2
        exit 2
        ;;
    esac
  done || exit 2
done
# A relative path that leaves the current directory leaves the copy too.
for arg in "$@"
do
  if printf '%s\n' "$arg" | tr '=:,' '\n\n\n' | grep -q -e '^\.\.$' -e '^\.\./' -e '/\.\./' -e '/\.\.$'
  then
    echo "error: $arg leaves the current directory: the files written there cannot be compared" 1>&2
    exit 2
  fi
done

work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential.XXXXXX")
work=$(cd "$work" && pwd -P)
cat > "$work/stdin"

# Redirect the paths below the current directory to the copy.
copy=$work/files
for arg in "$@"
do
  set -- "$@" "$(printf '%s\n' "$arg" | sed "s|$here|$copy|g")"
  shift
done

# Both runs start from one snapshot of the current directory: a file that
# another process changes meanwhile (the output of a concurrent run of this
# script, say) is then the same for both.
mkdir "$work/snapshot"
if ! cp -R -P "$here/." "$work/snapshot"
then
  echo "error: cannot copy $here" 1>&2
  rm -rf "$work"
  exit 2
fi

# run <name> <bin-dir> <arguments ...>: run the tool in a copy of the
# snapshot at $copy and record its results in $work/<name>.
run()
{
  name=$1
  bin=$2
  shift 2
  mkdir -p "$work/$name" "$copy"
  cp -R -P "$work/snapshot/." "$copy"
  (cd "$copy" && "$bin/$tool" "$@" < "$work/stdin" > "$work/$name/stdout.raw" 2> "$work/$name/stderr.raw")
  echo $? > "$work/$name/status"
  for stream in stdout stderr
  do
    sed "s|$copy|$here|g" "$work/$name/$stream.raw" > "$work/$name/$stream"
    rm "$work/$name/$stream.raw"
  done
  mv "$copy" "$work/$name/files"
}

run reference "$reference_bin" "$@"
run rust "$rust_bin" "$@"
rm -rf "$work/snapshot"

if diff -r --no-dereference "$work/reference" "$work/rust"
then
  echo "IDENTICAL: $tool (exit status $(cat "$work/rust/status"))"
  status=0
else
  echo "DIFFERENT: $tool (diff above: < reference, > fpp-rust)"
  status=1
fi

if $keep; then echo "results kept in $work"; else rm -rf "$work"; fi
exit $status
