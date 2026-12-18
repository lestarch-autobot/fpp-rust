# What the language server advertises, and what checks each answer

Every request that the server advertises in its capabilities
(`fpp_lsp_server/src/lsp/capabilities.rs`; `fpp_lsp_server/tests/capabilities.rs`
fixes the list) is checked on whole corpora against an oracle that shares
no code with the server's own resolution. A test that asks the server and
compares with the maps of its own analysis (`navigation_sweep_tests.rs`)
is kept, but it is not such an oracle: it sees no identifier that the
analysis does not see.

The corpora: every `.fpp` model of the tests of the tools of the reference
and of `tests/supplemental` that the reference accepts (each alone in a
workspace), and the model of the Ref deployment of F Prime at the commit
that CI pins (one workspace).

| Advertised | Request | Oracle | Test |
| --- | --- | --- | --- |
| `textDocumentSync` (open, change, close, save) | the notifications | `fpp-check` of the reference tools' implementation in this repository run on the same text: the first error is the first diagnostic published | `scripts/lsp-diagnostics-vs-check.py`; the edits themselves by `scripts/lsp-fuzz.py` (a replayed text is the client's text) |
| `definitionProvider` | `textDocument/definition` | the reference: `Analysis.useDefMap`, the maps of its state machines, components and topologies (`scripts/scala-oracle/UseDefs.java`); the tokens of the lexer of the script | `scripts/lsp-requests-vs-scala.py` |
| `referencesProvider` | `textDocument/references` | the same maps, inverted; each listed use asked back for its definition | `scripts/lsp-requests-vs-scala.py` |
| `hoverProvider` | `textDocument/hover` | the same maps: a hover exactly where the reference resolves a symbol, on the token under the cursor as the script's lexer reads it | `scripts/lsp-requests-vs-scala.py` |
| `semanticTokensProvider` full | `textDocument/semanticTokens/full` | the kind of the symbol that the reference resolves at each use and name | `scripts/lsp-requests-vs-scala.py` |
| `semanticTokensProvider` range | `textDocument/semanticTokens/range` | the full tokens (checked as above) | `scripts/lsp-requests-vs-scala.py` |
| `semanticTokensProvider` delta | `textDocument/semanticTokens/full/delta` | the delta applied by the script to the previous tokens is the full tokens of the new text | `scripts/lsp-requests-vs-scala.py` |
| `completionProvider` | `textDocument/completion` | the name that the model has at each use (the reference resolves it there): it is a candidate at the start of the use and after its first character | `scripts/lsp-requests-vs-scala.py`; the places with nothing written yet by `completion_at_a_prefix_is_completion_at_its_start` |
| `documentLinkProvider` | `textDocument/documentLink`, `documentLink/resolve` | the `include` specifiers that the script's lexer reads, and the file system | `scripts/lsp-requests-vs-scala.py` |
| `documentFormattingProvider` | `textDocument/formatting` | the reference parser: the syntax tree (`fpp-syntax -a`) of the formatted text is that of the text | `scripts/lsp-requests-vs-scala.py` |
| `codeActionProvider` (quick fix) | `textDocument/codeAction` | the reference checker: no action where it accepts the packet set; where it reports a channel "neither used nor marked as omitted", the model with the edit applied no longer has that error | `scripts/lsp-requests-vs-scala.py` |
| `fpp/diagramElements` (extension) | the list of diagrams of a file | `fpp-locate-defs` of the reference for components and state machines, the text model of the script for topologies | `scripts/lsp-smoke.py --fprime` |
| `fpp/diagram` (extension) | a diagram | state machines: the Mermaid parser at the version of `editors/code` parses every diagram (`scripts/mermaid-parse.sh`). Components and topologies: the connections of the reference (`fpp-to-layout`, `fpp-to-dict`) in `scripts/diagram-smoke.py`. The answer of the server is the output of `fpp-diagram` (`scripts/lsp-smoke.py`), so one check covers both | as named |

Not advertised, and refused with `MethodNotFound`:
`textDocument/rangeFormatting` (the formatter lays out a whole document; an
edit for a range would change text outside it), pulled diagnostics,
workspace folder changes, file renames (`docs/lsp-robustness.md`).

## What the comparison with the reference leaves out

`scripts/lsp-requests-vs-scala.py` prints a count of each:

- **Models that the reference rejects**, or on which it ends without an
  answer: there is no resolution to compare with. The server's answers on
  such models are covered for robustness only (`docs/lsp-robustness.md`).
- **Files whose lines an editor counts otherwise** than the reference (form
  feeds, lone carriage returns).
- **Uses that are not written**: the port type that a special port
  instance implies, the enumeration of the states of a state machine. No
  identifier is at such a use (`docs/lsp-navigation.md`).
- **A use of a template parameter.** The reference resolves it to the
  argument of each expansion, which is an expression or a name at the
  expansion, not a definition. The server answers the parameter of the
  template; the script requires that, and that the references of the
  parameter are uses that the reference resolves to an argument.
- **Four formatted files on which the runtime of the reference ends**
  (modules nested 257 to 1,000 levels deep, which it parses at its limit,
  each after 10 minutes; `REFERENCE_ENDS` in the script names the four
  tests, and their formatted copies are not asked). On any other model an
  end of the reference on the formatted copy is a failure.
- **Completion on the source side of a connection** lists output ports
  only, and on the target side input ports only: the reference rejects any
  other, so the script never asks for one.

The script fails when a kind of symbol, a construct (qualified names,
state-machine members, ports and channels of instances, uses in template
bodies, template parameters) or a request was compared on no token.
