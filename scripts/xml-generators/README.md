# Generators of XML documents for `fpp-from-xml`

Written by the fifth external review of `fpp-from-xml` and kept as the
reviewer wrote them (only `charsets.py` was given the command line of the
other two). `scripts/differential-xml-generated.py` runs them with a seed and
compares the tools on every document.

| Generator | Documents |
| --- | --- |
| `syntax.py SEED N DIR` | mutated XML: prologs, DTDs, entities, encodings, damaged bytes |
| `semantics.py SEED N DIR` | F Prime XML with unusual names, types, values, formats and kinds |
| `charsets.py SEED N DIR` | malformed multi-byte input under 52 charsets, around the buffer bounds (N for each charset) |

Each case is a directory with the input files and `args`.
