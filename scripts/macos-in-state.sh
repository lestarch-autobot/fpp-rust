#!/bin/bash
# On macOS: run a command with the preferred languages of the user
# (`AppleLanguages`) in a given state, and put every file of settings back
# as it was, byte for byte (scripts/macos-settings.sh); so no state has to
# be made or removed by hand.
#
#   scripts/macos-in-state.sh empty COMMAND...     # an empty list: ()
#   scripts/macos-in-state.sh absent COMMAND...    # no setting
#   scripts/macos-in-state.sh de-DE COMMAND...     # a list of that language
#
# Exit status: that of the command; 1 if the settings are not as they
# were; 2 if the state cannot be made (the command is not run then).
set -u
cd "$(dirname "$0")/.." || exit 2
test "$(uname -s)" = Darwin || { echo "macOS only" >&2; exit 2; }
test $# -ge 2 || { echo "usage: $0 empty|absent|LANGUAGE COMMAND..." >&2; exit 2; }
state=$1
shift
mkdir -p target/macos-in-state || exit 2

. scripts/macos-settings.sh
settings_record target/macos-in-state/settings || exit 2
finish() {
    status=$?
    settings_restore || exit 1
    exit "$status"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

case "$state" in
    absent) settings_remove AppleLanguages && wanted="(absent)" ;;
    empty) defaults write -g AppleLanguages -array && wanted="()" ;;
    *) defaults write -g AppleLanguages -array "$state" && wanted="($state)" ;;
esac || exit 2
sleep 1
found=$(settings_show AppleLanguages | tr -d '"')
test "$found" = "$wanted" || { echo "the state cannot be made: AppleLanguages=$found" >&2; exit 2; }
echo "in the state: AppleLanguages=$found AppleLocale=$(settings_show AppleLocale)"
"$@"
