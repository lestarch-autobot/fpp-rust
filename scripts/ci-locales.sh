#!/bin/sh
# In CI on Linux: the sources and character maps from which `localedef`
# makes the locales of the tests (scripts/supplemental.py for a test whose
# `env` has LOCPATH=$LOCALES, scripts/differential-locales.py): the package
# `locales` of Debian and Ubuntu. And the locales of the supplemental tests
# `locale_case_*` among those of the system, where the C library looks
# after the directories of LOCPATH: scripts/base-ratchet.sh runs the tests
# with the harness of the base commit, which may be one that makes no
# locale. Other systems need nothing.
set -e
test "$(uname -s)" = Linux || exit 0
test -f /usr/share/i18n/charmaps/EUC-JP.gz || test -f /usr/share/i18n/charmaps/EUC-JP ||
    { sudo apt-get update -q && sudo apt-get install -y -q locales; }
for locale in tr_TR az_AZ lt_LT; do
    directory=/usr/lib/locale/$locale.UTF-8
    # localedef exits with 1 for warnings and still writes the locale
    test -f "$directory/LC_CTYPE" || sudo localedef -f UTF-8 -i "$locale" "$directory" 2> /dev/null || true
    test -f "$directory/LC_CTYPE" || { echo "error: localedef cannot make $directory" >&2; exit 1; }
done
