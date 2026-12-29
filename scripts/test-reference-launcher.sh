#!/bin/bash
# The launcher of the reference tools (`write_wrapper` of reference.sh)
# gives the JVM no option but those of FPP_REF_JAVA_OPTIONS: it unsets the
# variables that a JVM reads by itself (JDK_JAVA_OPTIONS, JAVA_TOOL_OPTIONS,
# _JAVA_OPTIONS), whatever the caller has set (seventeenth review,
# finding 8). Tested with a `java` that prints what it is given; needs no
# JDK and no reference jar.
#
# usage: scripts/test-reference-launcher.sh
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/reference.sh

scratch=target/test-reference-launcher
scripts/remove-tree.sh "$scratch"
mkdir -p "$scratch/bin"
cat > "$scratch/java" <<JAVA
#!/bin/sh
case "\$*" in
  *-XshowSettings*) echo "    java.version = $FPP_REFERENCE_JDK" 1>&2; echo "    java.vendor = none" 1>&2; exit 0 ;;
esac
echo "arguments: \$*"
echo "JDK_JAVA_OPTIONS=\${JDK_JAVA_OPTIONS-unset}"
echo "JAVA_TOOL_OPTIONS=\${JAVA_TOOL_OPTIONS-unset}"
echo "_JAVA_OPTIONS=\${_JAVA_OPTIONS-unset}"
JAVA
chmod +x "$scratch/java"
mkdir -p "$scratch/home/bin"
cp "$scratch/java" "$scratch/home/bin/java"
write_wrapper "$scratch/bin/fpp-check" check

said=$(JDK_JAVA_OPTIONS=-Da=1 JAVA_TOOL_OPTIONS=-Db=1 _JAVA_OPTIONS=-Dc=1 \
  FPP_REF_JAVA="$PWD/$scratch/java" FPP_REF_JAVA_OPTIONS=-Xss1g "$scratch/bin/fpp-check" a.fpp)
for line in "JDK_JAVA_OPTIONS=unset" "JAVA_TOOL_OPTIONS=unset" "_JAVA_OPTIONS=unset"; do
  case "$said" in
    *"$line"*) ;;
    *) echo "error: the launcher of the reference leaves a variable of the JVM set:" 1>&2
       echo "$said" 1>&2
       exit 1 ;;
  esac
done
case "$said" in
  *"arguments: -XX:-UsePerfData -Xss1g "*" check a.fpp"*) ;;
  *) echo "error: the launcher does not pass FPP_REF_JAVA_OPTIONS and the arguments:" 1>&2
     echo "$said" 1>&2
     exit 1 ;;
esac
# Without FPP_REF_JAVA and JAVA_HOME there is no JVM: the `java` of PATH is
# not taken
status=0
said=$(unset FPP_REF_JAVA JAVA_HOME; PATH="$PWD/$scratch:$PATH" "$scratch/bin/fpp-check" a.fpp 2>&1) || status=$?
if test "$status" != 2 || test "$said" != "error: the reference tools need FPP_REF_JAVA (a java) or JAVA_HOME (a JDK)"; then
  echo "error: the launcher takes the java of PATH (status $status):" 1>&2
  echo "$said" 1>&2
  exit 1
fi
said=$(unset FPP_REF_JAVA; JAVA_HOME="$PWD/$scratch/home" "$scratch/bin/fpp-check" a.fpp)
case "$said" in
  *"arguments: -XX:-UsePerfData "*" check a.fpp"*) ;;
  *) echo "error: the launcher does not take the java of JAVA_HOME:" 1>&2
     echo "$said" 1>&2
     exit 1 ;;
esac
echo "the launcher of the reference takes its java from FPP_REF_JAVA or JAVA_HOME only"
echo "the launcher of the reference unsets JDK_JAVA_OPTIONS, JAVA_TOOL_OPTIONS and _JAVA_OPTIONS"
