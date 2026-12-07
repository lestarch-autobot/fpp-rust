#!/bin/sh
# ----------------------------------------------------------------------
# Fail unless the Java runtime of the reference tools is the pinned release
# of the JDK (FPP_REFERENCE_JDK of scripts/reference.sh).
#
# usage: scripts/check-reference-jdk.sh [java]
#
# Without an argument, the runtime is the one that the launchers of the
# reference tools start: FPP_REF_JAVA, else JAVA_HOME/bin/java, else `java`
# on PATH. Messages of the Java runtime are part of the output of the
# reference tools, and they change between releases of the JDK, so expected
# output is only generated and compared with the pinned one.
#
# To use another release on purpose (its output may differ), set
# FPP_REF_JAVA_UNPINNED=1: the difference is then a warning.
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/scripts/reference.sh"

if test -n "${1:-}"; then java=$1
elif test -n "${FPP_REF_JAVA:-}"; then java=$FPP_REF_JAVA
elif test -n "${JAVA_HOME:-}"; then java=$JAVA_HOME/bin/java
else java=java
fi

unset JDK_JAVA_OPTIONS
version=$("$java" -XshowSettings:properties -version 2>&1 |
  sed -n 's/^ *java\.version = //p')
if test "$version" = "$FPP_REFERENCE_JDK"
then
  exit 0
fi
if test -z "$version"
then
  found="no Java runtime at '$java'"
else
  found="JDK $version at '$java'"
fi
if test -n "${FPP_REF_JAVA_UNPINNED:-}"
then
  echo "warning: the reference tools are pinned to JDK $FPP_REFERENCE_JDK, found $found; their output may differ" 1>&2
  exit 0
fi
echo "error: the reference tools are pinned to JDK $FPP_REFERENCE_JDK, found $found" 1>&2
echo "       (set FPP_REF_JAVA to the java of that release, or FPP_REF_JAVA_UNPINNED=1 to go on)" 1>&2
exit 1
