# Crash sites of the reference: where the Scala tools end with a JVM exception

The reference (`reference/fpp`, commit in `tests/supplemental/REFERENCE_COMMIT`)
has no error message for some inputs: it throws, and the JVM prints
`Exception in thread "main" <line>` and a stack trace, with status 1. On
these inputs the compiler tools of fpp-rust exit with the same status and
print the same first line; the stack frames are not reproduced (program
decision; `scripts/supplemental.py` compares the first line of standard error
in full and ignores the frames, for every tool). The language server and the
Python bindings get a diagnostic with a location instead (see "Errors and
locations" in ARCHITECTURE.md).

This file is the inventory of the sites of the `analysis` and `codegen`
packages (`compiler/lib/src/main/scala`) that can throw. It was made by
searching the sources mechanically:

```sh
cd reference/fpp/compiler/lib/src/main/scala
grep -rn 'InternalError\|throw \|runtimeChecked' analysis codegen   # 110 lines: the explicit sites, all listed below
grep -rn '\.get\b\|\.head\b\|\.last\b' analysis codegen             # 519 lines: Option.get, head and last
grep -rnE '\b\w+Map\(' analysis codegen                             # Map.apply
```

Status values: **matched** (status and first line equal, tests named),
**guarded** (an earlier check of the reference reports an error or the parser
rules the input out, so the site cannot be reached; the tests named are
inputs that aim at the site and get the error of the guard on both sides),
**invariant** (no input found; the Rust port has a `panic!` or `expect` with
the message of the reference at the same place, which the tool boundary
reports as `internal error` with status 1), **other unit** (generator code;
listed for completeness, with what is known).

Tests are in `tests/supplemental/`; `fpp-check/` is implied where no tool is
named. Inputs that reach a site through an alias string size
(`type T = string size e`) do so because the reference does not type check
that expression (`CheckExprTypes` has no `defAliasTypeAnnotatedNode` that
visits it), so every evaluation error that the type checker rules out
elsewhere is reachable there.

## Sites reachable from user input (all matched)

| Scala site | First line after `Exception in thread "main" ` | Input | Tests |
| --- | --- | --- | --- |
| `Analysis.scala:187` | `internal error: addition failed` | `string size 1 + true` | `strsize_alias_nested`, `r4_l2`, `r4_probe_20`, `r4_probe_27` |
| `Analysis.scala:197` | `internal error: subtraction failed` | `string size 1 - "a"` | `r4_probe_35` |
| `Analysis.scala:207` | `internal error: multiplication failed` | `string size s * 2`, `s` a struct value | `r4_probe_03`, `r4_probe_04` |
| `Analysis.scala:222` | `internal error: division failed` | `string size s / 2` | `r4_probe_05`, `r4_probe_06` |
| `Analysis.scala:249` | `internal error: left shift: shift amount is not an integer` (`right shift`) | `string size 1 << s` | `r4_probe_10`, `11`, `13`, `14` |
| `Analysis.scala:258` | `internal error: left shift failed` | `string size s << 1` | `r4_probe_09`, `r4_probe_29` |
| `Analysis.scala:267` | `internal error: negation failed` | `string size -true` | `r4_probe_17` to `19` |
| `Analysis.scala:455` (`getBigIntValue`), `:750` (`convertValueToType`), `FinalizeTypeDefs.scala:221` | `internal error: cannot convert value <value> to type Integer` | `base id { x = 1 }`, `id [ 1, 2 ]`, `string size true` | `advb2_base_id_struct`, `advb2_base_id_array`, `advb2_id_struct`, `strsize_a_constbool`, `strsize_alias_neg_after`, `r4_l1`; `fpp-to-dict/r3_pan_strsize`; `fpp-to-layout/r3_strsize_alias_bool`, `r3_strsize_alias_string` |
| `Analysis.scala:750` from `FinalizeTypeDefs.scala:62`, `:127` and `Param.scala` (default values) | `internal error: cannot convert value <value> to type <type>` | a scalar default for a member whose type is an alias of an array type; the sum of two enum constants as an element of an array of that enum | `component_adv2_x01_alias_array_promotion` (also `fpp-to-cpp/`), `r4_alias_promote_array`, `r4_alias_promote_struct`, `r4_probe_47` |
| `UseAnalyzer.scala:22` | `internal error: expected a constant use` | `constant d = A.B`, `B` a module | `advb2_ns12`, `crashline_43` |
| `EvalConstantExprs.scala:20` | `internal error: invalid constant use symbol <Scala text of the symbol> (<class>)` | `string size M`, `M` a module, enum or component | `r4_f1_use_module`, `r4_f1_use_enum`, `r4_f1_use_component` (each also for `fpp-locate-uses`, `fpp-to-cpp`, `fpp-to-dict`, `fpp-to-layout`) |
| `EvalConstantExprs.scala:138`, `FinalizeConstantExprs.scala:48` | `internal error: expected array value` | `string size s[0]`, `s` not an array | `r4_f1_subscript_struct`, `r4_f1_subscript_string`, `r4_f1_subscript_int` (same five tools) |
| `EvalConstantExprs.scala:146`, `FinalizeConstantExprs.scala:56` | `internal error: type of index should be an integer type` | `a[1.5]`, `a[E.X]` | `advb_num_idx3`, `advb_num_idx7`, `r4_probe_59`; `fpp-to-cpp/c1r_pn_30`, `31`, `34`, `c1r_x_subscript_float` |
| `EvalConstantExprs.scala:276-280` (`Map.apply` on the members of a struct value) | `java.util.NoSuchElementException: key not found: <member>` | `string size s.y`, `s` has no member `y` | `r4_f1_member_missing`, `r4_f1_member_nested`, `r4_f1_member_in_sum`, `r4_f1_member_neg`, `r4_f1_member_of_elt`, `r4_f1_in_component` (same five tools) |
| `EvalConstantExprs.scala:276-280`, `FinalizeConstantExprs.scala` (`valueMap(id)` of a node that was not evaluated) | `java.util.NoSuchElementException: key not found: <node id>` | `s.b.d` on an anonymous struct value, `string size [1, 2]`, `string size (s).x` | `advb2_ns7`, `advb3_n_qual_const_as_mod2`, `strsize_a_arr`, `r4_f1_member_paren_ok`, `r4_f1_member_literal_ok` |
| `EvalConstantExprs.scala` (`valueMap(symbol)` keyed by an enum constant) | `java.util.NoSuchElementException: key not found: EnumConstant(<Scala text>)` | `E.A.x`, `M.E.A.B` | `advb_num_dot5`, `advb3_n_qual_enum3`, `crashline_01` to `06`, `35`, `41`, `42`, `47` |
| `PortInstance.scala:343` (pattern `Symbol.Port`) | `scala.MatchError: <Scala text of the symbol> (of class fpp.compiler.analysis.Symbol$<class>)` | a special port whose implied name `Fw.Tlm`, `Fw.Time`, `Fw.Cmd`, ... is defined and is not a port | `r4_f3_mod_as_tlm`, `r4_f3_mod_as_time`, `r4_mod_as_cmd`, `r4_mod_as_cmdreg`, `r4_mod_as_log`, `r4_mod_as_prmget`, `r4_mod_as_dp`, `r4_mod_as_time` (several also for the other four tools) |
| the lexer (not in `analysis`) | `java.lang.NegativeArraySizeException: -2147483648`, `java.lang.ArrayIndexOutOfBoundsException: ...` | unterminated `"""`, line continuation at the end of the file | `advb2_unterminated_ml`, `advb2_continuation_eof`; `fpp-syntax/unterminated_multiline_string`, `review_a_cont_eof` |

The Scala text of a symbol or definition (`Module((List(),AstNode(DefModule(...`)
is produced by `fpp_ast::scala_string`, which prints the syntax tree as the
Scala case classes do.

## Resource exhaustion (not matched, on purpose)

| Input | Reference | fpp-rust |
| --- | --- | --- |
| `array A = [1000000000] U32` and other huge sizes (`final/f5_array_size_*`) | `java.lang.OutOfMemoryError: Java heap space` | accepts; a repeated default value is stored once |
| 30,000 constants each defined by the previous one | `java.lang.StackOverflowError` | accepts, linear time |
| a state machine with 6,000 states | `java.lang.StackOverflowError` | accepts |
| nesting deeper than 200 to 250 levels | `java.lang.StackOverflowError` | accepts up to 256 levels, then reports an error |

The result of the reference depends on the heap and stack of the JVM (`-Xmx`,
`-Xss`, jar or native image), so there is no single behavior to match. These
inputs are not shipped as tests.

## Explicit sites that no input reaches

| Scala site | What it asserts | Status | Evidence |
| --- | --- | --- | --- |
| `Semantics/Type.scala:657`, `DictionaryJsonEncoderState.scala:26` | `FW_FIXED_LENGTH_STRING_SIZE` is an integer | guarded: `CheckFrameworkDefinitions` reports the missing or mistyped definition first | `r4_guard_s01` to `s12` |
| `Semantics/Event.scala:55`, `:60` | the `every` interval converts to `{ seconds: U32, useconds: U32 }` | guarded: `CheckExprTypes` reports `cannot convert ...` | `r4_guard_ev01` to `ev13` |
| `Analysis.scala:569`, `:575` | a type that is not displayable has a member or definition that says why | guarded: every such type has one | `r4_guard_t01` to `t04` |
| `FinalizeTypeDefs.scala:26`, `:44`, `:92`, `:110`, `:116`, `EvalImpliedEnumConsts.scala:31`, `EvalConstantExprs.scala:79` | the type map holds the type of the definition | invariant: `CheckTypeUses`/`CheckExprTypes` enter it or fail | |
| `FinalizeTypeDefs.scala:62`, `:67`, `:97`, `:127`, `:132` | a converted default has the kind of its type | guarded for enums and plain arrays and structs (`r4_guard_t11` to `t16`); the conversion itself is the matched row above | |
| `EvalConstantExprs.scala:75`, `:85`, `:118` | enum constants convert to integers; array expressions have array types | guarded by `CheckExprTypes` (`r4_guard_t05` to `t10`); `:118` is behind the missing node value of the row above in an alias string size | |
| `CheckUses.scala:95`, `:110`, `:124`, `:279` | the parser gives uses the shape of qualified identifiers | invariant (parser) | |
| `CheckUses.scala:194`, `:217`, `EnterTemplateExpansionSymbols.scala:42` | template symbols are resolved before expansion | invariant: resolved or reported by `CheckUses` | |
| `Semantics/Name.scala:55`, `ImpliedUse.scala:17`, `:25`, `GenericNestedScope.scala:65` | a name has an identifier; the scope stack is not empty | invariant (names come from the parser or from constants of the sources) | |
| `Semantics/Format.scala:119` | the format parser returns one of two cases | invariant | |
| `Semantics/Component.scala:386`, `ComponentCppWriterUtils.scala:526`, `:616`, `ComponentTesterBaseWriter.scala:1517` | a component has no topology port | invariant: only topologies create them | |
| `Semantics/TlmPacketSet.scala:98` | the instance of a channel of the dictionary is in the topology | invariant: the dictionary is built from the instances of the topology | |
| `ResolveTopology/MatchedPortNumbering.scala:261`, `TopComponentCppWriter.scala:159`, `TopComponents.scala:104`, `TopConfigObjects.scala:158` | connections name component instances after flattening | invariant: `ResolveTopology` flattens first | |
| `StateMachine/State.scala:17`, `StateMachine.scala:55` | at most one entry and exit; one initial transition | guarded: `CheckInitialTransitions` and the state checks report duplicates | |
| `StateMachineAnalysis.scala:103` to `:137`, `CheckActionAndGuardTypes.scala:71`, `:85`, `ComputeTypeOptionMap.scala:72`, `ConstructTransitionGraph.scala:90` | a use resolves to a symbol of the kind looked up | invariant: the state machine name groups are separate maps | |
| `UsedSymbols.scala:105`, `:131`, `DictionaryUsedSymbols.scala:70`, `CppWriterState.scala:190`, `:196`, and the `val Right(a) = UsedSymbols...` of the C++ writers | resolving uses again after a successful analysis succeeds | invariant: the same uses resolved in `CheckUses` | |
| `ArrayCppWriter.scala:23`, `AliasCppWriter.scala:23`, `StructCppWriter.scala:22`, `EnumCppWriter.scala:23`, `:43`, `:160`, `:576`, `ComponentCppWriter.scala:341`, `ComponentTestUtils.scala:288`, `ComponentTesterBaseWriter.scala:1468`, `TlmPacketSetCppWriter.scala:18`, `DictionaryJsonEncoder.scala:46`, `:179`, `:217`, `:236`, `:262`, `:295`, `DictionaryJsonWriter.scala:50` | generators find the analysis results of the definition they write | other unit; invariant after a successful analysis | |
| `ValueCppWriter.scala:37`, `TypeCppWriter.scala:36`, `FppWriter.scala:400`, `AstWriter.scala:297`, `DictionaryJsonEncoder.scala:166`, `:328` | default of a visitor whose cases are all overridden | other unit; invariant | |
| `XmlFppWriter.scala:341` | `fpp-from-xml`: a qualified name is not empty | other unit (matched there: `fpp-from-xml` tests in STATUS.md) | |

## `Option.get`, `head`, `last` and `Map.apply`

There are 345 `.get`, 4 `.head` and 1 `.last` in `analysis` and 149, 19 and 1
in `codegen`, and several hundred applications of the maps of `Analysis`
(`valueMap(id)`, `typeMap(id)`, `useDefMap(id)`, ...). They were read per
file. The ones a user input reaches are the rows of the first table
(`valueMap(id)` in `EvalConstantExprs`, `FinalizeConstantExprs` and
`getBigIntValue`; the member map of a struct value; `useDefMap(id)` in
`PortInstance`). The rest are of these kinds, none of which an input was
found to break:

| Kind | Sites | Why it holds |
| --- | --- | --- |
| `typeMap(id)`, `valueMap(id)` of an expression or type name outside an alias string size | `Semantics/*.scala`, `CheckSemantics/*.scala`, generators | `CheckExprTypes`/`CheckTypeUses` visit every such node before, and stop the tool on an error; the alias string size is the one node they skip |
| `useDefMap(id)`, `symbolScopeMap(s)`, `parentSymbolMap` (`CheckUses.scala:46`, `:69`, `EnterModuleSymbols.scala:23`) | `CheckUses`, `EnterSymbols`, users | filled for every definition and every resolved use by `EnterSymbols`/`CheckUses` |
| `componentMap`, `interfaceMap`, `topologyMap`, `componentInstanceMap`, `stateMachineMap`, `dictionaryMap` | `CheckTopologyInstances`, `ResolveTopology`, `ConstructDictionaryMap`, generators | filled by the pass that precedes, in dependency order; a cycle of definitions is reported by `CheckUseDefCycles` first |
| `pi.getDirection.get` (`Topology.scala:258`, `:271`, `Connection.scala:141`, `:150`) | connections | `CheckPortDefs`/connection checks reject ports without direction as endpoints |
| `t.getArraySize.get` (`Type.scala:619`), `Type.SerializedSize.ty(...).get` (`EvalConstantExprs.scala:234`) | sizes | array types are finalized before use; `sizeof` of a type without a size is reported before |
| `getIsAbsoluteOpt.get`, `getIdentListOpt.get` (`AddDependencies.scala:65`, `:90`, `UseAnalyzer.scala:18`) | location specifiers, uses | shapes the parser produces |
| `filter(_.isDefined).map(_.get)` (`FinalizeTypeDefs.scala:143`, `:159`) | defaults | guarded by the filter |
| `.head`/`.last` on lists | name lists, connection lists | non-empty by construction (`toIdentList`, sorted non-empty groups) |

Evidence for "no input found": the adversarial inputs of four external
reviews (shipped as supplemental tests, about 1500 for `fpp-check`), the
reviewers' 3000 mutants of the reference tests, and
`scripts/differential-corpus.py` on the reference tree and on F Prime. This
is evidence by search, not a proof: a new class would show as a Rust error
or success where the reference throws, and gets a row in the first table.
