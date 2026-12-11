#!/bin/sh
# ----------------------------------------------------------------------
# Remove directories with all they hold: the only place of the repository
# where a shell script deletes recursively (scripts/check-recursive-deletes.py
# fails CI on any other).
#
# usage: scripts/remove-tree.sh [--below <dir> | --marker <file>] <path>...
#
# A path is removed only when, with its symbolic links resolved, it lies
# strictly below
#   - the directory of temporary files (`$TMPDIR`, else /tmp), or
#   - `target/` of this repository, or
#   - <dir> of `--below`: the directory that the caller was given to work in,
# or when it holds <file> of `--marker`, which the caller wrote there when it
# made the directory.
#
# Whatever the options, a path is refused (status 2, nothing removed) when
# it is empty, has a `..`, is `/` or the home directory, is or holds the
# current directory or this repository, or holds a `.git`. A script whose
# variable is empty by an earlier failure (a `mktemp` on a full disk) so
# removes nothing: `rm -rf "$work"` once removed a checkout that way.
# A path that does not exist is no error.
# ----------------------------------------------------------------------
set -eu

refuse()
{
  echo "remove-tree: refusing to remove '$1': $2" >&2
  exit 2
}

# The directory $1 with its symbolic links resolved; fails if it is none.
physical()
{
  (cd "$1" 2> /dev/null && pwd -P)
}

# Whether $1 is $2 or holds it.
holds()
{
  case "$2/" in "$1"/*) return 0 ;; esac
  return 1
}

below=
marker=
case "${1-}" in
  --below)
    below=$(physical "${2:?remove-tree: --below needs a directory}") ||
      refuse "$2" "the directory of --below does not exist"
    shift 2 ;;
  --marker)
    marker=${2:?remove-tree: --marker needs a file name}
    shift 2 ;;
esac
if [ $# -eq 0 ]
then
  echo "usage: $0 [--below <dir> | --marker <file>] <path>..." >&2
  exit 2
fi

root=$(physical "$(dirname "$0")/..")
here=$(pwd -P)
home=$(physical "${HOME:-/}") || home=/
# A directory of temporary files that is or holds the repository protects
# nothing
temporary=$(physical "${TMPDIR:-/tmp}") || temporary=
if [ -z "$temporary" ] || holds "$temporary" "$root"; then temporary=; fi

for path
do
  [ -n "$path" ] || refuse "$path" "the path is empty"
  case "/$path/" in */../*) refuse "$path" "the path has a '..'" ;; esac
  if [ -d "$path" ] && [ ! -L "$path" ]
  then
    full=$(physical "$path") || refuse "$path" "the directory cannot be entered"
  else
    # A file, a link (removed, not followed) or nothing
    parent=$(physical "$(dirname "$path")") || continue
    full=${parent%/}/$(basename "$path")
    if [ ! -e "$full" ] && [ ! -L "$full" ]; then continue; fi
  fi
  case "$full" in /?*) ;; *) refuse "$path" "it is the root directory" ;; esac
  [ "$full" != "$home" ] || refuse "$path" "it is the home directory"
  holds "$full" "$here" && refuse "$path" "it is or holds the current directory"
  holds "$full" "$root" && refuse "$path" "it is or holds this repository"
  [ ! -e "$full/.git" ] || refuse "$path" "it holds a .git"
  allowed=false
  case "$full" in "$root"/target/?*) allowed=true ;; esac
  if [ -n "$temporary" ]; then case "$full" in "$temporary"/?*) allowed=true ;; esac; fi
  if [ -n "$below" ]; then case "$full" in "$below"/?*) allowed=true ;; esac; fi
  if [ -n "$marker" ] && [ -f "$full/$marker" ]; then allowed=true; fi
  $allowed || refuse "$path" "it is not below a directory of temporary files or target/"
  rm -rf -- "${full:?}"
done
