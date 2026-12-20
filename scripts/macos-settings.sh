# shellcheck shell=bash
# Sourced by scripts/macos-languages.sh and scripts/macos-streams.sh (bash):
# the settings of macOS that these scripts change are recorded, removed
# where a measurement needs none, and put back as they were, byte for
# byte; a run fails if anything that they touch is not as it was.
#
#   settings_record DIRECTORY   # once, before the first change
#   settings_remove KEY         # status 0 if the global setting is gone
#   settings_restore            # status 0 if everything is as recorded
#
# scripts/macos-in-state.sh runs a command in a state of the settings and
# puts them back with these.
#
# What they touch: the global settings `AppleLanguages` and `AppleLocale`
# of the user, in `.GlobalPreferences.plist` and, on newer systems,
# `.GlobalPreferences_m.plist` (which `defaults delete -g` does not change,
# and where the system adds `Sig_` keys on a write); the global settings
# of the user on a host (`ByHost`), of every user (`/Library/Preferences`)
# and the managed ones of the user (`/Library/Managed Preferences`), the
# last two with `sudo` and only by scripts/macos-languages.sh.
#
# The files are put back as they were at the start: a change that
# something else made to them during the run is lost.
#
# One recording at a time: `settings_record` exports
# `FPP_MACOS_SETTINGS_RECORDED` and refuses (status 2, nothing changed)
# where it is set, so a script that records cannot run inside another (the
# inner one would record the state that the outer one made, in the same
# directory, and the files of the start would be lost). A recording is
# that of this shell only: `settings_copies` of the environment is
# dropped when this file is read, so `settings_remove` cannot take a
# recording that an earlier run left for its own.
unset settings_copies

settings_user=$HOME/Library/Preferences
settings_system=/Library/Preferences/.GlobalPreferences.plist
settings_managed_directory="/Library/Managed Preferences"
settings_managed="$settings_managed_directory/$(id -un)/.GlobalPreferences.plist"

# settings_show KEY: the setting on one line, or `(absent)`
settings_show() {
    if defaults read -g "$1" > /dev/null 2>&1; then defaults read -g "$1" | tr -d '\n '
    else printf '(absent)'
    fi
}

# settings_files: the files of settings that are there or were recorded
settings_files() {
    {
        printf '%s\n' "$settings_user/.GlobalPreferences.plist" "$settings_user/.GlobalPreferences_m.plist" \
            "$settings_system" "$settings_managed"
        ls "$settings_user"/ByHost/.GlobalPreferences.*.plist 2> /dev/null
        test ! -f "${settings_copies:-}/files" || cut -f 2- "$settings_copies/files"
    } | sort -u
}

# settings_sudo COMMAND...: with `sudo` if it asks for no password
settings_sudo() {
    if sudo -n true 2> /dev/null; then sudo "$@"; else "$@"; fi
}

# settings_daemon: the daemon of the settings reads the files again
settings_daemon() {
    killall cfprefsd 2> /dev/null
    settings_sudo killall cfprefsd 2> /dev/null
    sleep 2
}

settings_record() {
    if test -n "${FPP_MACOS_SETTINGS_RECORDED:-}"; then
        echo "settings_record: the settings are recorded already, in $FPP_MACOS_SETTINGS_RECORDED: a script that changes the settings cannot run inside another (nothing is changed)" >&2
        return 2
    fi
    settings_copies=${1:?}
    mkdir -p "$settings_copies" || return 1
    rm -f "$settings_copies"/files "$settings_copies"/copy-*
    languages_before=$(defaults read -g AppleLanguages 2> /dev/null)
    languages_set=$?
    locale_before=$(defaults read -g AppleLocale 2> /dev/null)
    locale_set=$?
    # a line `copy<TAB>file` for each file that is there, and its copy
    settings_count=0
    settings_files > "$settings_copies/candidates"
    while IFS= read -r settings_file; do
        test -f "$settings_file" || continue
        settings_count=$((settings_count + 1))
        cp -p "$settings_file" "$settings_copies/copy-$settings_count" || return 1
        printf 'copy-%s\t%s\n' "$settings_count" "$settings_file" >> "$settings_copies/files"
    done < "$settings_copies/candidates"
    touch "$settings_copies/files"
    # the directories that scripts/macos-languages.sh makes
    : > "$settings_copies/directories"
    for settings_made in "$settings_managed_directory" "$(dirname "$settings_managed")"; do
        test -d "$settings_made" || printf '%s\n' "$settings_made" >> "$settings_copies/directories"
    done
    export FPP_MACOS_SETTINGS_RECORDED=$settings_copies
    echo "before: AppleLanguages=$(settings_show AppleLanguages) AppleLocale=$(settings_show AppleLocale); $settings_count files of settings"
}

# settings_in_file KEY FILE: status 0 if FILE has KEY
settings_in_file() {
    /usr/libexec/PlistBuddy -c "Print :$1" "$2" > /dev/null 2>&1
}

# The setting is removed for `defaults` and from both files of the user,
# with its `Sig_` key. Measured on macOS 26.6.2: `defaults delete -g` may
# fail ("Domain not found") and leave the setting, and a text that was
# written into the file where the system wants a list is no setting for
# `defaults` and stays in the file; so the files are edited. The editor
# writes XML: a file is then put into the form that it had when the
# settings were recorded. Without a record that form is not known
# (`defaults write` makes an XML file binary), so the function refuses:
# status 2 and nothing changed.
settings_remove() {
    if test ! -f "${settings_copies:-}/files"; then
        echo "settings_remove: the settings are not recorded (settings_record first, or scripts/macos-in-state.sh absent COMMAND)" >&2
        return 2
    fi
    defaults delete -g "${1:?}" > /dev/null 2>&1
    defaults delete NSGlobalDomain "$1" > /dev/null 2>&1
    settings_edited=false
    for settings_file in "$settings_user/.GlobalPreferences.plist" "$settings_user/.GlobalPreferences_m.plist"; do
        test -f "$settings_file" || continue
        settings_in_file "$1" "$settings_file" || settings_in_file "Sig_$1" "$settings_file" || continue
        # a file that was not there when the settings were recorded
        # keeps the form that it has
        settings_form=$(head -c 6 "$settings_file")
        settings_copy=$(settings_recorded "$settings_file")
        test -z "$settings_copy" || settings_form=$(head -c 6 "$settings_copies/$settings_copy")
        /usr/libexec/PlistBuddy -c "Delete :$1" "$settings_file" > /dev/null 2>&1
        /usr/libexec/PlistBuddy -c "Delete :Sig_$1" "$settings_file" > /dev/null 2>&1
        if test "$settings_form" = bplist; then plutil -convert binary1 "$settings_file"
        else plutil -convert xml1 "$settings_file"
        fi
        settings_edited=true
    done
    if $settings_edited; then
        killall cfprefsd 2> /dev/null
        sleep 1
    fi
    ! defaults read -g "$1" > /dev/null 2>&1 \
        && ! settings_in_file "$1" "$settings_user/.GlobalPreferences.plist" \
        && ! settings_in_file "$1" "$settings_user/.GlobalPreferences_m.plist"
}

# settings_same KEY WAS_SET BEFORE: whether the global setting is as recorded
settings_same() {
    settings_now=$(defaults read -g "$1" 2> /dev/null)
    settings_status=$?
    if test "$2" = 0; then
        test "$settings_status" = 0 && test "$settings_now" = "$3"
    else
        test "$settings_status" != 0
    fi
}

# settings_recorded FILE: the name of the copy of FILE, or nothing
settings_recorded() {
    awk -F '\t' -v file="$1" '$2 == file { print $1 }' "$settings_copies/files"
}

# settings_check: status 0 if every file and both settings are as recorded;
# what is not is printed
settings_check() {
    settings_wrong=0
    settings_files > "$settings_copies/candidates"
    while IFS= read -r settings_file; do
        settings_copy=$(settings_recorded "$settings_file")
        if test -z "$settings_copy"; then
            test ! -e "$settings_file" && continue
            echo "NOT RESTORED: $settings_file was not there" >&2
        else
            cmp -s "$settings_copies/$settings_copy" "$settings_file" && continue
            echo "NOT RESTORED: $settings_file is not as it was ($(file -b "$settings_copies/$settings_copy") then, $(file -b "$settings_file" 2>&1) now):" >&2
            diff <(plutil -p "$settings_copies/$settings_copy" 2>&1) <(plutil -p "$settings_file" 2>&1) >&2
        fi
        settings_wrong=1
    done < "$settings_copies/candidates"
    while IFS= read -r settings_made; do
        test ! -e "$settings_made" && continue
        echo "NOT RESTORED: the directory $settings_made was not there" >&2
        settings_wrong=1
    done < "$settings_copies/directories"
    settings_same AppleLanguages "$languages_set" "$languages_before" || {
        echo "NOT RESTORED: AppleLanguages is $(settings_show AppleLanguages)" >&2
        settings_wrong=1
    }
    settings_same AppleLocale "$locale_set" "$locale_before" || {
        echo "NOT RESTORED: AppleLocale is $(settings_show AppleLocale)" >&2
        settings_wrong=1
    }
    return "$settings_wrong"
}

settings_restore() {
    # the daemon first, so that it writes nothing over the files after
    settings_daemon
    settings_files > "$settings_copies/candidates"
    while IFS= read -r settings_file; do
        settings_copy=$(settings_recorded "$settings_file")
        case "$settings_file" in "$HOME"/*) settings_as="" ;; *) settings_as=settings_sudo ;; esac
        if test -z "$settings_copy"; then
            test ! -e "$settings_file" || $settings_as rm -f "$settings_file"
        elif ! cmp -s "$settings_copies/$settings_copy" "$settings_file"; then
            $settings_as cp -p "$settings_copies/$settings_copy" "$settings_file"
        fi
    done < "$settings_copies/candidates"
    # the directories that were made, the inner one first; only if empty
    sort -r "$settings_copies/directories" | while IFS= read -r settings_made; do
        test ! -d "$settings_made" || settings_sudo rmdir "$settings_made"
    done
    settings_daemon
    echo "restored: AppleLanguages=$(settings_show AppleLanguages) AppleLocale=$(settings_show AppleLocale)"
    if settings_check; then
        echo "restored: every file of settings is as it was, byte for byte"
        return 0
    fi
    echo "NOT RESTORED: the files as they were are in $settings_copies ($settings_copies/files names them)" >&2
    return 1
}
