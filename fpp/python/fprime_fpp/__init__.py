"""The FPP compiler tools of fpp-rust, packaged under the module name of the
nasa/fpp tools. The tools are native executables next to the Python
interpreter (`fpp`, `fpp-check`, ...); this module only runs them.

The package has the name of the nasa/fpp package that it stands in for and
its version with the local label `+rust.<n>`. These constants identify it too:
`python -c "import fprime_fpp; print(fprime_fpp.IMPLEMENTATION, fprime_fpp.FPP_COMMIT)"`
prints them, and fails with the nasa/fpp package, which has neither. The
command `fprime-fpp-implementation` of this package prints the same and
checks the tools on PATH.
"""

IMPLEMENTATION = "fpp-rust"
"""The implementation of the tools; the nasa/fpp package has no such name."""

FPP_COMMIT = "6bad79fb99ee5ffa432bcd2df2404a53e35cda5c"
"""The nasa/fpp commit whose tools these reproduce (107 commits after the tag v4.0.0a3)."""
