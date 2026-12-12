#!/bin/sh -e
# ----------------------------------------------------------------------
# Build the reference (Scala) FPP tools from the pinned nasa/fpp checkout
# in reference/fpp and install them into a destination directory.
#
# usage: scripts/build-reference.sh [dest-dir]     (default: target/reference/bin)
#
# The result is `fpp.jar` plus one `fpp-<tool>` shell wrapper per tool,
# exactly as produced by the reference `compiler/install` script, except
# that the wrappers find `java` through FPP_REF_JAVA (or JAVA_HOME, or PATH)
# at run time instead of hard-coding the build machine's path.
#
# Requirements: a JDK >= 23 (FPP_JAVA_HOME, else JAVA_HOME, else `java` on
# PATH) and `sbt` on PATH; the tools then run on the pinned release of the
# JDK only (scripts/check-reference-jdk.sh, which this script ends with). Set FPP_SBT_FLAGS to pass flags to sbt, e.g.
# `-Dsbt.override.build.repos=true` together with a ~/.sbt/repositories
# mirror when Maven Central rate-limits the machine.
#
# Most users should run scripts/fetch-reference.sh instead, which downloads
# the pre-built jar published as a release asset of this repository.
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/scripts/reference.sh"

dest=${1:-$root/target/reference/bin}
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)

ref="$root/reference/fpp"
if ! test -f "$ref/compiler/install"
then
  echo "error: $ref is empty; run: git submodule update --init" 1>&2
  exit 1
fi

if test -z "${FPP_JAVA_HOME-}" && test -n "${JAVA_HOME-}"
then
  FPP_JAVA_HOME=$JAVA_HOME
  export FPP_JAVA_HOME
fi

# The JVM prints a note about JDK_JAVA_OPTIONS on stderr, which would
# corrupt tool output.
unset JDK_JAVA_OPTIONS

# Build in a scratch copy so that the submodule stays pristine. The copy
# keeps no git metadata, so the version is patched in explicitly below.
work="$root/target/reference/build"
"$root/scripts/remove-tree.sh" "$work"
mkdir -p "$work"
(cd "$ref" && git archive HEAD) | tar -x -C "$work"

# Make `git describe` inside the reference installer report the pinned version
mkdir -p "$work/.fake-git-bin"
cat > "$work/.fake-git-bin/git" <<FAKE
#!/bin/sh
echo "$FPP_REFERENCE_VERSION"
FAKE
chmod +x "$work/.fake-git-bin/git"

PATH="$work/.fake-git-bin:$PATH" "$work/compiler/install" "$dest"

write_wrapper "$dest/fpp" ""
for tool in $(cat "$ref/compiler/tools.txt")
do
  write_wrapper "$dest/fpp-$tool" "$tool"
done

echo "$FPP_REFERENCE_COMMIT" > "$dest/REFERENCE_COMMIT"
echo "Reference tools installed at $dest"
"$root/scripts/check-reference-jdk.sh"
