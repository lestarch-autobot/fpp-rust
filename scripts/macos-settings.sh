# Sourced by scripts/macos-languages.sh and scripts/macos-streams.sh: the
# global settings `AppleLanguages` and `AppleLocale` of the user of macOS
# are recorded, removed where a measurement needs none, and put back as
# they were: a setting that was absent is absent again.
#
#   settings_record DIRECTORY   # once, before the first change
#   settings_remove KEY         # status 0 if the setting is gone
#   settings_restore            # status 0 if both are as recorded
#
# Where the settings are: `defaults read -g` shows the file
# `.GlobalPreferences.plist` of the user and, on newer systems, also
# `.GlobalPreferences_m.plist`, which `defaults delete -g` does not change.

settings_directory=$HOME/Library/Preferences
settings_files=".GlobalPreferences.plist .GlobalPreferences_m.plist"

# settings_show KEY: the setting on one line, or `(absent)`
settings_show() {
    defaults read -g "$1" 2> /dev/null | tr -d '\n ' || true
    defaults read -g "$1" > /dev/null 2>&1 || printf '(absent)'
}

settings_record() {
    settings_copies=${1:?}
    mkdir -p "$settings_copies" || return 1
    languages_before=$(defaults read -g AppleLanguages 2> /dev/null)
    languages_set=$?
    locale_before=$(defaults read -g AppleLocale 2> /dev/null)
    locale_set=$?
    for settings_file in $settings_files; do
        rm -f "$settings_copies/$settings_file"
        test ! -f "$settings_directory/$settings_file" \
            || cp -p "$settings_directory/$settings_file" "$settings_copies/$settings_file" || return 1
    done
    echo "before: AppleLanguages=$(settings_show AppleLanguages) AppleLocale=$(settings_show AppleLocale)"
}

settings_remove() {
    defaults delete -g "${1:?}" 2> /dev/null
    defaults read -g "$1" > /dev/null 2>&1 || return 0
    defaults delete NSGlobalDomain "$1" 2> /dev/null
    defaults read -g "$1" > /dev/null 2>&1 || return 0
    for settings_file in $settings_files; do
        test -f "$settings_directory/$settings_file" || continue
        defaults delete "$settings_directory/${settings_file%.plist}" "$1" 2> /dev/null
        /usr/libexec/PlistBuddy -c "Delete :$1" "$settings_directory/$settings_file" > /dev/null 2>&1
    done
    killall cfprefsd 2> /dev/null
    sleep 1
    ! defaults read -g "$1" > /dev/null 2>&1
}

# settings_same KEY WAS_SET BEFORE: whether the setting is as recorded
settings_same() {
    settings_now=$(defaults read -g "$1" 2> /dev/null)
    settings_status=$?
    if test "$2" = 0; then
        test "$settings_status" = 0 && test "$settings_now" = "$3"
    else
        test "$settings_status" != 0
    fi
}

settings_restore() {
    if test "$languages_set" = 0; then defaults write -g AppleLanguages "$languages_before"
    else settings_remove AppleLanguages
    fi
    if test "$locale_set" = 0; then defaults write -g AppleLocale "$locale_before"
    else settings_remove AppleLocale
    fi
    if ! settings_same AppleLanguages "$languages_set" "$languages_before" \
        || ! settings_same AppleLocale "$locale_set" "$locale_before"; then
        # the files as they were, read again by the daemon of the settings
        for settings_file in $settings_files; do
            if test -f "$settings_copies/$settings_file"; then
                cp -p "$settings_copies/$settings_file" "$settings_directory/$settings_file"
            else
                rm -f "$settings_directory/$settings_file"
            fi
        done
        killall cfprefsd 2> /dev/null
        sleep 2
    fi
    echo "restored: AppleLanguages=$(settings_show AppleLanguages) AppleLocale=$(settings_show AppleLocale)"
    if settings_same AppleLanguages "$languages_set" "$languages_before" \
        && settings_same AppleLocale "$locale_set" "$locale_before"; then
        return 0
    fi
    echo "NOT RESTORED: the settings are not as they were; the files as they were are in $settings_copies" >&2
    return 1
}
