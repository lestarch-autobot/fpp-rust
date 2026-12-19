# shellcheck shell=bash disable=SC2034
# Pins of the F Prime integration scripts. Source, do not execute.

# The nasa/fprime `devel` commit that the builds run on.
FPRIME_REPOSITORY=https://github.com/nasa/fprime.git
FPRIME_COMMIT=93b672bac7ebe329a6776f6053aedeb52f9cdd70
# The version of the `fprime-fpp` package that this commit pins in
# requirements.txt, which the F Prime build checks the tools against.
FPRIME_FPP_VERSION=4.0.0a3
