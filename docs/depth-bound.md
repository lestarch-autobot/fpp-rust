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
- The peak at the bound is 39 to 1,706 MiB, and up to 4,984 MiB for a chain of
  100,000 topology imports (the cost of the topologies, not of the depth).
- "Not finished" is time, not depth: the constructs named there cost time
  that grows faster than their depth in the analysis (STATUS.md, "Deep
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
