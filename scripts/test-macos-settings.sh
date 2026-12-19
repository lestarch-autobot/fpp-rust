#!/bin/bash
# Tests scripts/macos-settings.sh and scripts/macos-in-state.sh on any
# system, with stand-ins for the utilities of macOS (`defaults` keeps the
# settings in a file of a scratch home; the settings of this system are
# not read or changed): a run inside another is refused and changes
# nothing, the outer one restores the start; `settings_remove` does not
# take a recording that another run left, named in the environment.
set -u
cd "$(dirname "$0")/.." || exit 2
scratch=target/test-macos-settings
scripts/remove-tree.sh "$scratch" || exit 2
mkdir -p "$scratch/bin" "$scratch/home/Library/Preferences" || exit 2
scratch=$(cd "$scratch" && pwd)
settings=$scratch/home/Library/Preferences/.GlobalPreferences.plist

# defaults read|write|delete -g KEY ...: one line `KEY<TAB>value` per setting
cat > "$scratch/bin/defaults" <<'STUB'
#!/bin/bash
file=$HOME/Library/Preferences/.GlobalPreferences.plist
action=$1 key=$3
shift 3
case "$action" in
    read) awk -F '\t' -v key="$key" '$1 == key { print $2; found = 1 } END { exit !found }' "$file" ;;
    write | delete)
        awk -F '\t' -v key="$key" '$1 != key' "$file" > "$file.new"
        if test "$action" = write; then
            shift
            if test $# = 0; then printf '%s\t()\n' "$key"; else printf '%s\t("%s")\n' "$key" "$1"; fi >> "$file.new"
        fi
        mv "$file.new" "$file" ;;
esac
STUB
printf '#!/bin/sh\necho Darwin\n' > "$scratch/bin/uname"
for utility in killall sudo sleep; do printf '#!/bin/sh\nexit 1\n' > "$scratch/bin/$utility"; done
chmod +x "$scratch"/bin/*
export HOME=$scratch/home PATH=$scratch/bin:$PATH
unset FPP_MACOS_SETTINGS_RECORDED settings_copies

failures=0
check() { # check NAME WANTED FOUND
    if test "$2" = "$3"; then echo "PASSED $1"; else echo "FAILED $1: expected '$2', found '$3'"; failures=$((failures + 1)); fi
}
start() { printf 'Other\tkept\n%s' "$1" > "$settings"; cp "$settings" "$scratch/start"; }
restored() { if cmp -s "$settings" "$scratch/start"; then echo restored; else echo "changed: $(tr '\t\n' '= ' < "$settings")"; fi; }

start ""
state=$(scripts/macos-in-state.sh de-DE defaults read -g AppleLanguages 2> "$scratch/stderr")
check "a run in a state: status" 0 $?
check "a run in a state: the command sees the state" '("de-DE")' "$(echo "$state" | grep -F 'de-DE")')"
check "a run in a state: restored" restored "$(restored)"

start "$(printf 'AppleLanguages\t("fr-FR")')"
scripts/macos-in-state.sh absent defaults read -g AppleLanguages > "$scratch/stdout" 2>&1
check "the state without the setting: status of the command" 1 $?
check "the state without the setting: restored" restored "$(restored)"

start ""
scripts/macos-in-state.sh de-DE scripts/macos-in-state.sh absent touch "$scratch/ran" > "$scratch/stdout" 2> "$scratch/stderr"
check "a run inside another: status" 2 $?
check "a run inside another: the command is not run" absent "$(test -e "$scratch/ran" && echo ran || echo absent)"
check "a run inside another: said" 1 "$(grep -c 'cannot run inside another' "$scratch/stderr")"
check "a run inside another: the outer one restores the start" restored "$(restored)"
check "a run inside another: nothing is said to be not restored" 0 "$(grep -c 'NOT RESTORED' "$scratch/stderr")"

# the recording that the runs above left, named in the environment
start "$(printf 'AppleLanguages\t()')"
test -f target/macos-in-state/settings/files || { echo "FAILED no recording was left"; failures=$((failures + 1)); }
settings_copies=target/macos-in-state/settings bash -c '. scripts/macos-settings.sh; settings_remove AppleLanguages' 2> "$scratch/stderr"
check "a recording of another run: status" 2 $?
check "a recording of another run: said" 1 "$(grep -c 'are not recorded' "$scratch/stderr")"
check "a recording of another run: nothing changed" restored "$(restored)"

test "$failures" = 0 || { echo "$failures failed"; exit 1; }
echo "all passed"
