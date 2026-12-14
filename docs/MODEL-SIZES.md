# Numbers of the model and what they cost

A model holds numbers that its author chooses: the size of an array, of a
port array and of a string, identifiers, priorities, queue and stack sizes,
port indices, the operands of constant expressions. This file lists every
place of the developer tools and of the analysis they share where such a
number decides how much is allocated or how often a loop runs, with its
bound. `fpp-check` accepts a size up to 2^31 - 1 and most other numbers up
to 2^64 (`tests/model-sizes/accepted.txt` has the largest accepted value of
each).

The compiler tools are not bounded here: they follow the reference, which
writes out what it is asked for (`STATUS.md`, "Resource exhaustion").

## Places

| Place | Number | Cost | Bound |
| --- | --- | --- | --- |
| `fpp_diagram/src/lower.rs`, `lower_port_instance` | size of a port array | one drawn port per index | `PORT_INDEX_CAP` = 65,536 ports per diagram, counted by `check_port_count` before any port is made; above it the diagram is refused (`LowerError::TooManyPorts`: `fpp-diagram` status 1, LSP an ordinary error) |
| `fpp_analysis/src/semantics/types.rs`, `default_value` | size of an array | the default value of an array type | constant: `AnonArrayValue::repeated` stores one element and the size |
| `fpp_analysis/src/semantics/anon_array_value.rs`, conversion, `truncate`, `same_elements` | size of an array | a mapping or comparison over the elements | constant for a filled array (`try_map_elements` maps the one element) |
| `fpp_analysis/src/semantics/scala_hash.rs`, `elements_hash` | size of an array | the Scala hash of a value | constant memory; time linear in the size (2^31 - 1 steps of integer arithmetic, 2.8 s measured), since the hash of the reference depends on every element |
| `fpp_analysis/src/semantics/anon_array_value.rs`, `elements()` | size of an array | a list of references, one per element | callers in developer tools check the length first: Python refuses more than `MAX_PARTS` = 65,536 elements with `ValueError` (`within_reach_as_list`) |
| `fpp_analysis/src/semantics/value/display.rs` | size of an array | the text of a value, one part per element | reached by the compiler tools only (error messages of the reference); Python uses `fpp_python/src/text.rs` instead |
| `fpp_python/src/text.rs` | size of an array, length of a string, bits of an integer | `repr`/`str` of a value or type | `MAX_TEXT_BYTES` = 4,096 bytes, `MAX_PARTS` = 65,536 visited values, `MAX_INTEGER_BITS` = 13,606; beyond them the text is cut and marked `...` |
| `fpp_analysis/src/semantics/value/text.rs` | repeated concatenation of a string constant | the text of a string value | a concatenation is a shared tree until it is written out; length capped at 2^31 - 1 UTF-16 units as in the reference (`MAX_LENGTH`); Python refuses to write out more than `MAX_PARTS` bytes (`within_reach_as_text`) |
| `fpp_analysis/src/semantics/java_double.rs` | exponent of a float | zeros of the decimal text | at most 7 zeros: Java switches to exponent form outside 10^-3..10^7 |
| `fpp_analysis/src/semantics/resolve_topology/*port_numbering*` | size of a port array | assignment of port numbers | loops run once per connection, not per index; the size is only compared |
| `fpp_lsp_server` handlers | any | hover, completion, symbols, tokens | no handler writes out a value or iterates to a number of the model; `fpp/diagram` goes through `fpp_diagram` (first row) |
| `fpp_query`, `fpp_format` | any | | work on the syntax tree only; cost follows the length of the text |

Integer constants themselves (`constant a = 1 << 100000`-like growth through
repeated multiplication) are bounded as in the reference (`STATUS.md`).

## When an allocation fails all the same

- **LSP:** the worker process has an allocator with a cap
  (`fpp_lsp_server/src/memory.rs`). An allocation over it ends the worker;
  the supervisor answers every open request with the error
  `the request was not answered: <reason>`, shows the reason to the user and
  starts a new worker (`docs/lsp-robustness.md`).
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
| Compiler tools against the jar and the native image | `scripts/model-sizes.py --reference` | time limit; the references are watched from outside (the native image does not start under `ulimit -v`) |
| Filled array against its elements written out | `scala_hash.rs`, `an_array_of_one_element_hashes_as_its_elements_written_out` | sizes 0..70, 255, 256, 1000, 65,536, 100,003 |

A failure names the model and the tool.
