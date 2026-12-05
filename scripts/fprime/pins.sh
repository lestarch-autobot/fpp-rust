# shellcheck shell=bash disable=SC2034
# Pins of the F Prime integration scripts. Source, do not execute.

# The nasa/fprime `devel` commit that the builds run on.
FPRIME_REPOSITORY=https://github.com/nasa/fprime.git
FPRIME_COMMIT=6d76adb952ebc56b4c74e629dd9ac8cfa21b8e3b
# The version of the `fprime-fpp` package that this commit pins in
# requirements.txt, which the F Prime build checks the tools against.
FPRIME_FPP_VERSION=4.0.0a2
