# The depth bound of the developer tools

The parser, the analysis and the walks over the syntax tree recurse over the
input, as the reference does. They take more stack where little is left
(`fpp_core::stack::grow`), so the depth they reach is limited by memory. The
tools that are not compiler tools put a fixed bound in front of that:

```rust
pub const DEPTH_BOUND: usize = 100_000;   // fpp_core::stack
```

## What the bound is

- **Unit.** Levels of recursion over the input: calls of `grow` within each
  other. One level of nesting of any construct is one level of recursion in the
  parser (`mixed_value` of the tests nests two constructs per level). A
  chain of operators (`a.b.c`, `1 + 1 + 1`, `x[0][0]`) is read in a loop,
  but the tree it makes is as deep as the chain is long: the parser counts
  each link of a chain as a level, so that no tree is built that is deeper
  than the bound.
  The table below says what a nesting of n costs for each construct.
- **Who refuses.** `fpp.parse` and `fpp.analyze` of the Python bindings, with
  and without `timeout=` (`RecursionError`); the language server (the file
  is in the analysis as an empty file with one error diagnostic at its
  start; the server goes on); `fpp-format`, `fpp-diagram` and `fpp-query`
  (one line on standard error, exit status 1).
- **When.** At the level that would be one too many, before it is entered:
  the recursion ends by unwinding, nothing deeper is called.
- **Who does not.** The compiler tools (`fpp-check`, `fpp-to-cpp`, ...) have
  no bound: they accept what memory allows, where the reference accepts what
  the stack of its JVM allows.

### What a nesting of n counts

The bound is on levels of recursion, not on the nesting of the text, and
the two differ by construct and by tool: a construct nested n deep takes
`k n + c` levels. The table is measured by `fpp/tests/depth_table.rs`
(models of `scripts/depth_shapes.py`), which fails when it is not what the
code does. "Parser" is `fpp.parse`; "parser and analysis" is `fpp.analyze`,
the language server, `fpp-diagram` and `fpp-query`; `fpp-format` has its
own parser (the one of the language server, which keeps comments) and
walks the tree it makes. "No bound" is a construct that no recursion
follows: it is accepted at any length (up to the file limit).

<!-- depth-table: written by fpp/tests/depth_table.rs -->
| Construct | Parser: levels | accepts n up to | Parser and analysis: levels | accepts n up to | `fpp-format`: levels | accepts n up to |
| --- | --- | --- | --- | --- | --- | --- |
| `struct_value` | n + 2 | 99998 | n + 2 | 99998 | 4 n + 3 | 24999 |
| `array_value` | n + 2 | 99998 | n + 2 | 99998 | 3 n + 3 | 33332 |
| `mixed_value` | 2 n + 2 | 49999 | 2 n + 2 | 49999 | 7 n + 3 | 14285 |
| `parens` | n + 2 | 99998 | n + 2 | 99998 | 2 n + 3 | 49998 |
| `unary` | 2 | no bound | 2 | no bound | 2 | no bound |
| `binop_left` | n + 2 | 99998 | n + 2 | 99998 | n + 3 | 99997 |
| `binop_right` | n + 2 | 99998 | 2 n + 1 | 49999 | 3 n + 3 | 33332 |
| `dot_chain` | n + 2 | 99998 | n + 2 | 99998 | n + 4 | 99996 |
| `subscript_chain` | n + 2 | 99998 | n + 2 | 99998 | n + 6 | 99994 |
| `subscript_nest` | n + 2 | 99998 | n + 2 | 99998 | 4 n + 3 | 24999 |
| `modules` | n + 2 | 99998 | n + 2 | 99998 | 2 n + 3 | 49998 |
| `modules_distinct` | n + 2 | 99998 | n + 2 | 99998 | 2 n + 3 | 49998 |
| `states` | n + 1 | 99999 | n + 4 | 99996 | 2 n + 5 | 49997 |
| `states_distinct` | n + 1 | 99999 | n + 4 | 99996 | 2 n + 5 | 49997 |
| `choice_chain` | 1 | no bound | 4 | no bound | 6 | no bound |
| `struct_type_chain` | 1 | no bound | n + 2 | 99998 | 5 | no bound |
| `array_type_chain` | 2 | no bound | 3 | no bound | 4 | no bound |
| `alias_chain` | 1 | no bound | 1 | no bound | 3 | no bound |
| `struct_type_default` | n + 3 | 99997 | 2 n + 7 | 49996 | 4 n + 7 | 24998 |
| `const_chain` | 3 | no bound | n + 2 | 99998 | 4 | no bound |
| `const_struct_chain` | 3 | no bound | n + 1 | 99999 | 7 | no bound |
| `const_array_chain` | 3 | no bound | n + 1 | 99999 | 6 | no bound |
| `topology_import_chain` | 1 | no bound | n + 2 | 99998 | 4 | no bound |
| `interface_import_chain` | 1 | no bound | 1 | no bound | 1 | no bound |
| `annotations` | 2 | no bound | 2 | no bound | 3 | no bound |
| `enum_const_chain` | 3 | no bound | n + 2 | 99998 | 8 | no bound |
| `array_size_chain` | 2 | no bound | 3 | no bound | 4 | no bound |
| `sm_state_transitions_up` | n + 2 | 99998 | n + 5 | 99995 | 2 n + 7 | 49996 |
| `component_in_modules` | n + 1 | 99999 | n + 4 | 99996 | 2 n + 7 | 49996 |
| `topology_in_modules` | n + 1 | 99999 | n + 4 | 99996 | 2 n + 4 | 49998 |
| `string_concat_like` | 3 | no bound | 49 | no bound | 6 | no bound |
| `open_parens` | n + 2 | 99998 | n + 2 | 99998 | n + 2 | 99998 |
| `open_states` | n + 1 | 99999 | n + 1 | 99999 | n + 1 | 99999 |
| `open_structs` | n + 2 | 99998 | n + 2 | 99998 | n + 2 | 99998 |
| `open_arrays_type` | n + 1 | 99999 | n + 1 | 99999 | n + 1 | 99999 |
| `tlm_packet_group_expr` | n + 2 | 99998 | n + 5 | 99995 | 2 n + 8 | 49996 |
| `unicode_deep` | n + 2 | 99998 | n + 2 | 99998 | 4 n + 3 | 24999 |
| `crlf_deep` | n + 2 | 99998 | n + 2 | 99998 | n + 2 | 99998 |
<!-- depth-table: end -->

**Memory at the bound.** Every entry (`fpp-query` and `fpp.analyze`
included) stays below 2,048 MiB of peak resident memory on every construct
at the bound and one over: `scripts/depth-bound.py --peak 2048`, in CI with
`--strict-time` (no run may still be going at 60 s). The greatest measured
(Linux x86_64) is 1,695 MiB for `fpp.analyze`, 1,674 MiB for `fpp-diagram`,
1,239 MiB for `fpp-query` and 865 MiB for `fpp-format`.

## The bound on a chain of topology imports

A chain of topology imports (`topology T0 { import T1 }`, `topology T1 {
import T2 }`, ...) is not nested, and the nesting bound says nothing about
it. It has a bound of its own, next to `DEPTH_BOUND` in
`fpp_core/src/stack.rs`:

```rust
pub const IMPORT_CHAIN_BOUND: usize = 6_000;
```

The developer tools that run the analysis (the language server,
`fpp.analyze`, `fpp-diagram`) refuse a model in which a topology starts a chain of more than
6,000 import links, with "the input has a chain of topology imports longer
than 6000 links: not processed" (Python: `RecursionError`; the server: a
diagnostic). The length is the one of the longest path of imports from the
topology, whatever the order of the definitions in the files. `fpp-format`
and `fpp.parse` resolve no import and accept any length. **The compiler
tools are unchanged:** they resolve a chain of any length.

**Why.** The reference keeps for each topology the set of all topologies it
imports through others and folds over it in the order of a Scala hash set,
so the work and the memory are quadratic in the length of the chain, in the
reference and here. Measured on Linux x86_64 (`fpp-check`, which has no
bound, on a chain of n links; the developer tools take the same within
3%):

| Links | Rust: time | Rust: peak | Native image, importer defined first | Native image, imported defined first |
| --- | --- | --- | --- | --- |
| 2,000 | 0.9 s | 82 MiB | - | - |
| 2,800 | 1.8 s | 138 MiB | - | - |
| 2,880 | - | - | 20.0 s | - |
| 2,900 | - | - | stack overflow | 12.6 s |
| 4,000 | 4.0 s | 250 MiB | stack overflow | - |
| 6,000 | 10.3 s | 510 MiB | stack overflow | 120.7 s, 1,177 MiB (6,001 links) |
| 8,000 | 19.1 s | 862 MiB | stack overflow | 312.5 s, 1,970 MiB |
| 12,000 | 49.2 s | 1,838 MiB | stack overflow | - |

The native image is the one built at the pin of the measurement (`3dc48312`). What it accepts
depends on the order of the definitions: with `topology T0 { import T1 }`
first in the file it recurses along the chain and its stack ends between
2,880 and 2,900 links; with the imported topology defined before the one
that imports it there is no recursion, and it accepts 8,000 links in
quadratic time and memory (longer chains were not tried).

**The bound is not above what the native image accepts.** 6,000 is twice
what it accepts in the first order and below what it accepts in the
second, so the developer tools refuse chains that `fpp-check` and the
reference resolve. The condition that a bound is above what the native
image accepts is withdrawn for this bound only (ruling of the ninth
review); `DEPTH_BOUND` keeps it. No bound that finishes inside the deadline of 60 s of
CI is above the second order. 6,000 links take a sixth of that deadline
on this machine, which leaves the factor for the slowest runner.

An earlier version of this table had "2,800 links: 17.4 s; stack overflow
from 2,900" for the native image without naming the order. Those figures
came from an image built at the pin before (`55fe3cc6`) that had stayed in
`target/` when the pin moved, and from the first order only. The scripts
that build or take the native image now refuse one that is not of the pin
(`scripts/check-reference-native.sh`).

A longer chain is refused before any topology is resolved: the pass that
resolves the topologies first takes the longest path of the import graph,
in time linear in the imports and without recursion
(`CheckTopologyDefs::longest_import_chain`), and only where the bound
applies. 6,001 links are refused in 0.1 s (`fpp-diagram`, either order of
the definitions; `fpp_diagram/tests/cli.rs` fails above 5 s, and the
resolution of the 6,000 links below takes 10 s). The check in the
resolution of each topology stays behind it.

`fpp-query` runs no analysis under any rule set: it selects nodes of the
syntax tree, resolves no import, and so accepts a chain of any length
(`fpp_query/tests/import_chain.rs`: 6,001 links, the preset of the
autocoder and a group that selects topologies by their members).

`scripts/depth-bound.py` runs the chain at 5,999, 6,000 and 6,001 links
through every entry with `--strict-time` and `--peak 2048` in CI: accepted,
accepted, refused.

## Why 100,000

The greatest depth that `fpp-check` of the reference accepts, per construct
(`scripts/measure-reference-depth.py`, Linux x86-64, files of at most
16 MiB, 120 s per run; in parentheses what ended the search), and the peak
resident memory of our developer tools just below the bound
(`scripts/depth-bound.py`, the greatest over the eight entries):

| Construct | Native image of the pin | Jar, `-Xss1g` | Our peak at the bound (MiB) | Not finished in 120 s at the bound |
| --- | --- | --- | --- | --- |
| `struct_value` | 3,232 (stack overflow) | 348,160 (timeout) | 855 | - |
| `array_value` | 2,496 (timeout) | 2,528 (timeout) | 590 | fpp-diagram, py-analyze |
| `mixed_value` | 1,136 (timeout) | 1,568 (timeout) | 705 | fpp-diagram, py-analyze |
| `parens` | 4,928 (stack overflow) | 655,360 (timeout) | 437 | - |
| `unary` | 16,646,144 (file limit) | 16,646,144 (file limit) | 39 | - |
| `binop_left` | 39,936 (stack overflow) | 1,736,704 (timeout) | 253 | - |
| `binop_right` | 3,808 (stack overflow) | 557,056 (timeout) | 550 | - |
| `dot_chain` | 4,544 (timeout) | 4,864 (timeout) | 181 | - |
| `subscript_chain` | 65,024 (stack overflow) | 2,949,120 (timeout) | 198 | - |
| `subscript_nest` | 6,144 (stack overflow) | 557,056 (timeout) | 528 | - |
| `modules` | 13 (timeout) | 14 (timeout) | 1396 | fpp-format |
| `modules_distinct` | 13 (timeout) | 14 (timeout) | 1538 | fpp-format |
| `states` | 12 (timeout) | 12 (killed) | 1235 | fpp-diagram, fpp-format, py-analyze |
| `states_distinct` | 12 (timeout) | 12 (killed) | 1238 | fpp-diagram, fpp-format, py-analyze |
| `choice_chain` | 22 (timeout) | 22 (killed) | 981 | - |
| `struct_type_chain` | 4,096 (timeout) | 6,208 (timeout) | 825 | - |
| `array_type_chain` | 4,416 (stack overflow) | 6,272 (timeout) | 649 | - |
| `alias_chain` | 4,672 (stack overflow) | 7,104 (timeout) | 496 | - |
| `struct_type_default` | 3,232 (stack overflow) | 6,080 (timeout) | 1526 | - |
| `const_chain` | 4,352 (stack overflow) | 6,208 (timeout) | 693 | - |
| `const_struct_chain` | 3,904 (timeout) | 5,568 (timeout) | 766 | - |
| `const_array_chain` | 576 (timeout) | 624 (timeout) | 531 | fpp-diagram, py-analyze |
| `topology_import_chain` | 2,880 (stack overflow) | 5,824 (timeout) | 4984 | fpp-diagram, py-analyze |
| `interface_import_chain` | 458,752 (file limit) | 458,752 (file limit) | 715 | - |
| `annotations` | 1,851,392 (file limit) | 1,851,392 (file limit) | 96 | - |
| `enum_const_chain` | 4,096 (stack overflow) | 8,192 (timeout) | 1177 | - |
| `array_size_chain` | 4,416 (timeout) | 4,864 (timeout) | 866 | - |
| `sm_state_transitions_up` | 11 (timeout) | 12 (timeout) | 1238 | fpp-diagram, fpp-format, py-analyze |
| `component_in_modules` | 11 (timeout) | 12 (timeout) | 1706 | fpp-format |
| `topology_in_modules` | 12 (timeout) | 13 (timeout) | 1397 | fpp-format |
| `string_concat_like` | 21 (timeout) | 22 (timeout) | 99 | - |
| `open_parens` | 4,928 (stack overflow) | 671,744 (stack overflow) | 370 | - |
| `open_states` | 3,360 (stack overflow) | 278,528 (timeout) | 803 | - |
| `open_structs` | 3,232 (stack overflow) | 270,336 (timeout) | 750 | - |
| `open_arrays_type` | 3,840 (stack overflow) | 290,816 (timeout) | 524 | - |
| `tlm_packet_group_expr` | 4,928 (stack overflow) | 299,008 (timeout) | 437 | - |
| `unicode_deep` | 3,232 (stack overflow) | not measured | 855 | - |
| `crlf_deep` | not measured | not measured | 544 | fpp-diagram, fpp-query, py-analyze |

- The bound is above every depth that the native image of the pin accepts
  (the greatest is a chain of 65,024 subscripts).
- It is **below** what the jar accepts with a stack of 1 GiB on eight
  constructs (subscript chain 2,949,120; left operator chain 1,736,704;
  parentheses 655,360; and others between 270,000 and 560,000). A bound
  above those would be about 4,000,000 levels, and at 2 to 8 KB per level
  that is 10 to 30 GB at the bound. A file that deep is still compiled by
  the compiler tools; the developer tools refuse it.
- The peak at the bound is 39 to 1,706 MiB. (A chain of 100,000 topology
  imports took up to 4,984 MiB; it has its own bound now, above.)
- "Not finished" is time, not depth: the constructs named there cost time
  that grows faster than their depth in the analysis (HISTORY.md, "Deep
  nesting"). The call with `timeout=` raises `TimeoutError`; the server ends
  the analysis at its time limit.

## At the file limit

The bindings and the server read files of at most 16 MiB. A file of that
size made of one construct is up to 8,380,417 levels deep. `depth-bound.py
--sizes limit` runs all 38 constructs through the eight entries:

| Construct | Levels in 16 MiB | Greatest peak (MiB) | Not finished in 120 s |
| --- | ---: | ---: | --- |
| `struct_value` | 2,095,105 | 2547 | - |
| `array_value` | 8,380,417 | 4110 | - |
| `mixed_value` | 1,676,083 | 2575 | - |
| `parens` | 8,380,417 | 4110 | - |
| `unary` | 16,760,833 | 4110 | - |
| `binop_left` | 4,190,209 | 2358 | - |
| `binop_right` | 2,793,472 | 2504 | - |
| `dot_chain` | 8,380,417 | 4314 | - |
| `subscript_chain` | 5,586,944 | 4239 | - |
| `subscript_nest` | 5,586,944 | 4260 | - |
| `modules` | 1,523,712 | 1960 | - |
| `modules_distinct` | 679,935 | 1747 | - |
| `states` | 598,601 | 2022 | - |
| `states_distinct` | 424,844 | 1869 | - |
| `choice_chain` | 300,052 | 2724 | - |
| `struct_type_chain` | 566,508 | 3305 | - |
| `array_type_chain` | 606,889 | 3737 | - |
| `alias_chain` | 739,004 | 3682 | - |
| `struct_type_default` | 447,187 | 3223 | - |
| `const_chain` | 548,256 | 1832 | - |
| `const_struct_chain` | 485,442 | 1850 | - |
| `const_array_chain` | 548,256 | 1856 | - |
| `topology_import_chain` | 472,065 | 1835 | - |
| `interface_import_chain` | 459,248 | 2117 | - |
| `annotations` | 1,862,315 | 1255 | - |
| `enum_const_chain` | 485,442 | 3938 | - |
| `array_size_chain` | 307,370 | 2468 | - |
| `sm_state_transitions_up` | 424,844 | 1869 | - |
| `component_in_modules` | 1,523,712 | 1960 | - |
| `topology_in_modules` | 1,523,712 | 1960 | - |
| `string_concat_like` | 16,760,833 | 341 | - |
| `open_parens` | 16,760,833 | 4110 | - |
| `open_states` | 1,676,083 | 1756 | - |
| `open_structs` | 2,793,472 | 2569 | - |
| `open_arrays_type` | 16,760,833 | 4110 | - |
| `tlm_packet_group_expr` | 8,380,417 | 4110 | - |
| `unicode_deep` | 2,095,105 | 2547 | - |
| `crlf_deep` | 3,352,167 | 2929 | fpp-diagram, fpp-query |

No process ended by a signal and no interpreter died: every one of the 304
runs returned, raised `RecursionError` or `MemoryError` (the calls with
`timeout=`, whose compiler process has a memory limit), exited with status 0
or 1, or answered (the server). The greatest peak is 4314 MiB (`dot_chain`): a file
of 16 MiB of two-byte links is 8 million tokens, which are read before the
chain is refused.

## Time against the reference at the same depth

The runs that do not finish at the bound, by construct: the time of
`fpp-check` of the native image of the pin at the greatest depth at which it
gives a result within 120 s (the table above), and ours on the same file
(`scripts/depth-time-vs-reference.py`, Linux x86-64, release build). One
level deeper the native image has no result within 120 s on the nested
modules, components, topologies and state transitions, and takes 98 to
109 s on 13 states. On no construct are we slower than the native image
at the same depth, so none is routed as a defect; the last column names
where our time at the bound goes, from profiles (`perf`).

| Construct | Depth | Native image, `fpp-check` | Ours, `fpp-check` | Ours, `fpp.analyze` | Where our time at the bound goes |
| --- | --- | --- | --- | --- | --- |
| `array_value` | 2496 | 59.41 s (status 0) | 0.36 s (status 0) | 0.36 s (status 0) | value conversion (`Value::has_type`, `CheckExprTypes`) |
| `mixed_value` | 1136 | 53.09 s (status 0) | 0.16 s (status 0) | 0.16 s (status 0) | as `array_value` |
| `modules` | 13 | 34.81 s (status 0) | 0.00 s (status 0) | 0.02 s (status 0) | `fpp-format`: replay of nested elements in the parser (`Parser::memoized` copies the syntax events of the element at each level); bindings: the qualified name of every symbol |
| `modules_distinct` | 13 | 34.12 s (status 0) | 0.00 s (status 0) | 0.02 s (status 0) | as `modules` |
| `states` | 12 | 21.03 s (status 0) | 0.00 s (status 0) | 0.02 s (status 0) | Scala hash of the state definitions (`fpp_ast::scala_hash`, each state with all it contains) |
| `states_distinct` | 12 | 21.04 s (status 0) | 0.01 s (status 0) | 0.02 s (status 0) | as `states` |
| `const_array_chain` | 576 | 57.10 s (status 0) | 0.03 s (status 0) | 0.06 s (status 0) | as `array_value` |
| `topology_import_chain` | 2880 | 21.28 s (status 0) | 1.92 s (status 0) | 1.97 s (status 0) | resolution of the imports (`ResolveTopologies`) |
| `sm_state_transitions_up` | 11 | 44.06 s (status 0) | 0.00 s (status 0) | 0.02 s (status 0) | as `states` |
| `component_in_modules` | 11 | 28.52 s (status 1) | 0.01 s (status 1) | 0.03 s (status 0) | as `modules` |
| `topology_in_modules` | 12 | 24.95 s (status 0) | 0.00 s (status 0) | 0.02 s (status 0) | as `modules` |
| `crlf_deep` | 2496 | 0.11 s (status 1) | 0.06 s (status 1) | 0.36 s (status 0) | one diagnostic per invalid character |

`crlf_deep` is not a valid model (its line ends are carriage returns alone):
both report its invalid characters and end with status 1.

Fixed on the way: every pass kept the names of the enclosing scopes in a
vector and entered a scope at its front, which made each pass quadratic in
the depth of nested modules. `fpp-check` took 18 s for 20,000 nested
modules and takes 0.35 s now, 1.9 s at the bound
(`fpp/tests/nested_modules_growth.rs`). Still more than linear at the
bound, and declared: the items of the last column.

## Tests

- `scripts/depth-bound.py`: the 38 constructs of `scripts/depth_shapes.py`
  just below the bound, one level over it and at the file limit, through
  `fpp.parse`, `fpp.analyze`, both with `timeout=`, `fpp-format`,
  `fpp-diagram`, `fpp-query` and the server; each in a process of its own,
  whose status and peak memory are checked. Developer tools workflow, on
  Linux x86-64, Linux aarch64 and macOS; the runs at the file limit on Linux
  x86-64 only, one at a time (they take up to 4.3 GB each).
- `fpp_core/src/stack.rs`: the count is restored after a refusal.
