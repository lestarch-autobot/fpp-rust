The sources that, with the reference tests named in
`scripts/syntax-productions.txt`, exercise every production of the grammar
(`scripts/production-coverage.py`). They hold what no reference test has.
There is no expected output: the syntax differential compares the tools with
the reference on each source with one token deleted or cut off at a token.
