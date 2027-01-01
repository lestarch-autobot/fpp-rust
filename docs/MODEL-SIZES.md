# Numbers of the model and what they cost

A model holds numbers that its author chooses: the size of an array, of a
port array and of a string, identifiers, priorities, queue and stack sizes,
port indices, the operands of constant expressions. This file lists every
place of the developer tools and of the analysis they share where such a
number decides how much is allocated or how often a loop runs, with its
bound. `fpp-check` accepts the size of an array up to 2^31 - 1, the size of
a string up to the largest `FwSizeStoreType` (a `U16` in these models), and
most other numbers up to 2^64 (`tests/model-sizes/accepted.txt` has the
largest of the tried values that it accepts for each).

The compiler tools are not bounded here: they follow the reference, which
writes out what it is asked for (`HISTORY.md`, "Resource exhaustion").

## Places

| Place | Number | Cost | Bound |
| --- | --- | --- | --- |
| `fpp_diagram/src/lower.rs`, `lower_port_instance` | size of a port array | one drawn port per index | `PORT_INDEX_CAP` = 65,536 ports per diagram, counted by `check_port_count` before any port is made; above it the diagram is refused (`LowerError::TooManyPorts`: `fpp-diagram` status 1, LSP an ordinary error) |
| `fpp_analysis/src/semantics/types.rs`, `default_value` | size of an array | the default value of an array type | constant: `AnonArrayValue::repeated` stores one element and the size |
| `fpp_analysis/src/semantics/anon_array_value.rs`, conversion, `truncate`, `same_elements` | size of an array | a mapping or comparison over the elements | constant for a filled array (`try_map_elements` maps the one element) |
| `fpp_analysis/src/semantics/scala_hash.rs`, `elements_hash` | size of an array | the Scala hash of a value | constant memory. Time: one step per element, as the hash of the reference is defined, in every tool alike. Counted (`Analysis::spend_on_hash`); the analysis of the LSP server computes at most `WORK_AFTER_FIRST_ERROR` units of `HASHED_ELEMENTS_PER_UNIT` = 1,024 elements (next section) |
| `fpp_analysis/src/semantics/anon_array_value.rs`, `elements()` | size of an array | a list of references, one per element | callers in developer tools check the length first: Python refuses more than `MAX_PARTS` = 65,536 elements with `ValueError` (`within_reach_as_list`) |
| `fpp_analysis/src/semantics/value/display.rs` | size of an array | the text of a value, one part per element | reached by the compiler tools only (error messages of the reference); Python uses `fpp_python/src/text.rs` instead |
| `fpp_python/src/text.rs` | size of an array, length of a string, bits of an integer | `repr`/`str` of a value or type | `MAX_TEXT_BYTES` = 4,096 bytes, `MAX_PARTS` = 65,536 visited values, `MAX_INTEGER_BITS` = 13,606; beyond them the text is cut and marked `...` |
| `fpp_analysis/src/semantics/value/text.rs` | repeated concatenation of a string constant | the text of a string value | a concatenation is a shared tree until it is written out; length capped at 2^31 - 1 UTF-16 units as in the reference (`MAX_LENGTH`); Python refuses to write out more than `MAX_PARTS` bytes (`within_reach_as_text`) |
| `fpp_analysis/src/semantics/java_double.rs` | exponent of a float | zeros of the decimal text | at most 7 zeros: Java switches to exponent form outside 10^-3..10^7 |
| `fpp_analysis/src/semantics/resolve_topology/*port_numbering*` | size of a port array | assignment of port numbers | loops run once per connection, not per index; the size is only compared |
| `fpp_lsp_server` handlers | any | hover, completion, symbols, tokens | no handler writes out a value or iterates to a number of the model; `fpp/diagram` goes through `fpp_diagram` (first row) |
| `fpp_query`, `fpp_format` | any | | work on the syntax tree only; cost follows the length of the text |

## Why 65,536 ports

A port of a diagram costs about 4 KB of memory and 210 bytes of JSON
(measured: a component with one port array of 65,536 takes 262 MB, 0.65 s
and 13.9 MB of output in `fpp-diagram`). At the cap a diagram fits the
512 MiB worker of the LSP server, which the test below shows; no larger
value was tried. Tested at 65,535, 65,536 and 65,537 ports in
`fpp-diagram` (`fpp_diagram/tests/cli.rs`,
`a_diagram_draws_the_cap_of_ports_and_not_one_more`, for a component and a
topology) and through `fpp/diagram`
(`fpp_lsp_server/tests/sweep.rs`,
`a_diagram_request_draws_the_cap_of_ports_and_not_one_more`).

## The hash that the analysis asks for by itself, and its bound in the editor

The analysis calls the hash of a value in one place only: the order in
which `matched_port_numbering.rs` visits the component instances connected
to a matched port, when there are more than four (the order of a Scala hash
map). The hash of an instance holds its component, with the types of its
parameters, telemetry channels and records and their default values. On a
component with a parameter of type `array A = [2147483647] U8` and six
instances the reference does not get that far: the jar ends with
`OutOfMemoryError: Java heap space` in `List.fill` (`Type.scala:342`)
after 100 s with its default heap, and the native image had not answered
after five minutes (declared in `HISTORY.md`, "Huge arrays"). No larger
heap was tried, so the time of the reference's hash on this model is not
measured.

fpp-rust computes the hash that the reference defines, one step per
element, in every tool: there is one hash and one order. The order decides
one thing only, which of several unmatched connections is named. So:

- With no unmatched connection, or one, nothing is ordered and nothing is
  hashed: `fpp-check` on the model above ends at once, status 0.
- With two or more, the instances are hashed (a component once, not once
  per instance). `fpp-check`, `fpp-diagram` and `fpp.analyze` of Python
  take the time: about 3 s for 2^31 - 1 elements. Declared.
- The analysis of the LSP server has a bound on this hashing
  (`Analysis::bound_hash_work`): `WORK_AFTER_FIRST_ERROR` = 1,000,000 units
  of 1,024 elements, the number of its budget after the first error, in a
  counter of its own (this hashing comes before the first error). Up to
  1,024,000,000 hashed elements (about 1.4 s) the editor names the
  connection that `fpp-check` names. Beyond, it names none: one error at
  the port matching, `N connections at this port matching have no match;
  fpp-check names the first of them, which the editor does not compute:
  the model has arrays too large to hash here`. The count is of elements,
  not of time, so the diagnostics are the same on every machine.

The editor never names another connection than `fpp-check`.

A hash asked for by name (`Analysis.type_scala_hash` and
`tlm_channel_entry_scala_hash` of Python, and the C++ writer) takes the
same time: declared linear. No LSP handler, `fpp_diagram` or `fpp_query`
function calls one.

Tests: `fpp_analysis/tests/hash_work.rs` (the bound and one unit below it
at 1 to 2^20 elements; nothing hashed for fewer than two unmatched
connections); `fpp_lsp_server/tests/error_budget.rs`,
`the_first_of_several_missing_connections_is_the_one_of_fpp_check` (65,535,
65,536, 65,537, 2^20 and 1,024,000,000 elements against `fpp-check`) and
`beyond_the_bound_on_hashing_no_connection_is_named` (1,024,000,001);
`fpp_lsp_server/tests/sweep.rs`,
`no_request_waits_for_the_hash_of_a_filled_array`;
`fpp_python/tests/test_model_sizes.py`.

Integer constants themselves (`constant a = 1 << 100000`-like growth through
repeated multiplication) are bounded as in the reference (`HISTORY.md`).

## When an allocation fails all the same

- **LSP:** the worker process has an allocator with a cap
  (`fpp_lsp_server/src/memory.rs`). An allocation over it ends the worker;
  the supervisor answers every open request with the error `RequestFailed`
  (-32803) `the request was not answered: <reason>`, where the reason names
  the memory limit, shows the reason to the user and starts a new worker,
  which serves the next request (`docs/lsp-robustness.md`;
  `fpp_lsp_server/tests/robustness.rs`,
  `a_worker_at_its_memory_limit_ends_cleanly`). No model of
  `tests/model-sizes` gets there: the sweep below requires the same worker
  from the first request to the last.
- **Python:** Rust aborts the process on a failed allocation, and nothing in
  the interpreter can catch that. So the bindings do not rely on it: every
  method checks the size of what it would build first and raises
  `ValueError`; `check`/`parse` under a limit run in a child process and
  raise `MemoryError` or `TimeoutError` (`fpp_python/src/pipeline.rs`).

## Tests

`scripts/model-sizes.py --generate tests/model-sizes` writes the models: one
base model, and each of its numbers at 0, 1, 2^16, 2^31 - 2, 2^31 - 1, 2^31,
2^32 - 1, 2^32, 2^63 - 1, 2^63, 2^64 - 1, 2^64, plus the three-million-port
model of the ninth review. `--check` fails when the directory is stale.

| Consumer | Test | Limits per process |
| --- | --- | --- |
| Python, every exported method | `fpp_python/tests/test_model_sizes.py` | 1 GiB address space, 300 s |
| LSP, every request and `fpp/diagram` | `fpp_lsp_server/tests/sweep.rs`, `no_number_of_a_model_ends_the_worker` | worker cap 512 MiB |
| `fpp-diagram` every kind, mode and format; `fpp-query`; `fpp-format` | `scripts/model-sizes.py --developer-tools` | 1 GiB address space, time limit |
| Compiler tools against the jar and the native image | `scripts/model-sizes.py --reference`, weekly in the workflow `model-sizes.yml` | time limit; the references are watched from outside (the native image does not start under `ulimit -v`). Where the reference runs out of 3072 MiB and fpp-rust answers, nothing is compared: those models are named in `tests/model-sizes/reference-out-of-memory.txt`, and the run fails on any other and on a named one that the reference answers |
| Filled array against its elements written out | `scala_hash.rs`, `an_array_of_one_element_hashes_as_its_elements_written_out` | sizes 0..70, 255, 256, 1000, 65,536, 100,003 |

A failure names the model and the tool.
