#!/bin/bash
# On macOS: what the Java runtime of the reference takes for its default
# locale, and with it for upper case, from the settings of the user (the
# preferred languages `AppleLanguages` and the region `AppleLocale` of the
# global preferences) and from the environment; and whether the tools have
# the same upper case. The settings are those of the user that runs this
# (a runner of CI); they are put back at the end.
#
#   scripts/macos-languages.sh           # record, and fail where the tools differ
#
# Needs the reference tools (scripts/fetch-reference.sh), a release build
# and a JDK (FPP_REF_JAVA, JAVA_HOME or PATH).
set -u
cd "$(dirname "$0")/.." || exit 2
test "$(uname -s)" = Darwin || { echo "macOS only" >&2; exit 2; }
if test -n "${FPP_REF_JAVA:-}"; then java=$FPP_REF_JAVA
elif test -n "${JAVA_HOME:-}"; then java=$JAVA_HOME/bin/java
else java=java
fi
if test "$java" = java; then javac=javac; else javac=$(dirname "$java")/javac; fi
out=target/macos-languages
mkdir -p "$out"
"${FPP_JAVAC:-$javac}" -d "$out" scripts/jdk-probe/LanguageProbe.java || exit 2

# a parameter `pin` and a command of the name of its command: an error
# unless the upper case of `pin` has a dotted I
cat > "$out/case.fpp" <<'MODEL'
module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port PrmGet
  port PrmSet
}
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param get port prmGetOut
  param set port prmSetOut
  param pin: U32
  sync command PIN_PRM_SET
}
MODEL

languages_before=$(defaults read -g AppleLanguages 2> /dev/null)
languages_set=$?
locale_before=$(defaults read -g AppleLocale 2> /dev/null)
locale_set=$?
restore() {
    if test "$languages_set" = 0; then defaults write -g AppleLanguages "$languages_before"
    else defaults delete -g AppleLanguages 2> /dev/null
    fi
    if test "$locale_set" = 0; then defaults write -g AppleLocale "$locale_before"
    else defaults delete -g AppleLocale 2> /dev/null
    fi
    echo "restored: AppleLanguages=$(defaults read -g AppleLanguages 2>&1 | tr -d '\n ') AppleLocale=$(defaults read -g AppleLocale 2>&1)"
}
trap restore EXIT
echo "before: AppleLanguages=$(echo "$languages_before" | tr -d '\n ') AppleLocale=$locale_before"

differences=0
# measure NAME: in the settings of now, in each environment
# (and in those of MORE_ENVIRONMENTS, a line each)
measure() {
    echo "$1: defaults read -g AppleLanguages: $(defaults read -g AppleLanguages 2>&1 | tr -d '\n '), AppleLocale: $(defaults read -g AppleLocale 2>&1 | tr -d '\n')"
    printf '%s\n' "" "LANG=en_US.UTF-8" "LC_ALL=tr_TR.UTF-8" "LANG=tr_TR.UTF-8" "LC_ALL=C" "LC_ALL=lt_LT.UTF-8" > "$out/environments"
    printf '%s' "${MORE_ENVIRONMENTS:-}" >> "$out/environments"
    while IFS= read -r environment <&3; do
        # shellcheck disable=SC2086
        runtime=$(env -u LANG -u LC_ALL -u LC_CTYPE -u LC_MESSAGES -u JDK_JAVA_OPTIONS $environment \
            "$java" -XX:-UsePerfData -cp "$out" LanguageProbe 2>&1)
        # shellcheck disable=SC2086
        env -u LANG -u LC_ALL -u LC_CTYPE -u LC_MESSAGES -u JDK_JAVA_OPTIONS $environment \
            target/reference/bin/fpp-check "$out/case.fpp" > "$out/scala.txt" 2>&1
        scala=$?
        # shellcheck disable=SC2086
        env -u LANG -u LC_ALL -u LC_CTYPE -u LC_MESSAGES $environment \
            target/release/fpp-check "$out/case.fpp" > "$out/rust.txt" 2>&1
        rust=$?
        verdict=same
        if test "$scala" != "$rust" || ! cmp -s "$out/scala.txt" "$out/rust.txt"; then
            verdict=DIFFERENT
            differences=$((differences + 1))
        fi
        # shellcheck disable=SC2086
        utility=$(env -u LANG -u LC_ALL -u LC_CTYPE -u LC_MESSAGES $environment /usr/bin/locale 2>&1 | grep -E 'LC_MESSAGES|LC_CTYPE|locale:' | tr '\n' ' ')
        echo "$1 | env '$environment' | locale: $utility | $runtime | fpp-check: scala $scala, rust $rust, $verdict"
    done 3< "$out/environments"
}

measure "as found"
for languages in tr-TR tr az az-AZ az-Latn-AZ az-Cyrl-AZ lt lt-LT en en-US en-TR "en tr-TR" "tr-TR en" \
    TR tr_TR tr-Latn tr-u-nu-latn fr-TR; do
    # shellcheck disable=SC2086
    defaults write -g AppleLanguages -array $languages
    measure "AppleLanguages=($languages)"
done
# the region alone
defaults write -g AppleLanguages -array en
for region in tr_TR en_TR az_AZ en_US; do
    defaults write -g AppleLocale "$region"
    measure "AppleLanguages=(en) AppleLocale=$region"
done
defaults write -g AppleLanguages -array tr-TR
defaults write -g AppleLocale en_US
measure "AppleLanguages=(tr-TR) AppleLocale=en_US"

# remove KEY: the setting is gone (the utility refuses on some systems)
remove() {
    defaults delete -g "$1" 2> /dev/null
    defaults read -g "$1" > /dev/null 2>&1 || return 0
    defaults delete NSGlobalDomain "$1" 2> /dev/null
    defaults read -g "$1" > /dev/null 2>&1 || return 0
    /usr/libexec/PlistBuddy -c "Delete :$1" "$HOME/Library/Preferences/.GlobalPreferences.plist"
    killall cfprefsd 2> /dev/null
    sleep 1
    ! defaults read -g "$1" > /dev/null 2>&1
}
# no languages at all: the region, or nothing
if remove AppleLanguages; then
    for region in tr_TR en_US; do
        defaults write -g AppleLocale "$region"
        measure "no AppleLanguages, AppleLocale=$region"
    done
    if remove AppleLocale; then
        measure "no AppleLanguages, no AppleLocale"
    else
        echo "NOT MEASURED: no AppleLanguages, no AppleLocale (the setting cannot be removed)"
    fi
else
    echo "NOT MEASURED: no AppleLanguages (the setting cannot be removed)"
fi
# an empty list: the environment decides; which variable, and must the
# locale be one of the system?
MORE_ENVIRONMENTS='LC_MESSAGES=tr_TR.UTF-8
LC_CTYPE=tr_TR.UTF-8
LC_ALL=en_US.UTF-8 LC_MESSAGES=tr_TR.UTF-8
LC_MESSAGES=en_US.UTF-8 LANG=tr_TR.UTF-8
LC_CTYPE=en_US.UTF-8 LANG=tr_TR.UTF-8
LC_ALL=tr_XX.UTF-8
LC_ALL=tr
LC_ALL=TR_TR
LC_ALL=az_AZ.UTF-8
LC_ALL=tr_TR.ISO8859-9
LANG=tr_TR
LC_ALL=tr_TR.FOO
LC_ALL=tr@x
LC_COLLATE=tr_TR.UTF-8
LC_TIME=nonesuch LANG=tr_TR.UTF-8
LC_MESSAGES=tr_TR.UTF-8 LANG=en_US.UTF-8
LC_MESSAGES=tr_TR.UTF-8 LANG=C
LC_MESSAGES=tr_TR.UTF-8 LC_CTYPE=en_US.UTF-8
LC_MESSAGES=tr_TR.UTF-8 LC_CTYPE=tr_TR.UTF-8
LC_MESSAGES=tr_TR
LC_MESSAGES=tr_TR.ISO8859-9
LC_MESSAGES=lt_LT.UTF-8
LC_MESSAGES=en_US.UTF-8
LC_MESSAGES=nonesuch LANG=tr_TR.UTF-8
LC_CTYPE=nonesuch LANG=tr_TR.UTF-8
LANG=tr_TR.UTF-8 LC_ALL=C
LANG=az_AZ
LANG=az_Latn_AZ.UTF-8
'
defaults write -g AppleLanguages -array
measure "AppleLanguages=()"
defaults write -g AppleLanguages tr-TR
measure "AppleLanguages=tr-TR, not a list"
MORE_ENVIRONMENTS=

# the cost of asking for the settings: 200 runs of fpp-check each, on a
# model that has no `i` to convert (nothing is asked), on the model above
# with a preferred language (`defaults`) and with none (`defaults`, `locale`)
sed 's/pin/pan/; s/PIN/PAN/' "$out/case.fpp" > "$out/no-i.fpp"
cost() {
    start=$(perl -MTime::HiRes=time -e 'printf "%.6f", time')
    for _ in $(seq 200); do
        LANG=tr_TR.UTF-8 "${@:2}" > /dev/null 2>&1
    done
    perl -MTime::HiRes=time -e 'printf "cost | %s: %.2f ms a run\n", $ARGV[0], (time - $ARGV[1]) * 5' "$1" "$start"
}
defaults write -g AppleLanguages -array tr-TR
cost "fpp-check, nothing asked" target/release/fpp-check "$out/no-i.fpp"
cost "fpp-check, preferred language tr-TR" target/release/fpp-check "$out/case.fpp"
cost "defaults read -g AppleLanguages alone" /usr/bin/defaults read -g AppleLanguages
defaults write -g AppleLanguages -array
cost "fpp-check, no preferred language" target/release/fpp-check "$out/case.fpp"

echo "$differences differences between the reference and the tools"
test "$differences" = 0
