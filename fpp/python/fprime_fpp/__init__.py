"""The FPP compiler tools of fpp-rust, packaged under the module name of the
nasa/fpp tools. The tools are native executables next to the Python
interpreter (`fpp`, `fpp-check`, ...); this module only runs them.

The package has the name and the version of the nasa/fpp package that it
stands in for, so pip cannot tell the two apart. These constants can:
`python -c "import fprime_fpp; print(fprime_fpp.IMPLEMENTATION, fprime_fpp.FPP_COMMIT)"`
prints them, and fails with the nasa/fpp package, which has neither.
"""

IMPLEMENTATION = "fpp-rust"
"""The implementation of the tools; the nasa/fpp package has no such name."""

FPP_COMMIT = "55fe3cc69a6ca10865f87deb9efa7cd0afc9c177"
"""The nasa/fpp commit whose tools these reproduce (not the 4.0.0a2 tag)."""
