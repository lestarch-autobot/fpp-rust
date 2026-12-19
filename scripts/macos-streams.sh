#!/bin/bash
# On macOS: the character set in which the Java runtime of the reference
# writes its standard streams and decodes its arguments, for each state of
# the settings of the user (the region `AppleLocale`, the preferred
# languages `AppleLanguages`: absent, an empty list, values) in each
# environment (no variable, `C`, `POSIX`, a locale of UTF-8, of ISO-8859-1,
# one that is not installed, alone and with `LANG`); and whether the tools write the same bytes as
# the reference tools for names that are not ASCII. The settings are those
# of the user that runs this; they are put back at the end
# (scripts/macos-settings.sh): every file of settings is as it was, byte
# for byte, or the run fails.
#
#   scripts/macos-streams.sh             # record, and fail where the tools differ
#   scripts/macos-streams.sh --record    # record the runtime only (no build of the tools)
#
# A line `state | env | jvm: ... | tools: ...` for each case, on standard
# output and in target/macos-streams/record.txt.
#
# Needs the reference tools (scripts/fetch-reference.sh), a JDK (FPP_REF_JAVA,
# JAVA_HOME or PATH) and, without --record, a release build.
set -u
cd "$(dirname "$0")/.." || exit 2
test "$(uname -s)" = Darwin || { echo "macOS only" >&2; exit 2; }
record_only=false
test "${1:-}" != --record || record_only=true
if test -n "${FPP_REF_JAVA:-}"; then java=$FPP_REF_JAVA
elif test -n "${JAVA_HOME:-}"; then java=$JAVA_HOME/bin/java
else java=java
fi
if test "$java" = java; then javac=javac; else javac=$(dirname "$java")/javac; fi
out=target/macos-streams
mkdir -p "$out/run" || exit 2
"${FPP_JAVAC:-$javac}" -d "$out" scripts/jdk-probe/StreamProbe.java || exit 2
$record_only || cargo build --release -p fpp || exit 2
: > "$out/record.txt"

. scripts/macos-settings.sh
settings_record "$out/settings" || exit 2
finish() {
    status=$?
    settings_restore || exit 1
    exit "$status"
}
trap finish EXIT

# names of files that do not exist: U+00E9 in UTF-8, and the byte E9 alone
utf8=$(printf 'none\303\251.fpp')
latin1=$(printf 'caf\351.fpp')
unset_locale="env -u LANG -u LC_ALL -u LC_CTYPE -u LC_MESSAGES -u LC_COLLATE -u LC_TIME -u LC_NUMERIC -u LC_MONETARY -u JDK_JAVA_OPTIONS"

differences=0
cases=0
# measure STATE: in the settings of now, in each environment
measure() {
    echo "$1: defaults read -g AppleLanguages: $(settings_show AppleLanguages), AppleLocale: $(settings_show AppleLocale)" | tee -a "$out/record.txt"
    while IFS= read -r environment <&3; do
        # shellcheck disable=SC2086
        runtime=$($unset_locale $environment "$java" -XX:-UsePerfData -cp "$out" StreamProbe "$utf8" "$latin1" 2>&1)
        verdict="not compared"
        if ! $record_only; then
            verdict=same
            for tool in fpp-check fpp-from-xml; do
                for name in "$utf8" "$latin1"; do
                    # shellcheck disable=SC2086
                    (cd "$out/run" && $unset_locale $environment ../../../target/reference/bin/$tool "$name" > ../scala.txt 2>&1; echo "status $?" >> ../scala.txt)
                    # shellcheck disable=SC2086
                    (cd "$out/run" && $unset_locale $environment ../../../target/release/$tool "$name" > ../rust.txt 2>&1; echo "status $?" >> ../rust.txt)
                    cmp -s "$out/scala.txt" "$out/rust.txt" && continue
                    verdict="DIFFERENT ($tool: reference $(xxd -p "$out/scala.txt" | tr -d '\n'), ours $(xxd -p "$out/rust.txt" | tr -d '\n'))"
                done
            done
            test "$verdict" = same || differences=$((differences + 1))
        fi
        cases=$((cases + 1))
        # shellcheck disable=SC2086
        utility=$($unset_locale $environment /usr/bin/locale 2>&1 | grep -E 'LC_CTYPE|locale:' | tr '\n' ' ')
        # shellcheck disable=SC2086
        charmap=$($unset_locale $environment /usr/bin/locale charmap 2> /dev/null | tr -d '\n')
        echo "$1 | env '$environment' | locale: $utility charmap=$charmap | jvm: $runtime | tools: $verdict" | tee -a "$out/record.txt"
    done 3<< 'ENVIRONMENTS'

LC_ALL=C
LANG=C
LC_ALL=POSIX
LC_CTYPE=C
LC_ALL=en_US.UTF-8
LANG=en_US.UTF-8
LC_CTYPE=UTF-8
LC_ALL=en_US.ISO8859-1
LC_ALL=fr_FR.UTF-8
LC_ALL=xx_YY.UTF-8
LANG=en_US.UTF-8 LC_ALL=C
LANG=C LC_CTYPE=en_US.UTF-8
LANG=POSIX
LC_CTYPE=POSIX
LANG=xx_YY.UTF-8
LC_CTYPE=xx_YY.UTF-8
LANG=xx_YY.UTF-8 LC_ALL=C
LANG=C LC_ALL=C
LANG=en_US.UTF-8 LC_CTYPE=C
LANG=en_US.UTF-8 LC_ALL=xx_YY.UTF-8
LC_MESSAGES=en_US.UTF-8
LC_MESSAGES=C
LC_ALL=en_US
LC_ALL=ja_JP.eucJP
ENVIRONMENTS
}

measure "as found"
# set_locale REGION|absent; set_languages absent|empty|string|VALUES...:
# status 1 if the state cannot be made, or is not what `defaults` reads
set_locale() {
    if test "$1" = absent; then settings_remove AppleLocale
    else defaults write -g AppleLocale "$1" && test "$(settings_show AppleLocale)" = "$1"
    fi
}
set_languages() {
    case "$1" in
        absent) settings_remove AppleLanguages ;;
        empty) defaults write -g AppleLanguages -array && test "$(settings_show AppleLanguages)" = "()" ;;
        # no list: a text. Without `-string` the utility keeps a list
        string) defaults write -g AppleLanguages -string en && test "$(settings_show AppleLanguages)" = en ;;
        *) defaults write -g AppleLanguages -array "$@" && test "$(settings_show AppleLanguages | tr -d '"')" = "($(echo "$*" | tr ' ' ','))" ;;
    esac
}
for region in absent en_US fr_FR tr_TR ja_JP; do
    for languages in absent empty "en-US" "fr-FR" "en-US fr-FR" "ja-JP" string; do
        state="AppleLocale=$region AppleLanguages=$languages"
        # shellcheck disable=SC2086
        if set_locale "$region" && set_languages $languages; then
            sleep 1
            measure "$state"
        else
            echo "NOT MEASURED: $state (the state cannot be made: AppleLanguages=$(settings_show AppleLanguages) AppleLocale=$(settings_show AppleLocale))" | tee -a "$out/record.txt"
        fi
    done
done

echo "$cases cases, $differences differences between the reference and the tools" | tee -a "$out/record.txt"
test "$differences" = 0
