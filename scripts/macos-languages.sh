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
cargo build --release -p fpp --example languages-probe || exit 2
probe=target/release/examples/languages-probe
preferences=$HOME/Library/Preferences/.GlobalPreferences.plist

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
    defaults -currentHost delete -g AppleLanguages 2> /dev/null
    rm -f "$HOME"/Library/Preferences/ByHost/.GlobalPreferences.00000000-0000-0000-0000-000000000000.plist
    if test -n "${system_set:-}"; then
        if test "$system_set" = 0; then sudo defaults write /Library/Preferences/.GlobalPreferences AppleLanguages "$system_before"
        else sudo defaults delete /Library/Preferences/.GlobalPreferences AppleLanguages 2> /dev/null
        fi
    fi
    test -z "${managed:-}" || sudo rm -f "$managed"
    echo "restored: AppleLanguages=$(defaults read -g AppleLanguages 2>&1 | tr -d '\n ') AppleLocale=$(defaults read -g AppleLocale 2>&1)"
}
trap restore EXIT
echo "before: AppleLanguages=$(echo "$languages_before" | tr -d '\n ') AppleLocale=$locale_before"

differences=0
now() { perl -MTime::HiRes=time -e 'printf "%d", time * 1000'; }
# settle: wait until the file of the settings says what `defaults` does
# (the daemon of the preferences writes the file); the delay is recorded
late=0
longest=0
settle() {
    test -z "${OTHER_DOMAIN:-}" || return 0
    start=$(now)
    while true; do
        answer=$("$probe" "$preferences" | tr '\n' ' ')
        delay=$(($(now) - start))
        of_file=${answer#file=}
        test "${of_file% defaults=*}" = "$(echo "${answer#*defaults=}" | tr -d ' ')" && break
        if test "$delay" -gt 20000; then
            echo "settle | NOT SETTLED after $delay ms: $answer ($(file -b "$preferences"))"
            first_answer=
            return 1
        fi
        first_answer=${first_answer:-$answer}
        sleep 0.02
    done
    # the first probe itself takes the time of a run of `defaults`
    if test -n "${first_answer:-}"; then
        late=$((late + 1))
        test "$delay" -le "$longest" || longest=$delay
        echo "settle | LATE: the file agreed after $delay ms; first $first_answer"
    else
        echo "settle | the file agreed at once: $answer($(file -b "$preferences"))"
    fi
    first_answer=
}
# measure NAME: in the settings of now, in each environment
# (and in those of MORE_ENVIRONMENTS, a line each)
measure() {
    settle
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
        # declared: the runtime does not take the home directory from HOME,
        # the tools do; so they follow the file of settings planted there
        case "$environment" in
            "HOME=$PWD/$out/home"*)
                if test "$rust" = 0; then
                    test "$verdict" = same || differences=$((differences - 1))
                    verdict="DECLARED (the tools read the settings below HOME): $verdict"
                else
                    test "$verdict" = DIFFERENT || differences=$((differences + 1))
                    verdict="DIFFERENT (the tools did not read the settings below HOME)"
                fi ;;
        esac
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

# other places of settings: of this host only, of every user, managed; and
# another home directory. Each with tr-TR where the user has en
OTHER_DOMAIN=yes
defaults write -g AppleLanguages -array en
OTHER_DOMAIN='' settle
defaults -currentHost write -g AppleLanguages -array tr-TR
sleep 1
echo "other | this host: defaults read -g: $(defaults read -g AppleLanguages 2>&1 | tr -d '\n '); -currentHost: $(defaults -currentHost read -g AppleLanguages 2>&1 | tr -d '\n '); files: $(echo "$HOME"/Library/Preferences/ByHost/.Global*)"
measure "this host (tr-TR), user (en)"
# the file of another host next to it, with lt
other_host=$HOME/Library/Preferences/ByHost/.GlobalPreferences.00000000-0000-0000-0000-000000000000.plist
printf '%s' '<plist version="1.0"><dict><key>AppleLanguages</key><array><string>lt</string></array></dict></plist>' > "$other_host"
measure "this host (tr-TR), another host (lt), user (en)"
defaults -currentHost delete -g AppleLanguages
sleep 1
echo "other | this host, deleted: $(defaults -currentHost read -g AppleLanguages 2>&1 | tr -d '\n '); files: $(echo "$HOME"/Library/Preferences/ByHost/.Global*)"
printf '%s' '<plist version="1.0"><dict><key>AppleLanguages</key><array><string>tr-TR</string></array></dict></plist>' > "$other_host"
measure "another host (tr-TR), user (en)"
rm -f "$other_host"
system_before=$(defaults read /Library/Preferences/.GlobalPreferences AppleLanguages 2> /dev/null)
system_set=$?
echo "other | every user, as found: $(echo "$system_before" | tr -d '\n ') (status $system_set)"
if sudo -n true 2> /dev/null; then
    sudo defaults write /Library/Preferences/.GlobalPreferences AppleLanguages -array tr-TR
    sleep 1
    measure "every user (tr-TR), user (en)"
    if test "$system_set" = 0; then sudo defaults write /Library/Preferences/.GlobalPreferences AppleLanguages "$system_before"
    else sudo defaults delete /Library/Preferences/.GlobalPreferences AppleLanguages
    fi
    managed="/Library/Managed Preferences/$(id -un)/.GlobalPreferences.plist"
    sudo mkdir -p "$(dirname "$managed")"
    printf '%s' '<plist version="1.0"><dict><key>AppleLanguages</key><array><string>tr-TR</string></array></dict></plist>' \
        | sudo tee "$managed" > /dev/null
    sudo plutil -convert binary1 "$managed"
    sudo chmod 644 "$managed"
    sudo killall cfprefsd 2> /dev/null
    sleep 2
    echo "other | managed: defaults read -g: $(defaults read -g AppleLanguages 2>&1 | tr -d '\n ')"
    measure "managed (tr-TR), user (en)"
    sudo rm -f "$managed"
    managed=
    sudo killall cfprefsd 2> /dev/null
    sleep 2
else
    echo "NOT MEASURED: the settings of every user, managed settings (no sudo)"
fi
# another home directory: without the file, and with one of tr-TR
mkdir -p "$out/home/Library/Preferences" "$out/empty"
printf '%s' '<plist version="1.0"><dict><key>AppleLanguages</key><array><string>tr-TR</string></array></dict></plist>' \
    > "$out/home/Library/Preferences/.GlobalPreferences.plist"
MORE_ENVIRONMENTS="HOME=$PWD/$out/empty
HOME=$PWD/$out/home
HOME=$PWD/$out/home LANG=en_US.UTF-8
"
measure "user (en), another home"
defaults write -g AppleLanguages -array tr-TR
OTHER_DOMAIN='' settle
measure "user (tr-TR), another home"
MORE_ENVIRONMENTS=
OTHER_DOMAIN=

# the form of the file after each kind of write
defaults write -g AppleLanguages -array tr-TR
settle
plutil -convert xml1 "$preferences" && echo "form | converted to XML: $(file -b "$preferences")"
"$probe" "$preferences" | tr '\n' ' '; echo
measure "AppleLanguages=(tr-TR), the file in XML"
defaults write -g AppleLanguages -array en
measure "AppleLanguages=(en), written after the file was XML"

# the cost of reading the settings: fpp-check on a model that has no `i` to
# convert (nothing is read), on the model above with a preferred language
# (the file is read), and with a home directory that has no file
# (`defaults` is asked); the runs alternate, 300 each
sed 's/pin/pan/; s/PIN/PAN/' "$out/case.fpp" > "$out/no-i.fpp"
defaults write -g AppleLanguages -array tr-TR
settle
perl -MTime::HiRes=time -e '
    my ($home, @runs) = @ARGV;
    my @names = ("nothing read", "the file read", "no file, defaults asked");
    my @total = (0, 0, 0);
    for my $round (1 .. 300) {
        for my $case (0 .. 2) {
            local $ENV{HOME} = $case == 2 ? $home : $ENV{HOME};
            my $start = time;
            system("LANG=tr_TR.UTF-8 $runs[$case == 0 ? 0 : 1] > /dev/null 2>&1");
            $total[$case] += time - $start;
        }
    }
    printf "cost | fpp-check, %s: %.2f ms a run\n", $names[$_], $total[$_] / 0.3 for 0 .. 2;
    my $more = ($total[1] - $total[0]) / 0.3;
    printf "cost | reading the file: %.2f ms a run more (target: within 1 ms)\n", $more;
    exit($more > 1 ? 1 : 0);
' "$PWD/$out/empty" "target/release/fpp-check $out/no-i.fpp" "target/release/fpp-check $out/case.fpp"
cost=$?
defaults write -g AppleLanguages -array
settle
echo "settle | $late writes after which the file was late, the longest delay $longest ms"
test "$cost" = 0 || { echo "the file costs more than 1 ms a run"; differences=$((differences + 1)); }

echo "$differences differences between the reference and the tools"
test "$differences" = 0
