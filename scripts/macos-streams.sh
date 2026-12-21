#!/bin/bash
# On macOS: the character set in which the Java runtime of the reference
# writes its standard streams and decodes its arguments, for each state of
# the settings of the user (the region `AppleLocale`, the preferred
# languages `AppleLanguages`: absent, an empty list, values) in each
# environment (no variable, `C`, `POSIX`, a locale of each character set
# that the system has, names without a character set, names that are not
# installed; by `LC_ALL`, `LC_CTYPE` and `LANG`); and whether the tools write the same bytes as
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

# names of files that do not exist: U+00E9 in UTF-8, the byte E9 alone,
# and the euro sign (which tells ISO-8859-15 from ISO-8859-1)
utf8=$(printf 'none\303\251.fpp')
latin1=$(printf 'caf\351.fpp')
euro=$(printf 'eur\342\202\254.fpp')
unset_locale="env -u LANG -u LC_ALL -u LC_CTYPE -u LC_MESSAGES -u LC_COLLATE -u LC_TIME -u LC_NUMERIC -u LC_MONETARY -u JDK_JAVA_OPTIONS"

differences=0
declared=0
unlisted=0
cases=0
# measure STATE: in the settings of now, in each environment
measure() {
    in_file=$(/usr/libexec/PlistBuddy -c "Print :AppleLanguages" "$settings_user/.GlobalPreferences.plist" 2> /dev/null | tr -d '\n ')
    echo "$1: defaults read -g AppleLanguages: $(settings_show AppleLanguages), AppleLocale: $(settings_show AppleLocale), in the file: ${in_file:-(absent)}" | tee -a "$out/record.txt"
    while IFS= read -r environment <&3; do
        # shellcheck disable=SC2086
        runtime=$($unset_locale $environment "$java" -XX:-UsePerfData -cp "$out" StreamProbe "$utf8" "$latin1" 2>&1)
        verdict="not compared"
        if ! $record_only; then
            verdict=same
            for tool in fpp-check fpp-from-xml; do
                for name in "$utf8" "$latin1" "$euro"; do
                    # shellcheck disable=SC2086
                    (cd "$out/run" && $unset_locale $environment ../../../target/reference/bin/$tool "$name" > ../scala.txt 2>&1; echo "status $?" >> ../scala.txt)
                    # shellcheck disable=SC2086
                    (cd "$out/run" && $unset_locale $environment ../../../target/release/$tool "$name" > ../rust.txt 2>&1; echo "status $?" >> ../rust.txt)
                    cmp -s "$out/scala.txt" "$out/rust.txt" && continue
                    verdict="DIFFERENT ($tool: reference $(xxd -p "$out/scala.txt" | tr -d '\n'), ours $(xxd -p "$out/rust.txt" | tr -d '\n'))"
                done
            done
            # declared (README.md, HISTORY.md, the record test of
            # fpp/src/locale.rs): with an empty list of languages the
            # runtime takes a character set from a `LANG` with an `@` by a
            # rule that the tools do not have; in these three environments
            # the bytes written differ. They must differ there, and
            # nowhere else.
            case "$(settings_show AppleLanguages)|$environment" in
                "()|LANG=de_DE@euro LC_CTYPE=POSIX" | "()|LANG=xx_YY.UTF-8@euro" | "()|LANG=de_DE.utf8@euro")
                    case "$verdict" in
                        same)
                            verdict="DIFFERENT (declared to differ, and the same)"
                            differences=$((differences + 1)) ;;
                        *)
                            verdict="declared: an empty list of languages and this LANG with an @; ${verdict#DIFFERENT }"
                            declared=$((declared + 1)) ;;
                    esac ;;
                *) test "$verdict" = same || differences=$((differences + 1)) ;;
            esac
        fi
        cases=$((cases + 1))
        # shellcheck disable=SC2086
        utility=$($unset_locale $environment /usr/bin/locale 2>&1 | grep -E 'LC_CTYPE|LC_MESSAGES|locale:' | tr '\n' ' ')
        # shellcheck disable=SC2086
        charmap=$($unset_locale $environment /usr/bin/locale charmap 2> /dev/null | tr -d '\n')
        echo "$1 | env '$environment' | locale: $utility charmap=$charmap | jvm: $runtime | tools: $verdict" | tee -a "$out/record.txt"
        # a character set that the tools have no line for
        if test -n "$charmap" && ! grep -q "^$charmap " fpp/src/macos_codesets.txt; then
            echo "UNLISTED: the character set $charmap of '$environment' is not in fpp/src/macos_codesets.txt" | tee -a "$out/record.txt"
            unlisted=$((unlisted + 1))
        fi
    done 3< "$out/environments"
}

# the environments: those listed, and a locale of each character set that
# the system has
{
    cat << 'ENVIRONMENTS'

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
LC_ALL=ja_JP.eucJP
LC_ALL=en_US
LC_ALL=fr_FR
LC_ALL=de_DE
LC_ALL=ja_JP
LC_ALL=zh_CN
LC_ALL=ko_KR
LC_ALL=ru_RU
LC_ALL=C.UTF-8
LC_ALL=en_US.US-ASCII
LC_ALL=en_US.ISO8859-15
LC_ALL=de_DE@euro
LC_ALL=de_DE.ISO8859-15@euro
LC_ALL=ja_JP.SJIS
LC_ALL=zh_CN.GB2312
LC_ALL=zh_CN.GBK
LC_ALL=zh_TW.Big5
LC_ALL=ru_RU.KOI8-R
LC_ALL=ru_RU.CP1251
LC_ALL=en_US.utf8
LC_ALL=en_US.UTF8
LC_ALL=en_US.iso88591
LC_ALL=en
LC_ALL=ja
LANG=en_US
LANG=fr_FR
LANG=de_DE
LANG=ja_JP
LANG=zh_CN
LANG=C.UTF-8
LANG=en_US.US-ASCII
LANG=de_DE@euro
LC_CTYPE=en_US
LC_CTYPE=fr_FR
LC_CTYPE=de_DE
LC_CTYPE=ja_JP
LC_CTYPE=zh_CN
LC_CTYPE=C.UTF-8
LC_CTYPE=en_US.US-ASCII
LC_CTYPE=de_DE@euro
LANG=en_US.UTF-8 LC_CTYPE=en_US
LANG=en_US LC_CTYPE=en_US.UTF-8
LANG=en_US LC_ALL=C
LC_MESSAGES=en_US
LANG=en
LANG=xx_YY
LANG=en_US.utf8
LANG=en_US@euro
LANG=xx_YY@zz
LANG=de_DE.UTF-8@euro
LANG=de_DE.ISO8859-15@euro
LANG=de_DE@euro LC_ALL=C
LANG=de_DE@euro LC_CTYPE=C
LANG=de_DE@euro LC_MESSAGES=C
LANG=de_DE@euro LC_MESSAGES=fr_FR
LANG=de_DE LC_ALL=C
LANG=de_DE LC_CTYPE=C
LANG=xx_YY LC_ALL=C
LANG=de_DE LC_MESSAGES=fr_FR
LANG=de_DE LC_MESSAGES=C
LC_MESSAGES=de_DE LC_CTYPE=en_US.UTF-8
LC_MESSAGES=de_DE LC_CTYPE=C
LC_ALL=de_DE.UTF-8
LC_ALL=en_US LANG=de_DE.UTF-8
LANG=de_DE@euro LC_CTYPE=en_US.UTF-8
LANG=de_DE@euro LC_CTYPE=POSIX
LANG=xx_YY.UTF-8@euro
LANG=de_DE.KOI8-R@euro
LANG=de_DE.utf8@euro
LANG=de_DE@EURO
LC_MESSAGES=de_DE LC_CTYPE=POSIX
LC_MESSAGES=de_DE LC_CTYPE=xx_YY
LC_MESSAGES=de_DE LC_CTYPE=en_US
ENVIRONMENTS
    /usr/bin/locale -a | awk -F . 'NF == 2 && !seen[$2]++ { print "LC_ALL=" $0 }'
} | awk '!seen[$0]++' > "$out/environments"
echo "$(wc -l < "$out/environments" | tr -d ' ') environments" | tee -a "$out/record.txt"

measure "as found"
# set_locale REGION|absent; set_languages absent|empty|string|VALUES...:
# status 1 if the state cannot be made, or is not what `defaults` reads
set_locale() {
    if test "$1" = absent; then settings_remove AppleLocale
    else defaults write -g AppleLocale "$1" && test "$(settings_show AppleLocale)" = "$1"
    fi
}
# set_text: `AppleLanguages` is a text and no list. Measured on macOS
# 26.6.2: `defaults write -string` leaves a list there, and a text that is
# written into the file is not a setting for `defaults read`; so the text
# is written into the file, and what `defaults` reads then is recorded
set_text() {
    defaults write -g AppleLanguages -string en
    test "$(defaults read-type -g AppleLanguages 2> /dev/null)" != "Type is string" || return 0
    settings_remove AppleLanguages || return 1
    for settings_file in "$settings_user/.GlobalPreferences.plist" "$settings_user/.GlobalPreferences_m.plist"; do
        test -f "$settings_file" || continue
        /usr/libexec/PlistBuddy -c "Add :AppleLanguages string en" "$settings_file" || return 1
    done
    killall cfprefsd 2> /dev/null
    sleep 1
    test "$(/usr/libexec/PlistBuddy -c "Print :AppleLanguages" "$settings_user/.GlobalPreferences.plist" 2> /dev/null)" = en
}
set_languages() {
    case "$1" in
        absent) settings_remove AppleLanguages ;;
        empty) defaults write -g AppleLanguages -array && test "$(settings_show AppleLanguages)" = "()" ;;
        # no list: a text. Without `-string` the utility keeps a list
        string) set_text ;;
        *) defaults write -g AppleLanguages -array "$@" && test "$(settings_show AppleLanguages | tr -d '"')" = "($(echo "$*" | tr ' ' ','))" ;;
    esac
}
for region in absent en_US fr_FR; do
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

echo "$cases cases, $differences differences between the reference and the tools, $declared declared (3 in each state with an empty list), $unlisted character sets that are not listed" | tee -a "$out/record.txt"
test "$differences" = 0 && test "$unlisted" = 0
