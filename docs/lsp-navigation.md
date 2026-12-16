# Navigation in the language server

Go to definition, hover and find references answer one question first: what
does the identifier at the position name? There is one resolution for the
three (`fpp_lsp_server/src/util/target.rs`); the handlers differ only in what
they show for the answer.

## What an identifier names

The answer follows from the place of the identifier in the syntax tree, never
from the order in which lookups are tried.

| Identifier | Names |
| --- | --- |
| name of a definition that the analysis holds as a symbol | that symbol |
| name of an action, guard, signal, state or choice of an analyzed state machine | that member of the state machine |
| name of another definition (port instance, command, event, parameter, channel...) | the definition itself |
| port name of `instance.port` in a connection or a topology port | the port instance |
| port name in `match a with b` | the port instance of the component |
| channel name of `instance.channel` in a telemetry packet | the definition of the channel |
| any other identifier | the symbol that the use-def map of the analysis (inside a state machine: of the state machine) holds for the name that ends at it |

- In `A.B.C` the name that ends at `A` is `A`, at `B` is `A.B` and at `C` is
  `A.B.C`: each part names its own symbol.
- A position on no identifier (a keyword, a brace, a blank, a comment) names
  nothing: no definition, no hover, no references.

## What each request answers

| Named | Definition | Hover | References |
| --- | --- | --- | --- |
| symbol | the name in its definition | yes | its written uses, from `Analysis.use_def_map` |
| member of a state machine | the name in its definition | yes | its written uses, from the `use_def_map` of the state machine |
| port instance, other definition | the name in its definition | yes | none: the analysis records no uses of them |

- The definition is always the range of a name that is spelled like the
  identifier asked about.
- The enumeration `State` that a state machine implies and its constants are
  written nowhere; their definition is the name of the state machine.
- A use that is not written is not a reference: there is no identifier to
  show.

## The name of a special port instance

`event port Log` defines the port instance `Log` of the component and implies
a use of the port type `Fw.Log`. The identifier `Log` there is the name of
the instance:

- go to definition answers the identifier itself, like on the name of every
  other definition;
- hover shows the special port instance;
- the references of the port type `Fw.Log` do not list it.

The implied port type is not offered from this identifier. The reasons:
the identifier is written by the user as the name of the instance and may be
any name (`event port eventOut`); an answer that depended on whether the name
happens to be spelled like the port type would give two meanings to one
place; and the port type is named by the kind (`event`), a keyword, which
names nothing under the rule above.

## Test

`fpp_lsp_server/src/navigation_sweep_tests.rs` asks the three requests at the first
and the last character of every identifier token, and at every other token,
of the models of the reference and of the F Prime models that CI checks out
(`FPP_NAVIGATION_FPRIME`), and compares the answers with what the maps of the
analysis hold. It fails when an identifier of a valid model names nothing.
