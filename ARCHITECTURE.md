# Architecture

fpp-rust is a Rust implementation of the FPP tools of
[nasa/fpp](https://github.com/nasa/fpp) (Scala). It is a fork-style import of
[fprime-community/fpp-tools](https://github.com/fprime-community/fpp-tools),
which provides the front end and the developer tools, extended with the
command-line tools and code generators of the reference implementation.

The reference is `nasa/fpp` at commit `8677d76b3ae48669e0c698349f4e3f838b1e9595`,
checked out as the submodule `reference/fpp`. "Matches the reference" always
means byte-identical standard output, standard error, exit status and generated
files.

## The single-implementation rule

There is exactly one lexer, one parser, one AST and one semantic analysis. The
compiler tools (`fpp-check`, `fpp-to-cpp`, ...) and the developer tools (the
language server behind the VS Code, IntelliJ, Neovim and Emacs plugins, the
diagram generator behind the visualizers, the formatter, the query tool, the
Python bindings) all use the same crates. A conformance fix in `fpp_parser` or
`fpp_analysis` is therefore a fix for the editors too, and nobody may copy one
of these crates to change its behavior for one consumer.

```text
                 fpp_lexer ── fpp_parser ── fpp_ast ── fpp_analysis          (shared front end)
                     │            │                        │
      ┌──────────────┼────────────┴───────┬────────────────┼──────────────────┐
      │              │                    │                │                  │
 fpp_lsp_parser   fpp_query          fpp_diagram     fpp_*_writer         fpp_python
 fpp_format                               │          (code generators)    (bindings)
      └────────── fpp_lsp_server ─────────┘                │
                  (editors/)                          fpp (the tools)
```

There is one parser, `fpp_parser`. The formatter and the editor features need
what the compiler tools do not: a lossless tree (every comment, blank and line
continuation in place), and a tree for the rest of a file after a syntax
error. The parser provides both from the one grammar
(`fpp_parser/src/parser/grammar.rs`):

- `fpp_parser::parse_syntax` runs the same grammar functions with two
  switches on: recording (each grammar function that makes a node of the
  lossless tree is wrapped in `Parser::syntax`, which notes where the node
  opens and closes) and recovery (after an error the parser reports it, skips
  to the next element and goes on). The kinds of node are
  `fpp_parser::SyntaxKind`.
- `fpp_parser::parse`, which the compiler tools call, has both switches off:
  no event is recorded, the first error ends the parse as in the reference,
  and the AST, its node numbering and the error text are what they were
  before the switches existed. The conformance suites and
  `scripts/differential-node-ids.py` hold that.
- `fpp_lsp_parser` holds no grammar. It turns the recorded events and the
  tokens of `fpp_lexer` (with the comments and blanks the parser never sees)
  into a Rowan tree (`src/shared.rs`) and offers the typed view of that tree
  to `fpp_format` and `fpp_lsp_server`.

Everything semantic in the language server (diagnostics, hover, definitions,
references, completion candidates) comes from the AST and `fpp_analysis`; the
lossless tree is used for formatting, semantic tokens, document links and the
syntactic context of the cursor.

Tests of the lossless tree (`fpp_lsp_parser/tests`):

- `corpus.rs`: on every `.fpp` file of the reference checkout, the
  supplemental tests, the inputs of the reviews and F Prime, and on ten random edits of each (about
  40,000 texts, two thirds of them invalid), the text of the tree is the
  text parsed, the tree has an error exactly when the compiler tools report
  a syntax error, and its first error is that error, message and place.
- `integration.rs`: the trees of the reference syntax tests, as text.
- `nesting.rs`: nesting of any depth and a chain of operators (`a.b.c...`,
  `1 + 2 + 3...`) of any length are accepted with and without the tree.
  HISTORY.md, "Deep nesting", has the measurements.
- `speed.rs`: parsing takes a bounded multiple of the time of lexing, a
  guard on the speed of the parser that does not depend on the machine.

CI runs them on every pull request (`corpus.rs` in the job "Differential"),
on the inputs of the reviews (`tests/corpus`) as well. No text is exempt.

## The pipeline

Every compiler tool is a prefix of the same pipeline, as in the reference:

```text
source text
  → lex          fpp_lexer                         tokens
  → parse        fpp_parser                        AST (fpp_ast), one TransUnit per file
  → transforms   fpp_parser::resolve_spec_include `include` specifiers inlined
                 fpp_analysis::transform           templates expanded
                 fpp_parser::add_state_enums       state enums of state machines (C++ only)
  → analysis     fpp_analysis::passes              symbols, uses, types, values, semantics
                 (CheckSemantics::tu_list)         result: fpp_analysis::Analysis
  → codegen      fpp_*_writer crates               Lines (fpp_codegen) → files / stdout
```

`fpp_core` underlies all stages: source files, spans, AST node identities and
diagnostics, held in a `CompilerContext` that is installed for the duration of
a run (`fpp_core::run`).

## Crates

| Crate | Responsibility | Origin |
| --- | --- | --- |
| `fpp_core` | Source files, spans, node ids, diagnostics, compiler context | fpp-tools |
| `fpp_lexer` | Tokens | fpp-tools |
| `fpp_parser` | Recursive-descent parser, include resolution, state enums | fpp-tools |
| `fpp_ast` | AST and visitors | fpp-tools |
| `fpp_analysis` | Analysis data structure, analyzers, check passes, semantic model, dependencies | fpp-tools |
| `fpp_errors` | Rich (snippet) diagnostic rendering for the developer tools | fpp-tools |
| `fpp_fs`, `fpp_util`, `fpp_macros` | File reading for includes, helpers, derive macros | fpp-tools |
| `fpp_lsp_parser`, `fpp_format`, `fpp_query`, `fpp_diagram`, `fpp_lsp_server`, `fpp_python*`, `editors/` | Developer tools: lossless syntax tree, formatter, query, diagrams, language server, Python bindings, editor plugins | fpp-tools |
| `fpp_scala` | Scala compatibility: the hash codes of the Scala runtime (MurmurHash3 products, strings, lists, options, big integers, doubles) and the iteration order of its immutable sets and maps (`Set1`..`Set4`, CHAMP tries). `fpp_ast::scala_hash` and `fpp_analysis::semantics::scala_hash` hash the syntax tree and the semantic objects with it; a site that iterates such a collection in the reference cites the Scala site, and [docs/SCALA-COLLECTIONS.md](docs/SCALA-COLLECTIONS.md) lists every such site of the reference with its handling. | new |
| `fpp_codegen` | Shared code-generation infrastructure: `Line`, indentation, line utilities | new |
| `fpp_fpp_writer` | AST dump (`ast_writer`), FPP source writer (`fpp_writer`), location-specifier writer | new |
| `fpp_cpp_writer` | C++ generator | new (shared writer layer; generators in progress) |
| `fpp_dict_writer` | JSON dictionary generator | new |
| `fpp_layout_writer` | Topology layout generator | new |
| `fpp_xml_fpp_writer` | F Prime XML to FPP translator, with its XML reader | new |
| `fpp` | The command-line tools: one binary per reference tool plus the `fpp` multi-tool | new (replaces the fpp-tools demo binary) |

### The `fpp` crate (command-line tools)

```text
fpp/src/
  bin/<tool>.rs          one three-line binary per tool: `fpp::main("<tool>")`
  lib.rs                 dispatch from a tool name to its module
  scopt.rs               option parser that reproduces scopt (usage text, errors)
  tool.rs                Tool, ToolError, the run frame, input-file parsing
  reference_emitter.rs   diagnostics rendered in the reference format
  version.rs             the version string
  locale.rs              the locale of the process as the Java runtime sees it: one
                         answer for the character set and the language of upper case
  locale/{glibc,archive}.rs   the lookup of a locale in the files of the GNU C library
  native_encoding.rs     arguments, file names and streams in the character set of the locale
  runtime_options.rs     the run-time options of the native image of the reference (`-D`, `-Xmx`,
                         `-XX:`): taken out of the arguments before the tool reads them
  tools/<tool>.rs        one module per tool: TOOL = name + command line + run()
  tools/multi.rs         the `fpp <command>` multi-tool
```

A tool module is deliberately thin: it declares the command line (the same
options, in the same order, as the Scala `OParser` of the tool), calls the
pipeline stages, and maps the result to `ToolResult`. All real work lives in
the library crates so that the LSP and the Python bindings can reuse it.

`Tool::main` parses the options, installs a `CompilerContext` whose emitter is
the `ReferenceEmitter`, runs the tool, prints the first error on standard error
and returns the exit status (0, or 1 on any error).

## From Scala to Rust

Paths are relative to `reference/fpp/compiler`.

| Scala | Rust |
| --- | --- |
| `lib/.../syntax` (`Lexer`, `Token`) | `fpp_lexer` |
| `lib/.../syntax` (`Parser`, `ParserState`) | `fpp_parser` |
| `lib/.../ast` (`Ast`, `AstNode`, `Locations`, visitors, transformers) | `fpp_ast`; locations and node data in `fpp_core` |
| `lib/.../transform/ResolveSpecInclude` | `fpp_parser::resolve_spec_include` |
| `lib/.../transform/AddStateEnums` | `fpp_parser::add_state_enums` |
| `lib/.../transform/ExpandTemplates` | `fpp_analysis::transform` |
| `lib/.../analysis/Analysis.scala`, `UsedSymbols.scala` | `fpp_analysis::analysis`, `fpp_analysis::used_symbols` |
| `lib/.../analysis/Analyzers` | `fpp_analysis::analyzers` |
| `lib/.../analysis/CheckSemantics` | `fpp_analysis::passes` (one module per pass, same names in snake case) |
| `lib/.../analysis/ComputeDependencies` | `fpp_analysis::passes::compute_dependencies` |
| `lib/.../analysis/Semantics` | `fpp_analysis::semantics` |
| `lib/.../codegen/Line.scala`, `Indentation.scala`, `LineUtils.scala` | `fpp_codegen` |
| `lib/.../codegen/AstWriter.scala`, `FppWriter.scala`, `LocateDefsFppWriter.scala` | `fpp_fpp_writer` |
| `lib/.../codegen/CppWriter`, `ComputeGeneratedFiles.scala`, `TypeUtils.scala` | `fpp_cpp_writer` |
| `lib/.../codegen/DictionaryJsonWriter` | `fpp_dict_writer` |
| `lib/.../codegen/LayoutWriter` | `fpp_layout_writer` |
| `lib/.../codegen/XmlFppWriter` | `fpp_xml_fpp_writer` |
| `lib/.../util/Error.scala` | error text: `fpp_analysis::errors` and the pass that reports it; rendering: `fpp::reference_emitter` |
| `lib/.../util/Location.scala` | `fpp_core` spans; rendering in `fpp::reference_emitter` |
| `lib/.../util/Tool.scala`, `Options.scala`, `Version.scala` | `fpp::tool`, `fpp::scopt`, `fpp::version` |
| `lib/.../util/File.scala` | `fpp_core::File`, `fpp::tool` |
| `lib/.../util/Result.scala` | `Result` / `ControlFlow`; errors are emitted as diagnostics |
| `tools/fpp/.../fpp-<tool>.scala` | `fpp/src/tools/<tool>.rs` |
| `tools/fpp/.../fpp.scala` | `fpp/src/tools/multi.rs` |

## Shared code generation: `fpp_codegen`

All generators produce `Vec<Line>` and write it once. This is a direct port of
the Scala `Line`/`LineUtils`, with the same function names in snake case, so
generator code can be ported almost line by line:

- `Line { string, indent }`; `Display` writes the indentation (none for a
  blank line); `write_lines` writes lines with `\n`.
- `Line::join_lists`, `add_prefix`, `add_prefix_indent`, `add_suffix`,
  `add_prefix_and_suffix`, `add_prefix_line`, `add_postfix_line`, `flatten`,
  `blank_separated`, `flatten_with_prefix_line`.
- `line_utils`: `INDENT_INCREMENT` (2), `indent_in`, `line`, `lines` (Scala
  `stripMargin` + `split`), `lines_opt`, `add_blank_prefix`,
  `add_blank_postfix`, `add_separators`, `flatten_with_blank_prefix`,
  `intersperse_list`, `intersperse_blank_lines`.

Rules: indentation is always a property of a `Line`, never spaces inside its
string; a generator that needs a helper that more than one crate will use adds
it here (in a small PR of its own). The C++ document model (`CppDoc`) is
specific to C++ and lives in `fpp_cpp_writer::cpp_doc`, shared by units C1–C3.

## The C++ writer layer (`fpp_cpp_writer`)

Shared by units C1–C3; each module names the Scala file it ports. A generator
for one kind of definition is a module with a `write(&mut CppWriterState, &def)
-> CppWriterResult` function that builds a `CppDoc` and hands it to
`cpp_writer::write_cpp_doc`.

| Module | Scala | API |
| --- | --- | --- |
| `cpp_doc` | `CppDoc.scala` | The document model: `CppDoc`, `HppFile`, `Member` (`Class`, `Lines`, `Function`, `Namespace`), `ClassMember` (also `Constructor`, `Destructor`), `Param`, `Type` (hpp and cpp spelling), `SvQualifier`, `LinesOutput` (`Hpp` by default), `FileBanner`. |
| `cpp_doc::hpp_writer`, `cpp_doc::cpp_writer` | `CppDocHppWriter`, `CppDocCppWriter` | `write(&CppDoc) -> Vec<Line>` and `write(&CppDoc, cpp_file_name_base) -> Vec<Line>`: the lines of the hpp file and of one cpp file. Members with a `cpp_file_name_base` go to that cpp file only. |
| `cpp_doc::writer` | `CppDocWriter` | Comments and bodies: `write_banner_comment`, `write_comment`, `write_doxygen_comment`, `write_doxygen_post_comment`, `write_function_body`, `left_align_directive`. |
| `cpp_writer_state` | `CppWriterState` | `CppWriterState`: the analysis plus the options (`dir`, `guard_prefix`, `path_prefixes`, `tool_name`) and the `location_map` of generated files. Names: `get_name`, `get_namespace`, `get_namespace_ident_list`, `write_symbol`, `write_symbol_as_ident`. Include guards: `include_guard_from_qualified_name`, `include_guard_from_prefix`. Paths: `get_relative_path`, `get_include_path`, `write_include_directives` (the `#include`s of the symbols a definition uses). |
| `compute_cpp_files` | `ComputeCppFiles`, `ComputeAutocodeCppFiles` | `file_names::*` (the base name of every generated file), `add_mappings` / `add_hpp_mapping` / `add_cpp_mapping` (record a file; a second definition generating it is the error `duplicate C++ file`), `autocode_files`. |
| `cpp_writer` | `CppWriter`, `AutocodeCppWriter` | `CppWriterError`, `CppWriterResult`, `Mode`, `TestHelperMode`, `phases`, `create_cpp_doc`, `write_cpp_doc` / `write_hpp_file` / `write_cpp_file`, `write_id`, `header_line`, `system_header_string`, and `autocode_tu_list`, which calls the `write` function of each construct module. |
| `utils` | `CppWriterUtils` | `wrap_in_*` (scopes, namespaces, enums, `if`, `for`, `switch`, `#if` directives), `add_access_tag`, `add_*_comment`, `lines_member`, `lines_class_member`, `write_enum_constant`, `write_function_call`, `write_sum`, `write_var_decl`, `write_member_decl`, `write_string_size`, `write_static_serialized_size_expr`, `write_ostream_operator`, `function` (a plain member function), `serial_buffer_params`, the standard header lists. |
| `type_cpp_writer`, `value_cpp_writer`, `format_cpp_writer` | same names | `get_name(&state, &type)`; `write(&state, &value)`, `write_struct_members`, `equal` (two values are the same); `write(&format, &type)`, `write_field`. |
| `annotation_cpp_writer`, `formal_params_cpp_writer` | same names | The annotation of a definition as comment lines or as a string (`write_pre_comment`, `as_string`, `as_string_opt`); formal parameters as `Param`s (`write`, `get_formal_param_type`). |
| `port` | `PortCppWriter/*` | Besides `write`: the names of the classes of a port (`get_input_port_class_name`, `get_output_port_class_name`, `get_port_buffer_name`, `get_port_serializer_name`) and of its parameters (`write_param_names`, `get_serializer_param_names`, ...). |

State machines and topologies (unit C3) follow the Scala sources file by
file:

| Module | Scala | Content |
| --- | --- | --- |
| `state_machine` | `StateMachineCppWriter` | The class `<Name>StateMachineBase` of an external state machine: state and signal enumerations, `initBase`, one `sendSignal_*` function per signal, pure virtual actions and guards. |
| `state_machine::entry_fns` | `StateMachineEntryFns` | The `enter_*` functions of states and choices. |
| `state_machine::utils` | `StateMachineCppWriterUtils` | Names, parameter types, calls of actions and guards, transitions. |
| `topology` | `TopologyCppWriter` | The files `<Name>TopologyAc.{hpp,cpp}`; one submodule per Scala file: `constants` (`TopConstants`), `config_objects` (`TopConfigObjects`), `component_instances` (`TopComponentInstances`), `helper_fns` (`TopHelperFns`), `setup_teardown_fns` (`TopSetupTeardownFns`), `components` (`TopComponents`: the direct port calls under `FW_DIRECT_PORT_CALLS`), `utils` (`TopologyCppWriterUtils`). The module itself is `TopologyCppWriter.scala` with `TopComponentIncludes.scala` and `TopTlmPacketIncludes.scala`, which are a few lines each. |
| `topology::top_component` | `ComponentCppWriter/TopComponentCppWriter` | The direct port call functions of one component. It sits with its only caller, `topology::components`, and takes the port helpers from `component::utils` (`ComponentCppWriterUtils`). |
| `topology::tlm_packet_set` | `TlmPacketSetCppWriter` (a top-level writer in Scala) | The files `<Name>TlmPacketsAc.{hpp,cpp}` of a telemetry packet set. It sits under `topology` because the topology writer is its only caller. |

Where the reference iterates over a Scala hash set or hash map, the generator
reproduces the order with `fpp_scala` (the hash functions
and the traversal order of the Scala immutable collections).

Rules: a generator never writes to a file itself and never formats
indentation; an unfinished generator returns `CppWriterError::NotImplemented`.
Changes to these modules after units C2/C3 started are additive.

### Components (unit C2, `fpp_cpp_writer::component`)

One module per Scala writer of `ComponentCppWriter/`; every function takes the
shared `ComponentCppWriterUtils` (`utils`, the port of
`ComponentCppWriterUtils.scala`: the component, its sorted ports, commands,
events, channels, parameters, containers, records and state machine instances,
and the names of everything generated for them).

| Module | Scala | Writes |
| --- | --- | --- |
| `component` (`mod.rs`) | `ComponentCppWriter` | `write`: the base class `<C>ComponentAc.{hpp,cpp}`; `write_port_connections` (shared with the tester base); `for_each_component` |
| `dispatch` | `ComponentCppWriter` (dispatch part) | `doDispatch` and `dispatchCurrentMessages` of a queued or active component |
| `utils` (`utils::accessors`, `utils::messages`, `utils::helpers`), `port_types`, `names`, `members` | `ComponentCppWriterUtils` | the data of a component shared by its writers (`utils`); its lookups and type names (`accessors`); event formats, queue-full behavior and message sending (`messages`); free helper functions (`helpers`); types, parameters and return types of its ports; generated names; constructors of class members |
| `internal_error` | `InternalError` (`util/Error.scala`) | `internal_error` stops on a broken analysis invariant; the entry points run in `catching`, so the tool reports `internal error: ...` with status 1 and never panics; this needs unwinding, so the crate does not compile with `panic = "abort"` (rationale in the module) |
| `fixture` (tests only) | | analyzes an inline model and hands its component to a unit test |
| `ports`, `input_ports`, `output_ports`, `internal_port` | `ComponentPorts`, `ComponentInputPorts`, `ComponentOutputPorts`, `ComponentInternalPort` | port getters, connectors, handlers, handler bases, invokers, hooks, variables |
| `commands`, `events`, `telemetry`, `parameters`, `data_products` | `ComponentCommands`, ... | the members for each dictionary element kind |
| `state_machines`, `internal_state_machines`, `external_state_machines` | `ComponentStateMachines`, ... | state machine instances inside a component |
| `impl_writer` | `ComponentImplWriter`, `ImplCppWriter`, `ComputeImplCppFiles` | `-t`: `<C>.template.{hpp,cpp}` |
| `test` (`mod.rs`) | `TestCppWriter`, `TestImplCppWriter`, `ComputeTestCppFiles`, `ComputeTestImplCppFiles` | `-u` and `-u -t`: which files exist and which writer writes them, by `TestHelperMode` |
| `test::utils` | `ComponentTestUtils` | names and parameters of the test harness |
| `test::tester_base_writer`, `test::tester_base_functions`, `test::tester_base_static_functions`, `test::external_parameter_delegate`, `test::history` | `ComponentTesterBaseWriter`, `ComponentHistory` | `<C>TesterBase.{hpp,cpp}` |
| `test::gtest_base_writer` | `ComponentGTestBaseWriter` | `<C>GTestBase.{hpp,cpp}` |
| `test::impl_writer`, `test::main_writer` | `ComponentTestImplWriter`, `ComponentTestMainWriter` | `<C>Tester.{hpp,cpp}`, `<C>TesterHelpers.cpp`, `<C>TestMain.cpp` |

`fpp-to-cpp -u` records the autocode files before the test harness files (as
the reference does), so duplicate checks and `-n` cover both, but it writes
only the test harness.

## The JSON dictionary: `fpp_dict_writer`

`fpp-to-dict` output is compared byte for byte, so the crate reproduces the
libraries behind the Scala writer, not just the encoder:

- `encoder/` ports `DictionaryJsonEncoder.scala` (`types`, `values`,
  `symbols`, `entries`); `writer` ports `DictionaryJsonWriter.scala` and the
  duplicate-file check of `ComputeGeneratedFiles`.
- `json` is the Circe document model: objects keep insertion order,
  `deep_merge` is Circe's, and `write` is `Printer.spaces2` (the layout of
  Circe, so it does not go through `fpp_codegen`). It streams to the file,
  and an array that repeats one value is held as the value and a count.
- `number` prints doubles as `java.lang.Double.toString` does (JDK 19 and
  later): the shortest decimal that rounds to the double, the closest one if
  there are several. Its unit test holds a table computed by a JVM.
- Type definitions and constants are Scala immutable sets of JSON values, and
  the reference prints them in the iteration order of that set. The set
  derives from the hash set of used symbols, so it is a CHAMP `HashSet`
  whatever its size. `fpp_scala` ports the hashes (MurmurHash3,
  `String.hashCode`, `BigInteger.hashCode`) and the iteration order of the
  CHAMP `HashSet` and of `Set1`..`Set4` (used where the reference builds a
  small set or map directly); `json_hash` ports the Circe `Json` hash codes.
  Their unit tests hold values computed with the reference jar.
- `fpp_layout_writer::java_files` reproduces the observed behavior of
  `java.nio.file.Files.createDirectories` and `java.io.File.listFiles` (API
  documentation and `scripts/jdk-probe/FilesProbe.java`, no source) that
  decides what `fpp-to-layout` creates and which uncaught exception the
  reference ends with (`ToolError::UncaughtException`: the first line of the
  report of the JVM, without the stack trace).
- Invariant: the generators (`fpp_dict_writer`, `fpp_layout_writer`) run only
  after `tool::check` saw no error, so they index the maps of the analysis
  directly and panic if a fact the checks establish is broken, where the
  reference throws an internal error. The crate documentation lists the
  facts; the `invariant_*` supplemental tests pin the inputs that the checks
  must reject.

## F Prime XML to FPP: `fpp_xml_fpp_writer`

A port of `codegen/XmlFppWriter`: one module per Scala file (`array_`,
`component_`, `enum_`, `formal_params_`, `port_`, `struct_`,
`tlm_packet_set_`, `topology_xml_fpp_writer.rs`), and `xml_fpp_writer.rs` for
`XmlFppWriter.scala` (`File` with its node queries, `fpp_builder`). The modules
build `fpp_ast` nodes with empty spans and print them with
`fpp_fpp_writer::fpp_writer`; there is no second printer.

- **The XML reader is hand-written** (`xml/`, about 2100 lines, no
  dependency). The reference reads with Xerces of the JDK through `scala.xml`,
  and what it observes reaches the output: the text of `Node.toString` is in
  error messages and annotations, and a malformed document is reported with
  the message, line and column of Xerces. No XML crate reproduces these (a
  crate has its own messages and positions, and most drop what `scala.xml`
  keeps or keep what it drops), so a wrapper around one would be a second
  reader anyway. `xml/reader.rs` (tags, attributes and references in
  `xml/reader/tags.rs`) follows the scanners of the document
  (prolog, elements, attribute values, references, content, the limits of
  the JDK on depth, attributes and entity references; a DOCTYPE is
  rejected), `xml/declaration.rs` the XML declaration and the change of
  encoding, `xml/entity.rs` and `xml/entity_11.rs` the entity scanners of XML
  1.0 and 1.1 (`XMLEntityScanner`, `XML11EntityScanner`: the buffer of 8,192
  characters and its loads, line ends, names, literals and content, on
  which the positions of errors depend), `xml/stream.rs` the input stream
  below them (`RewindableInputStream`), `xml/readers.rs` the readers of
  Xerces (UTF-8, UTF-16, UCS-4, US-ASCII and where each reports a malformed
  byte), `xml/jvm_reader.rs` readers that read as `InputStreamReader`
  and `BufferedReader` of the Java runtime are seen to (no port: see
  `docs/PROVENANCE.md`), `xml/decode.rs` the choice of one by the name of the
  encoding, `xml/charsets.rs` the
  single-byte charsets of the Java runtime, EBCDIC included (a table
  generated from it by `tools/Charsets.java`, which
  `scripts/check-charsets.sh` regenerates and compares in CI; a crate such
  as `encoding_rs` follows the WHATWG tables, which differ from those of
  Java), `xml/multibyte.rs` its multi-byte charsets (`multibyte.bin`: a
  trie over the bytes of a character for each state of a decoder, generated
  by `tools/Multibyte.java` and checked in the same way), `xml/iscii91.rs` and `xml/iso2022cn.rs` the two decoders
  that a trie cannot describe, written from IS 13194 and RFC 1922 and
  compared with the runtime by `scripts/check-jdk-probes.sh`, `xml/chars.rs` the character classes of
  XML 1.0 and 1.1, and `xml/node.rs` the tree of `scala.xml` with `text`,
  the namespace scope and `toString`.
- `java.rs` holds the pieces of the Java runtime the reference relies on:
  `String.split`, `trim`, and integers of any size. `collator.rs` is the
  collator of the root locale, which orders the listing of a directory
  (elements generated by `tools/Collation.java`).
- Where the reference throws on a document (an empty qualified name), the
  port returns an error with the message of the exception: no input makes
  it panic.
- The tool (`fpp/src/tools/from_xml.rs`) reads the bytes and renders the
  errors: the system identifier of a document is the URI that Java makes of
  its path, and a directory is read as the listing that Java reads from it.

## The parser (`fpp_parser`)

`fpp_parser::parser` is a port of `Parser.scala`. The grammar
(`parser/grammar.rs` and its modules, one per area of the grammar: `common`,
`definition`, `component`, `state_machine`, `topology`, `template`, `expr`)
is recursive descent, one function per Scala production, in the order of
`Parser.scala` within a module. What makes it reproduce the reference diagnostics is in
`parser.rs`: the Scala parser combinators report the failure that got
furthest into the input (the first one on a tie) and remember it across
alternatives (`lastFailure`), and `~!` commits to an alternative. `Parsed`,
`Scope` and the `select`/`or_else`/`opt`/`rep` helpers implement exactly
those rules; `parser/sequence.rs` ports `elementSequence` and the annotation
handling.

The same parser serves the developer tools: with a `Recovery` state it goes on
after an error, reports it and returns a partial tree. The compiler tools stop
at the first syntax error, and read and parse the input files one at a time,
so an error in a file is reported before a later file is opened
(`fpp::tool::parse_files`).

Lexer errors are collected while scanning; the reference prints all of them
for a file, so the tool layer renders every lexer error and only the first
error of any other kind.

Nesting is not limited, as in the reference. A production that can contain
itself, and each walk over the tree (`fpp_ast::visit`, the writers, the
formatter), goes one level deeper through `fpp_core::stack::grow`, which
takes more stack when little is left; the tools run on a thread with a
1 GiB stack (`fpp::main`; less where the address space is limited) for the
code that cannot, such as dropping a deep tree.

## Errors and locations

The reference prints an error as

```text
fpp-check
/abs/path/file.fpp:2.25
array B = [3] A default [ 1, 2 ]
                        ^
error: cannot convert [2] Integer to array B
```

- Library crates report errors as `fpp_core::Diagnostic`s (`.emit()`), and
  return `ControlFlow::Break` / `Err`. They never print and never exit.
- A `panic!`, `expect` or `unreachable!` states an invariant of the
  implementation; an error in the input is always a diagnostic. If an
  invariant breaks, `fpp::main` (the panic hook) prints the tool name and
  `internal error: <message> (<file>:<line>)` and the tool exits with status
  1: no Rust backtrace reaches the user, and a wrong result is never written.
  The other consumers contain it as well: the Python bindings turn it into
  an exception, and the LSP server stops that analysis run, keeps what was
  analyzed and stays up (`fpp_lsp_server::analysis`).
- The language server is a supervisor and a worker process, so that no input
  can hang it, exhaust memory or end it: [docs/lsp-robustness.md](docs/lsp-robustness.md).
- The **message** of a diagnostic is the reference text after `error: `
  (`Error.scala`). What the reference prints after that line are the child
  messages of the diagnostic. The kind of a child
  (`fpp_core::DiagnosticMessageKind`) says how each side shows it:

  | Kind (builder methods) | Reference format | Editors (`fpp_errors`, LSP) |
  | --- | --- | --- |
  | `Note` (`span_note`, `note`) | `<message>:` and the location; without a location `note: <message>` | labelled span / note |
  | `Primary` (`span_annotation`, `annotation`) | `<message>` and the location, no colon | primary label / message |
  | `ReferenceLine` (`span_reference_line`, `reference_line`) | as `Primary`; an empty message with a location prints the location alone | not shown |
  | `EditorNote` (`span_editor_note`, `editor_note`) | not printed | labelled span / note |
  | `Cause` (`span_note_diagnostic`) | a second error block (`InterfaceImplements`, `InterfaceImport`) | note |

  Where the reference text has no editor equivalent (locations inline in a
  sentence, blank lines, a location without a heading), an error carries a
  `ReferenceLine` for the reference and an `EditorNote` saying the same for
  editors. `Diagnostic::unlocated()` marks the two errors that the reference
  prints without a location.
- `fpp::reference_emitter` renders the first error diagnostic in the reference
  format — tool name, location, source line, caret, `error: ` message,
  children — and drops the rest: the reference tools stop at the first error.
  The exception is the lexer: the reference reports every invalid character of
  a file, so all leading `invalid token` errors of one file are rendered
  (`fpp_parser::INVALID_TOKEN_PREFIX`).
- Some analysis passes emit an error and still return `Continue`. A tool must
  not generate output from such an analysis: `fpp::tool::check` fails when the
  pass broke off *or* an error diagnostic was emitted
  (`reference_emitter::error_reported`).
- Where the reference has no error and ends with an uncaught exception, the
  diagnostic is the located error an editor shows, plus a child of kind
  `DiagnosticMessageKind::ReferenceException` that holds the exception class
  and message (`SemanticError::reference_exception`,
  `Diagnostic::reference_exception`). The reference format prints
  `Exception in thread "main" <exception>` in place of the diagnostic, without
  the JVM stack trace; the language server, the snippet renderer and the
  Python bindings leave the child out. HISTORY.md lists the inputs.
- Locations are rendered by `fpp_core::SpanData::reference_location`
  (`Location.toString`): lines end at `\n` only (a `\r` stays in the source
  line), columns count UTF-16 code units as on the JVM, and an error at the
  end of the input prints `<file>: end of input`.
- Locations are `file:line.column`, 1-based; a file is named by its absolute
  normalized path, standard input by `stdin`; a location in an included file
  or template expansion is followed by `  included at ...` / `  expanded at ...`.
- Errors without a location (a file that cannot be opened) are
  `ToolError::Message` and print as `<tool>` / `error: <message>`.
- Option errors come from `fpp::scopt` (`Error: ...` /
  `Try --help for more information.`).
- The developer tools keep using `fpp_errors` (snippets with annotations) on
  the same diagnostics.
- Where the reference iterates over an unordered Scala `Map`, the order of the
  Scala standard library decides which error comes first.
  `fpp_scala` reproduces that order where it is
  observable.

## Analysis API for the tools and generators

`fpp_analysis::Analysis` is the result of the analysis, as in the reference.
Entry points, each taking the parsed translation units:

| Entry point | Scala | Used by |
| --- | --- | --- |
| `ExpandSyntaxAndEnterSymbols::tu_list` | `ExpandSyntaxAndEnterSymbols` | `fpp-locate-defs`, `fpp-depend -g/-u` |
| `ExpandSyntaxAndEnterSymbols::tu_list_unexpanded` | `ResolveSpecInclude` + `EnterSymbols` (no template expansion) | `fpp-filenames` |
| `CheckSemantics::tu_list` | `CheckSemantics` | `fpp-check`, `fpp-locate-uses`, the generators |
| `ComputeDependencies::tu_list` | `ComputeDependencies` | `fpp-depend` |
| `compute_framework_dependencies` | `ComputeFrameworkDependencies` | `fpp-depend -f` |
| `UsedSymbols::tu_list` | `UsedSymbols` on each member | `fpp-locate-uses` |

The dependency analysis fills the fields `input_file_set`, `level`,
`dependency_file_set`, `direct_dependency_file_set`,
`missing_dependency_file_set`, `include_dictionary_deps` and
`dependency_tu_map` of `Analysis`; `Analysis::included_file_set()` is the
set of included files. These fields were added by unit B.

**Breaking change (review of unit B).** Integer values are arbitrary
precision: `IntegerValue`, `PrimitiveIntegerValue::value`, the value of an
`EnumConstantValue` and `Analysis::get_big_int_value` hold a
`num_bigint::BigInt` instead of an `i128`. So do the integers of the
semantic model that the reference keeps as `BigInt`: identifiers and opcodes
(`CommandOpcode`, `EventId`, `ParamId`, `TlmChannelId`, `TlmPacketId`,
`RecordId`, `ContainerId`, the keys of the dictionary entry maps), the base
and maximum identifier of a component instance, and priorities, queue sizes,
stack sizes and CPUs. Their accessors are named as in the reference
(`get_nonnegative_big_int_value`, `get_big_int_value_opt`). Port numbers,
array sizes and phases stay machine integers, as in the reference. An
`AnonArrayValue` no longer exposes a vector: use `len`, `iter`, `get` and
`repeated_element`, because a default value is one element and a count. The
members of an `AnonStructValue` are an `Arc<IndexMap<..>>` (build one with
`AnonStructValue::from`), because the default value of a struct type shares
the default values of its member types.

Names of generated files: `fpp_cpp_writer::computed_names`
(`ComputeGeneratedFiles`, `ComputeCppFiles` and the file-name functions of
`CppWriterState`), shared by `fpp-filenames`, `fpp-depend` and the C++ and
dictionary generators. Location specifiers:
`fpp_fpp_writer::locate_defs_writer` (`LocateDefsFppWriter`).

## Tests

| Kind | Where | Expected output comes from | Run by |
| --- | --- | --- | --- |
| Reference suites | `reference/fpp/compiler/tools/*/test` (submodule, never edited) | nasa/fpp | `scripts/conformance.py` |
| Supplemental tests | `tests/supplemental/<tool>/<test>/` | the Scala tools at the pinned commit, via `scripts/supplemental.py --update` | `scripts/conformance.py`, reported separately |
| Unit tests | next to the code (`#[cfg(test)]`, `tests/` of a crate) | the author | `cargo test --workspace` |
| CLI differential | `scripts/differential-cli.sh` | the Scala tools, live | CI |
| Corpus differential | `scripts/differential-corpus.py <dir>` (analysis tools and `fpp-to-cpp` on every `.fpp` below a directory) | the Scala tools, live | by hand |
| Error-path differential | `scripts/differential-errors.sh` (`fpp-check` and `fpp-to-cpp` on seeded invalid models: an error behind includes, template expansions, annotations, blank lines and comments, or an error that prints five or more elements in the order of a Scala hash collection, `tests/generators/unit-s/errors.py`; 200 fixed seeds and 200 that change with the CI run, printed for repetition) | the Scala tools, live | CI |
| Syntax differential | `scripts/differential-syntax.py <tool> [options] -- <dir>` (one tool on every `.fpp` below a directory), `scripts/fuzz-syntax.py` (mutated inputs) | the Scala tools, live | by hand |

`conformance/known-failures.txt` lists the reference and supplemental tests
that do not pass; CI fails when any other test fails. `scripts/coverage.sh` reports
coverage per crate over all of the above, which is how units find behavior
that needs a supplemental test. Each unit owns `tests/supplemental/<tool>/` of
its tools.

## Unit ownership

Units work in parallel; each owns the files below and does not edit the files
of another unit. Shared files (marked) change only in small dedicated PRs.

| Unit | Scope | Files |
| --- | --- | --- |
| 0 Foundation (shared) | Workspace, CLI frame, codegen infrastructure, harness, CI | `fpp/src/{lib,scopt,tool,reference_emitter,version}.rs`, `fpp/src/tools/{mod,multi}.rs`, `fpp/src/bin/`, `fpp_codegen/`, `scripts/`, `conformance/` (the known failures are edited by script), `tests/supplemental/fpp/`, `.github/workflows/ci.yml`, `*.md` |
| A Syntax | Lexer/parser/AST conformance, `fpp-syntax`, `fpp-to-fpp`, lex/parse performance | `fpp_lexer/`, `fpp_parser/`, `fpp_ast/`, `fpp_fpp_writer/src/{ast_writer,fpp_writer}*`, `fpp/src/tools/{syntax,to_fpp}.rs` |
| B Analysis | `fpp-check`, `fpp-depend`, `fpp-locate-defs`, `fpp-locate-uses`, `fpp-filenames` | `fpp_analysis/`, `fpp_fpp_writer/src/locate_defs_writer*`, `fpp_cpp_writer/src/computed_names*`, `fpp/src/tools/{check,depend,locate_defs,locate_uses,filenames}.rs` |
| C1 C++: constants, types, ports | `fpp-to-cpp` driver and shared C++ infrastructure | `fpp_cpp_writer/src/{lib.rs,cpp_doc,cpp_writer,cpp_writer_state,compute_cpp_files,utils,type_cpp_writer,value_cpp_writer,format_cpp_writer,constant,alias,array,enumeration,structure,port}*` (all but the last six shared with C2/C3, see "The C++ writer layer"), `fpp/src/tools/to_cpp.rs` |
| C2 C++: components | Component base classes, test harness, templates | `fpp_cpp_writer/src/component*` |
| C3 C++: state machines, topologies | | `fpp_cpp_writer/src/{state_machine,topology}*` |
| D Dictionary, layout, XML | `fpp-to-dict`, `fpp-to-layout`, `fpp-from-xml` | `fpp_dict_writer/`, `fpp_layout_writer/`, `fpp_xml_fpp_writer/`, `fpp/src/tools/{to_dict,to_layout,from_xml}.rs` |
| E Integration | F Prime builds, packaging (wheels), benchmarks | `scripts/fprime/`, `fpp/pyproject.toml`, `.github/workflows/fprime.yml`, `docs/FPRIME.md`, `docs/BENCHMARKS.md` |
| F Developer tools | LSP, diagrams/visualizers, formatter, query, Python bindings | `fpp_lsp_parser/`, `fpp_lsp_server/`, `fpp_format/`, `fpp_query/`, `fpp_diagram/`, `fpp_python*/`, `fpp_errors/`, `editors/`, the fpp-tools workflows in `.github/workflows/` |

`fpp_core`, `fpp_fs`, `fpp_util` and `fpp_macros` are shared by everyone:
change them in small dedicated PRs. Units A and B change crates that unit F's
tools consume; the workspace tests (`cargo test --workspace`) are the contract
between them.

## Relation to fpp-tools

The fpp-tools crates sit at the repository root, unchanged in layout, with
their complete git history (imported at fpp-tools `6e61120`). Synchronizing is
an ordinary merge: `scripts/sync-fpp-tools.sh`. To keep merges cheap, changes
to imported crates should be conformance fixes rather than reorganizations, and
are candidates for contribution back upstream.
