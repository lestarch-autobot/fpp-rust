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
| name of a port in the component, interface or topology that has it | the port instance, described as at its uses |
| name of another definition (command, event, parameter, channel...) | the definition itself |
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
| port instance | the name in its definition | yes | its written uses: the port of `instance.port` in a connection and in a topology port, and the operands of `match a with b` in its component |
| telemetry channel | the name in its definition | yes | its written uses: the channel of `instance.channel` in a telemetry packet and in `omit` |
| other definition (command, event, parameter, record, container, struct member...) | the name in its definition | yes | an empty list: the language has no place where such a name is written as a use |

- The definition is always the range of a name that is spelled like the
  identifier asked about.
- The enumeration `State` that a state machine implies and its constants are
  written nowhere; their definition is the name of the state machine.
- A use that is not written is not a reference: there is no identifier to
  show.
- The uses of a port instance and of a channel are in no map of the
  analysis. They are found by asking, at every identifier written in such a
  place, what it names (the resolution above), and keeping those that name
  the definition asked about. So an identifier is a reference of exactly
  the definition that go to definition answers on it, in both directions
  (`navigation_sweep_tests.rs` and `scripts/lsp-requests-vs-scala.py`
  check both on every identifier of their corpora).

- A component that the checker refuses as a whole (a `match` of a port
  with itself, of two ports of different sizes, a missing required port)
  keeps the ports it was built with (`Analysis.refused_component_map`): the
  operands of its `match` still name them. So every port that completion
  offers in a `match` has a definition once written, also when the checker
  then refuses the matching.

## A file that is included more than once

A file that is included at n places is n source files of one text: what
is written at a position of it is defined, or used, once in each
inclusion (`constant k` of `k.fppi`, included in the modules `A` and `B`,
is `A.k` and `B.k`). At an identifier of such a file the answers are for
every inclusion (`util/target.rs`, `identifier_paths`):

- find references lists the uses of the definition of each inclusion,
  each location once, at the name of the definition and at each use: a
  name in the text has one list of references (as the name of a
  definition in the body of a template has), which is what the reference
  resolves (`fpp-locate-uses`: every use is of the definition at that
  place);
- hover describes each of the definitions, with its qualified name;
- go to definition at a use leads to what the use names in each
  inclusion, each place once.

`typing_tests.rs` asserts it on the model of the review and, with a
checkout of F Prime, on the state machines of `FppTestProject` that are
included in a module and in a component.

## The body of a module template

The analysis resolves the body of a `module template` only in its
expansions (`expand T(...)`): each expansion is a copy of the body, with its
own definitions and its own uses. An identifier in the body as written is
answered from its copies:

- the name of a definition in the body is one definition in each expansion,
  all written at that one name: go to definition answers the name, and the
  references are the uses of every copy;
- a use in the body names what its copy names in each expansion. That is
  one place when every expansion agrees (the usual case); when the
  expansions resolve it to definitions at different places, go to
  definition answers each place and the hover shows the first;
- a use of a template parameter names the parameter in the parameter list
  of the template (the analysis binds it to the argument of each
  expansion); the references of the parameter are its uses in the body;
- hover describes the definition of each expansion, each with its
  qualified name and its value (`Size = 3`), once when they say the same.

Uses that exist only in an expansion: a definition of the body is used
from outside the template through the expansion (`M.Arr` after
`expand Tmpl(...)` in `M`). Such a use is a reference of the name written
in the body, and go to definition on it lands on that name.

Completion in the body is answered from the copy of the first expansion:
the scopes are those of that expansion, and what is looked up around the
position (the component of a `match`, a state machine) is the copy there,
which the analysis has, and not the node as written, which it has not. The
parameters of the template are offered too. In the members that an
expansion is written with (`expand T(constant 1) { constant d = a }`) the
candidates are the arguments of the template and what the expansion
defines; in the name of the template and in its arguments they are not.

The value of a constant in a hover and in the detail of a candidate is
shown up to 2^16 bits of integers and bytes of strings together, else as
`(value too large to show)`: the decimal digits of an integer of 2^30 bits
take longer than the time limit of a request.

A template that is expanded nowhere is not analyzed: the names of its
definitions and parameters are answered as names (definition and hover),
and the uses in its body name nothing, like in a model that is wrong.

## Where the candidates of completion come from

`handlers/completion.rs` reads the place of the cursor in the syntax (a name
is put at the cursor, and the rule of the grammar that reads it says what
the place is) and takes the candidates from the lookup that go to definition
uses. The place decides *which* lookup; no case filters or adds a model name
by a rule of its own, but for the two below the table.

| Case | Place | Candidates |
| --- | --- | --- |
| `TransitionTarget` | a part of `enter A.B` | the state scopes of the state machine's analysis, innermost first; after a dot, the scope of the state before it |
| `StateMachineMember` | after `do {`, `if`, `on`, `enter` | the action, guard, signal or state group of those scopes |
| `TypeName` | where a type name starts | the type names of the scopes around the cursor, after the twelve types of the language (below) |
| `QualifiedName` | a name of a component, port, interface, instance, state machine or template; any part after a dot | the name group of the rule, in the scopes around the cursor or in the scope of the qualifier |
| `NameInExpression` | a name in an expression | the value names of the scopes around the cursor |
| `MemberOfExpression` | after the dot of an expression | the value names in the scope of the receiver, or the members of its struct type |
| `PortInstance` | a connection endpoint, a topology port | the instances in scope; after an instance, the ports that definition looks its port up in |
| `MatchPort` | an operand of `match` | the ports of the component that definition resolves the operand in |
| `Channel` | a channel of a packet | the instances in scope; after an instance, the channels that definition looks up |
| `ExpectedName`, `ExpectedType`, `ExpectedExpression` | a line after the keyword that the name belongs to | as `QualifiedName`, `TypeName`, `NameInExpression`, for what the parser expects |
| `Keyword` | where the parser expects one keyword | that keyword |

What is offered less than the lookup has:

- **A definition inside itself** (`array Q = [2] Q`, `constant z = z`,
  `topology T { import T }`, the enumeration as its own representation type,
  a choice that enters itself): the reference refuses the cycle. Neither is a
  definition of the same name outside, which the name does not mean there.
  What qualifies the names in it stays (a module, a component, a state
  machine, an enumeration for its constants), and so does a state.
- **A state machine without a body** where a type or a value is expected: one
  with a body has the enumeration `State` in it (`SM.State`), so its name
  starts the name of a type; without a body nothing follows it. The
  reference agrees at every place of a type (the element of an array, the
  member of a struct, an alias, a parameter of a port, of a command, of an
  event or of an internal port, a telemetry channel, a parameter, a record,
  the type of a signal or of an action): it takes a state machine with a
  body as the type, defined in a module or in a component, and refuses one
  without a body, `invalid use of symbol SM: not a type symbol`.

What is not a lookup of the analysis, and why it stays:

- **The types of the language** (`U32`, `string`, `bool`...) are no
  definitions, so no scope holds them. They are a fixed list.
- **Keywords** come from the parser.
- **The parameters of a template** are taken from the template that is
  written around the cursor, and go before the scopes: a template that is
  never expanded is not analyzed and has no scope, and go to definition
  names the parameter by the same declaration.
- **The name group of a rule** (`name_group_of`) is a table from the rule
  of the lossless grammar to the name group that the analysis uses for the
  same construct. The sweep fails on a wrong entry: the name written there
  would not be offered.

Until the twelfth review six more cases answered places where nothing is
written yet (after `->`, the start of a connection, an aliased type, an
optional expression, a topology port, an `implements` clause), each by
looking at the tokens around. Since a name is put at the cursor, the
grammar reads those places as one of the cases above, and no position of
the corpora or of the tests reached them: they are removed, and each place
has a model in `every_case_of_completion_has_a_model`. The members of a
state machine were collected from the definitions of the syntax tree; they
now come from the scopes of its analysis.

## A name that is not written yet

While a text is being written it has a syntax error where the name is
missing (`constant a = `, `enum E { X, Y } default `, `c.pout -> d.`). The
compiler tools stop there. The server went on with the elements that parse
and skipped the one in error, so the definition around the cursor was not
analyzed: an enumeration lost its constants, a component its members, a
topology its instances, exactly when completion is asked.

The server now reads such a text with a name at the place
(`fpp_parser::parse_with_missing_name`):

- The text is parsed as the compiler tools parse it, and its errors are
  reported as before.
- At a syntax error, an identifier of no length, named `<missing>` (no
  identifier is spelled so), is put after the token before the error (at
  the end of its line), before the token of the error, or after it. The
  first of these with which that error is gone, with no more errors than
  before and the next one after the place, is kept. An included file is
  read the same way.
- When none of them does and the token of the error is a keyword, the
  keyword is read as that identifier, by the same rule: a name is a keyword
  while it is typed (`typeDemo` when `type` is written), and the uses in
  the definition around it answer as before. The diagnostic at the keyword
  stays. A text with a lexer error is left as it is: its tokens are
  not the ones that are written.
- The other errors of the text stay: a lexer error, a keyword where no
  name makes the error go, a brace that is not closed. Their elements are
  skipped as before, and a name is tried at sixteen syntax errors of a
  text at most (`MISSING_NAMES_TRIED`), each at most six parses. So a text
  costs at most ninety-six more parses, and only when it has a syntax
  error.
- `<missing>` is never a candidate of completion, and a diagnostic of the
  analysis at a location that holds the name is left out: the syntax error
  says what is wrong there. The definitions after the place are analyzed
  now, so their diagnostics show while the name is missing. Other requests
  see a definition or a use with that name (a diagram shows it).

`navigation_sweep_tests.rs` requires it at every use of every corpus (not
before a dot), not at a sample: the use is taken out of the open document,
the tasks of an edit run, the analysis is made again, and the name must be
offered at the empty place. Before the change this failed at 975 of the
33,206 places that were asked then (a sample); by cause:

| Cause | Places | Now |
| --- | --- | --- |
| The name is the last of its line (`default`, `=`, `:`, `+`, `[n]` before it): the element was skipped, and with it the definition whose names are asked (909 of them the constants of an enumeration after `default`) | 968 | read |
| The name is inside a line (`sizeof()`, `c. -> d.i`, `enter else enter S`): the same | 7 | read |

Now, places asked and places where the name is not offered:

| Corpus | Places | Not offered |
| --- | --- | --- |
| Reviewer's models | 209 | 0 |
| Reference tests | 3,262 | 0 |
| F Prime Ref | 3,183 | 0 |
| Supplemental | 140,372 | 1 (below) |

Three more causes showed once every place was asked, and are read now:
a name at the end of the text (`constant a = ` as the last line: the
error at the end was hidden by the errors of the second reading), a
text with more than four other syntax errors (keywords as names in 67
models; sixteen are tried now), and members after `implements` on a line
of its own.

### What is left

The sweep fails on any place where the name is not offered, but for these
three causes, which it counts apart (`after_other_errors`,
`after_a_lexer_error`, `after_a_syntax_error`):

| Cause | Places | Reason |
| --- | --- | --- |
| The text has sixteen or more other syntax errors before the place | 0 | a name is tried at sixteen errors only, to bound the parses of a text in error |
| The line of the place has a lexer error before it | 0 | completion finds its case in the lossless syntax tree, which is made without the name and skips the element in error. Reading that tree with the name is a change of the tree that the formatter and the highlighter read: not done. The one model of the corpus with such a place (`constant é = "é" + c` in a template with the parameter `c`) no longer counts: its error is in the name of the definition, and a definition whose name is lost is left out with its uses (see "Every stage, and every place that asks about a failed item"), so `c` there is no use that the sweep asks. Completion at that place offers nothing, as before. Two models have the error in an expression, after and before a use (`constant second = first + é`, `constant second = é + first`): completion is asked 14 times in those lines and offers the name each time, and the sweep fails when it asks fewer |
| The text as written has a syntax error before the place, in the same definition of the file (`connections Pat { health connections instance x` then `event connections instance x`; a template parameter with a default) | 0 (5 in 2 models before the analysis left out the text that the parser did not read, `fpp_parser::TextNotRead`) | the analysis reads the definition with its own recovery and the lossless tree with another, so completion finds another case there than definition. These places were not asked before the analysis went on past errors: definition answered nothing in such a model. Making the two recoveries one is the parser-recovery redesign that is not done |

The second cause has a sibling that no corpus holds, since the sweep takes
out one name: two names missing in one element or in two that follow each
other without a line between (`constant q =` then `enum E { X } default`
at the cursor). The first error takes the next element with it in the
lossless tree.

Counted apart as well (`beside_a_lexer_error`, 72 places of the
supplemental corpus): a definition whose identifier is next to a character
of a lexer error (`constant café = 1`). The parser reads the supplied name
there, not `caf`, so the sweep does not require that the definition is
named as written; no answer names it.

Counted apart too (`refused_there`, 9 places in 3 models of the
supplemental corpus): a use at which the analysis reports an error of the
model (`struct S { x: SM }` of a state machine `SM`, "not a type symbol").
The name goes to its definition, and completion offers what may be written
there, which the name is not.

`a_definition_with_a_missing_name_is_read` has a model of each place, of a
text with a lexer error and of a text with a second missing name, and
requires that `<missing>` is not offered and that the diagnostics are the
syntax errors.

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

## An error somewhere else in the project

`fpp-check` stops at the first error. The editor does not: one constant
with an undefined name made every port and channel of the project
unknown to definition, hover and completion, and its diagrams empty
(thirteenth review, finding 1). The analysis of the editor
(`Analysis::go_on_past_errors`, which the server alone calls) goes on past a pass that fails and past a definition that a pass
refuses: the definition is left out of what the later passes build (a
component whose member fails keeps its other members,
`refused_component_map`), and everything that does not use it is analyzed
as in a valid model. The diagnostics are still those of `fpp-check`: the
first error, and nothing on a model that it accepts except the errors of a
module template that is never expanded ([V4.md](V4.md))
(`scripts/lsp-diagnostics-vs-check.py`). The compiler tools do not take
this path: they stop at the first error as before
(`scripts/differential-errors.sh`, `scripts/differential-corpus.py`).

The rule that the passes rely on, and its one place: **a pass visits a
member only if every pass before it went through that member and through
every definition that the member uses.** A pass therefore finds what the
passes before it enter for each definition it comes to, by a visit or by
a use, exactly as in an analysis without errors, and needs no check of
its own. `Analysis::member` leaves out the member that ends a pass;
`Analysis::resolved` records which member uses which definition; and
`Analysis::after_pass`, between two passes, leaves out every member that
uses a definition left out by the pass, or one inside it, and so on for
what those members define. Two steps take a definition as a whole and
ask `Analysis::left_out_in` instead: the typed checks of a state machine,
and the expansion of a template, which copies the body (a template with a
member left out is not expanded:
`a_template_with_a_member_left_out_is_not_expanded`). No pass tests whether an
earlier one entered a topology or a type. The proof is by sweep: every
supplemental model, as written and with 8 and 48 words changed, analyzed
without a panic (`no_supplemental_model_makes_the_analysis_panic`), and
the models of `the_analysis_goes_on_without_a_panic`.

`fpp_lsp_server/src/unrelated_error_tests.rs` adds a file with one error to
every workspace of the corpus (eight kinds, `tests/models/planted/kinds.tsv`)
and requires every answer in every other file to be the answer of the valid
workspace: definition, hover, references, completion, `fpp/diagramElements`
and `fpp/diagram`. `scripts/lsp-requests-vs-scala.py --planted each` asks
the same of the Scala reference, so that an answer that is wrong with and
without the error does not pass.
On the supplemental corpus the sweep asks completion at one identifier in
eight (the other requests at every identifier; the other corpora ask
completion at every identifier too): 154 minutes otherwise, 11 to 23 so.
The identifiers are chosen by a hash of a fixed seed, the path of the file
and the index of the identifier (`chosen`), the same on every run and
platform.

### What a name that is half typed takes away

A member in error is left out alone. An interface with a port in error is
without that port, and so is what imports it: the other ports of the
importer answer (`Analysis::takes_the_members_of`; the importer holds a
member left out, so it has no diagram and what follows from the missing
port is not published). A topology with a port in error (`port c = c1.pO`,
an internal port, a port defined twice, a port of an instance that is not
in the topology) or with a connection to such an instance is without that
port or connection and keeps the others, with their direction and type
(`Analysis::keeps_in_topology`, asked where the ports are resolved and
where the instances of ports and connections are checked). The compiler
tools end at the first of these errors, as the reference does.
An enclosure that holds no definition and that the parser closes itself
(`async command ENABLE(`, `port p: [2`) is the element of one member: the
members after it are read as written and stay in the analysis, so a port
of the component keeps its type in hover (`TextNotRead::elements`); only
the diagnostics of the analysis from the bracket on are withheld, as
`fpp-check` reports the syntax error alone. `typing_tests.rs` has the
models of the close-out review (F1, F6).

What is still lost on other lines while one name is cut in half
(`typing_tests.rs`: each chosen use, every identifier of its file, three
answers each; never another answer than that of the valid text):

| Corpus | Bound (`typing_tests.rs`) | Places | References only | References and hover | Definition, references and hover |
| --- | --- | --- | --- | --- | --- |
| reference models (`the_reference_models`) | `REFERENCE_LOST` = 1,054 (was 1,416) | 816 | 627 | 140 | 49 |
| F Prime (`the_ref_deployment_of_f_prime`) | `FPRIME_LOST` = 311 (was 661) | 196 | 133 | 11 | 52 |

The remainder is of three kinds, none outside what the cut name is part
of. *References only*: the member that holds the cut has more lines (a
connection graph), and the uses on its other lines are no longer in the
lists of references of what they name. *References and hover*: the
place names the member in error itself (`pOut` where `output port pOut:
[numPorts] P` has its size cut: at `match pOut with pIn` and at each
connection of an instance of the component). *All three*: the place
is a port that is reached through the definition in error: a port of an
instance whose definition holds the cut (`instance framer: ... queue size
ComCcsdsConfig.Queue`; the instance is left out, so `framer.dataIn` in a
connection names no port), a port of an instance whose name in the
topology is cut (`instance c3` for `c3_s`: `port p = c3_s.pOut` is the
port in error), and a port of a topology whose import is cut.

### Every stage, and every place that asks about a failed item

The fourteenth review found three stages outside the rule (a port matching
that does not construct, a template expansion that fails, the diagnostics
after a member of a component that failed). They are under it now:

- **A member in which an error is reported is left out**, whether or not
  its visit ended the pass (`Analysis::member` compares the count of
  reported errors around the visit). A second diagnostic of the same
  member is not published: `fpp-check` reports the first only.
- **An expansion is a member** (`expand_templates.rs` runs inside
  `Analysis::member`): one that fails is left out, the others are
  expanded, and what uses a name of the failed one is left out by
  `after_pass`.
- **The definition of a type is a member of the pass that finalizes it**
  (`finalize_type_defs.rs`), so its second visit by a use reports nothing
  twice.
- **A component is complete in what it has, or refused.** `Component::complete`
  keeps every matching that constructs and returns the first error. The
  editor keeps the component (its instances and their ports are analyzed)
  and marks it as holding a member left out; the compiler tools refuse it
  as before. No answer is made from a definition that holds a member left
  out: no diagram (`LowerError::Incomplete`), so no index of a port that
  the valid model numbers otherwise.
- **What may follow from an error is not published.** A member takes one
  diagnostic, its first. A member that uses a definition holding a member
  left out is visited with its errors counted and not published
  (`uses_what_holds_one_left_out`, `InMember::Follows`): what a pass
  reports there (a port of a topology that lacks one of its instances) may
  follow from what the definition lacks, so the member is left out without
  a diagnostic.
- **One error of the analysis is published: its first.** It is the error
  that `fpp-check` reports for the model, and `fpp-check` ends there. The
  analysis of the editor goes on for the answers, and nothing that it
  reports after its first error is published, whatever the class of
  either error and whether or not the second depends on the first (two
  errors that share nothing, in two files: one diagnostic). With the
  first corrected, the next analysis publishes the next. There is no list
  of classes that publish more: the rule is in one place
  (`LspDiagnosticsEmitter::emit`, `AFTER_AN_ERROR`), after the place of
  the syntax errors, and `of_two_independent_errors_the_first_is_published`
  holds the server to what the reference reports for nine such models
  (`tests/models/independent`, checked by `scripts/server-fixtures.py`).
  Warnings are not errors and are all published.
- **Syntax errors.** Of each file, the first one is published, at the
  place and with the message of `fpp-syntax` for that file (the parser
  reads on for the answers only). `fpp-check` ends at the first of them
  and reports nothing else. What the editor publishes of the analysis
  beside them depends on how the parser read each text with a syntax
  error (sixteenth review, finding 4; the earlier wording here said less
  than the server does):
  - If, with what is missing at the place of the error supplied
    (`fpp_parser::parse_with_missing_name`: a name, an expression, a
    literal, a closing bracket), every such text is read to its end, each
    defines all that is written in it. The analysis is then published as
    for a model without syntax errors: its first error, in the same file
    or in another, and nothing at the place of what was supplied. A model
    can so show the syntax error of each file and one error of the
    analysis.
  - A definition whose name is not written at the error (`constant = 1`,
    `enum E { = 1 }`, `state { }`) defines nothing a use can find. It is
    left out as a failed item is (`Analysis::names_not_written`, then the
    one rule `leave_out_what_depends`), and so is what uses it: the model
    publishes the syntax error and no error at the uses of that name
    (seventeenth review, finding 4: 68 of 172 runs published
    `symbol ... is not defined` and 16 other kinds there). An answer at
    such a use is absent until the name is written.
  - Where the parser closed an enclosure itself (`struct S { z:`, a
    `choice C {` that the text leaves open), what it reads from that
    bracket to the end of the file is not what the finished text defines:
    a definition may be in another one, missing, or there twice. The
    parser returns the place (`fpp_parser::TextNotRead::from`), and the
    analysis leaves out the innermost definition around it and every
    definition that starts after it in the file, as it does a definition
    without its name (`Analysis::text_not_read`, the same rule
    `leave_out_what_depends`). No error of the analysis is published in
    that part of the file, none that depends on it elsewhere, and no
    `symbol ... is not defined` while a definition may be missing: there,
    in an element that the parser skipped, or after the end of a text
    that ends where something is missing (close-out review of unit F,
    finding 1.F2).
  - A definition around an element that the parser skipped at an error
    that is left lacks that element and is left out the same way; a
    module is the members that are read of it and stays.
  - If a text has an error left and no name was read where one is
    missing, nothing of the analysis is published in any file: the text
    is read as `fpp-check` reads it.

  `the_syntax_error_of_each_file_and_the_first_of_the_analysis` holds the
  server to this on the 214 models of the review that published more than
  one error and its five of a lexer error (`tests/models/syntax-and-analysis`,
  `expected` from the reference by `scripts/server-fixtures.py`): each
  syntax error is the one of `fpp-syntax`, one error of the analysis at
  most, and the error of `fpp-check` is among those published. On 143 of
  them an error of the analysis stands beside a syntax error; that it is a
  true error has no oracle (`fpp-check` ends before it), the review found
  none false.

  `a_syntax_error_is_published_alone` holds the server to the last rule
  on 55 models of the seventeenth review (`tests/models/lost-name`: a
  valid model the reference accepts, and one edit of it that is one
  syntax error), with the file of the error read before and after the
  file of the uses, scanned and open: the one error published is the one
  of `fpp-syntax`, with the edit undone nothing is published, and where
  each identifier of the other file is defined is as in the valid model
  or absent. Ten more models of the review are not among them: the
  reference refuses what the review took for their valid form.

The places of the code that still ask whether an item failed, each with
its reason (`git grep -n "left_out_in\|has_all_of\|takes_the_members_of\|what_is_left_out\|goes_on_past_errors()\|\.skip(\""`):

| Place | Asks | Why it is not the rule itself |
| --- | --- | --- |
| `Analysis::member`, `leave_out`, `after_pass` (`leave_out_what_depends`) | the set of members left out | they are the rule |
| `Analysis::left_out_in`, `has_all_of`, `has_all_of_topology`, `is_inside_what_is_left_out`, `is_by_what_is_left_out`, `member_of` | the same set, for a caller | the one reading of the set; the rows below are its callers |
| `Analysis::uses_what_holds_one_left_out`, asked by `member` | whether the member uses a definition that holds a member left out | part of the rule: it decides whether the member's errors are published |
| `Analysis::takes_the_members_of`, called where a component and an interface import an interface | whether the imported interface holds a member left out | an import copies the members that the interface has within one pass, before `after_pass` runs: the importer is without the member left out, as the interface is, and is marked as holding one left out (`hold_one_left_out`), so what is made from it as a whole is absent and what follows from the missing member is not published. It is not left out: its other ports answer (close-out F1) |
| `expand_templates.rs` | whether the template holds a member left out | an expansion copies the body as a whole; a copy of a body with a member left out would enter names that no pass went through |
| `check_state_machine_semantics.rs` | whether the state machine holds a member left out | the typed checks walk the whole machine (transition graph, reachability): without a member they would report what the valid model does not |
| `check_component_defs.rs` (`left_out_in` before `complete`) | whether the component holds a member left out | what `complete` reports then (a missing port, an unmatched matching) may follow from the member: it is marked as a consequence, not published |
| `check_component_defs.rs`, `check_topology_defs.rs` (`goes_on_past_errors`) | whether the editor's analysis runs | the two definitions that an editor keeps after their own error: a component with the matchings that construct, a topology only when its numbering ended (`refused_topologies` otherwise). The compiler tools take the other branch |
| `a.skip("...")`, 60 places in the passes and the semantics | nothing: a map has no entry for a key | not a test of a failed item. Each is where a pass reads what an earlier pass enters; `skip` records the first such return (`Analysis::skipped`); a compiler tool that ends with one and no error reported does not answer as if the model were valid (`fpp/src/tool.rs`). They return instead of indexing so that a breach of the rule is a missing answer and not a dead server |
| `fpp_diagram/src/lower.rs` (three) | `has_all_of`, `has_all_of_topology` | a diagram of a definition with a member left out would show less than the model, or other indexes: absent instead |
| `ConstructDictionaryMap::visit_def_topology` | `has_all_of_topology` | a dictionary is of the topology as a whole: without an instance left out, the packets that name its channels would be reported (`a_topology_without_an_instance_has_no_dictionary`) |
| `fpp_lsp_server/src/util/completion.rs` (`is_named`), asked by completion, hover and `util/ports.rs` | whether the name of the definition is written, not whether the definition has an error | a definition that is left out is still named: it is offered, described at its uses and, for an instance, has the ports of its component. What the error makes unknown is all that is withheld (the value of a constant, the default of an enumeration, the identifiers of an instance). A name that is being typed in a definition (`default B`, `stack size Stac`) is an analysis error, not a syntax error, so the rule may not depend on the kind of the error (`typing_tests.rs`) |
| `fpp_lsp_server/src/util/ports.rs` (`refused_component_map`) | the component that the compiler tools refuse | navigation to a port of a component in error |

### The planted errors

`fpp_lsp_server/src/planted_error_tests.rs` replaces the test of the
thirteenth round, whose errors were all in a file that nothing used.
`scripts/planted-errors.py` takes every class of error that the Scala
reference reports in the `fpp-check` tests of `reference/` and
`tests/supplemental/` (406 classes: the message with names and numbers
normalized) and writes `tests/models/planted/cases.tsv`; every expected
diagnostic in it is what Scala reported for that workspace. Each class is
planted

- in a new file of a valid workspace (reference models; F Prime),
- in a definition that another file uses: the model of the class with a
  file that uses every definition of its valid twin, and on F Prime in the
  place of a line of a component, port, type, enum, struct, array,
  constant, state machine, instance, topology, connection group, packet
  set, included `.fppi` and template that other files name (73 hosts).

The test requires the published diagnostics to be exactly Scala's (same
file, line and message, none more, none twice) and every answer of
definition, hover, references, completion, `fpp/diagramElements` and
`fpp/diagram` in the other files to be **equal to the answer of the valid
workspace, or absent where the place depends on the failed item**; an
answer that is present and different always fails. "Depends on" is decided
in the test from the valid workspace only: the units (top-level
definitions, and members of components and topologies) of the planted
lines and of the lines Scala reports are failed; a unit depends on a
failed one when it names it, when the valid analysis records an implied
use of it, or when it is inside it, transitively; a file that Scala's
`fpp-syntax` rejects fails as a whole. The server under test supplies no
expectation.

Bounds, in the test's own text: reference models 10 minutes (measured 2),
F Prime 45 minutes (measured 5). On F Prime the identifiers asked are one
in eight, by a hash of a fixed seed, the path and the index (the same on
every run and platform); diagrams are asked for every file.

Of the 406 classes, 398 have a case in a used definition. For 18 of them
no model of the tests has a valid twin with definitions to use (the model
is one line, or the only definition is the one with the error): each has
a model written for it in `tests/models/planted/written`, which the
generator tries first and refuses if the reference gives it no such case.
The fifteenth review found the reason of the generator wrong for the
overlaps of identifier ranges: the reference prints the place of such an
error after its message ("c1 is defined here"), and the generator read
no place; it reads that one now, and those classes have their case from
the models of the tests.

Not covered, and required by the test to be exactly these: the 8 classes
`cannot open file ...` (reason `command line`). They are errors of the
command line of a test (a file named there that is not), the reference
accepts the model, and the editor has no command line: no definition can
hold them.

### Errors outside the rule

A check that reports through `Analysis::member`, `Analysis::or_leave_out`
or `Analysis::report_of_members` marks the member of the error as failed.
One that reported by itself would not (the fifteenth review: the overlap
of two identifier ranges, the values of the framework constants, the
arguments of an interface template; the instance stayed, and a packet of
another file got "channel ... is not in the dictionary"). Two proofs keep
every check under the rule:

- `SemanticError::emit` counts the errors reported while no member is
  visited, in an analysis that goes on (`fpp_analysis::errors_outside_the_rule`).
  The planted sweeps (every class of the reference, on the reference
  models and on F Prime) and the tests of the edits require zero.
- `every_step_of_the_list_is_a_pass` (`check_semantics.rs`) reads the list
  of the passes as text: every statement of it ends in `.pass(a)?` or is
  one of twelve that the test holds in full and that call no check (the
  bookkeeping of the cycle check, two closures), and no file of the
  passes writes a diagnostic of its own. What it does not see: a check
  called from inside a pass or from outside this list; those are held by
  the counter above.

The list of the checks that are allowed to report outside the rule is
empty.

## The edits of the server

The requests that answer with an edit of the text, each applied in a test
and the text with the edit analyzed (`fpp_lsp_server/src/edit_tests.rs`):

| Request | Edit | Test |
| --- | --- | --- |
| `textDocument/codeAction` | "Omit N telemetry channels", the only action: adds the channels that no packet holds to the `omit` list of the packet set | every workspace of `tests/models/edits`, and the Ref deployment of F Prime |
| `textDocument/formatting` | the whole document | every file of those workspaces, after the action; a file that is formatted gets no edit |

The server has no rename, no range formatting, no on-type formatting and
no command that edits.

A completion item carries an edit (`textEdit`): the word before the cursor
with the `$` before it, if one is written, is replaced by the name, with
`$` before it when the name is a keyword. So no editor has to know what a
word of FPP is: to Neovim `$` is no part of a word, and with a name alone
(`insertText`) it wrote `$$module` for `$m`. The server offers only what
starts with that word, in any case of the letters, because not every editor
filters an item that carries an edit (Neovim 0.11 does not). When a `$` is
typed the item is filtered by `$name` (`filterText`) and no keyword is
offered. The
server sends no snippet and no `sortText`; the edits of the action and of
formatting name their ranges. After a `$` with no letter behind it the
server offers what it offers at an incomplete name there, which in the
place of a type or of an expression is nothing.

| Where the accepted text is tested | Cases |
| --- | --- |
| `fpp_lsp_server/tests/completion_insert.rs` | every name of `tests/models/completion-insert` at each of its uses, typed with and without `$`: the edit applied gives the model, which the reference accepts (`scripts/server-fixtures.py`) |
| Neovim (`editors/nvim/spec`), Emacs (`editors/emacs/test`), VS Code (`editors/code/test/e2e`), IntelliJ (`FppCompletionTest`) | `$module.$c`, `$module.c`, `$m` and the unescaped `$module.p`, accepted in the completion of the editor itself; the text is the same model |

Formatting takes the style from the `.fpp-format` nearest to the file, as
`fpp-format` does. The `tabSize` and `insertSpaces` of the request are not
used: an editor always sends them, so they would override the style of the
project, and the same file would be formatted otherwise on the command line.

The action adds the channels on lines of their own, indented like the
members of the packet set that start a line; to an `omit` list written on
one line it adds them on that line, after commas.

The action writes each channel as `instance.channel` with the shortest
name of the instance that resolves where the packet set is written (in
`module Ref { topology Ref { ... } }`, `Ref.cmdSeq` names nothing: `Ref`
is the topology there). If no name of an instance resolves there, no
action is offered. Both requests keep the line ends of the document
(`\r\n` or `\n`, by its first line).

The oracle is not the server: `scripts/server-fixtures.py` runs the
reference `fpp-check` on `before` (refused), `after` and `formatted`
(accepted) of each workspace; on F Prime the text with the edit has the
lines that F Prime has, which the reference accepts.

## A name that the parser supplied

The name that the parser reads where none is written
(`fpp_parser::MISSING_NAME`) is in no answer and no diagnostic. One place
removes it: `fpp_lsp_server/src/missing.rs`, which the dispatcher applies to
the result of every request but those that return the text of the document
(formatting), and `diagnostics.rs` drops a diagnostic that names it, or
whose related information does. An element of a list that names it is
removed, an object that names it becomes `null`, and a request whose whole
answer is such a text is refused.
`no_answer_names_what_is_not_written` (`navigation_sweep_tests.rs`) asks
every request on the models with a name removed and fails on the name in
any answer or published diagnostic; with the filter off it fails.

The sweep of the corpora does the same for every use of a name: the name is
taken out and every request is asked around the place. Completion is asked
there at the place of the name only, the other requests at every place: an
answer of completion at another place costs one more reading of the text,
and that was most of the time of the sweep (supplemental corpus: 100 minutes
with completion at every place, 34 with it at the place of the name).

## Test

`fpp_lsp_server/src/navigation_sweep_tests.rs` asks the three requests at the first
and the last character of every identifier token, and at every other token,
of the models of the reference and of the F Prime models that CI checks out
(`FPP_NAVIGATION_FPRIME`), and compares the answers with what the maps of the
analysis hold. It fails when an identifier of a valid model names nothing.

That test trusts the analysis of the server. `scripts/lsp-requests-vs-scala.py`
does not: it asks the same requests of every reference and supplemental
model (with the files they include and the bodies of their templates) and
of F Prime, and compares with what the Scala reference resolves
(`docs/lsp-oracles.md`). It requires a count above zero for each kind of
symbol and each construct, and asks every listed reference back for its
definition.
