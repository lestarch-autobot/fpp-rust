# Audit: Scala hash collections whose order reaches output

The reference keeps most semantic data in Scala immutable `Set`s and `Map`s.
Up to four elements they iterate in insertion order; beyond, in the order of
the hashes of the elements (`fpp_scala::collections`). This table lists every
site of `compiler/lib/src/main/scala` and `compiler/tools/fpp/src/main/scala`
(reference pin) that iterates over such a collection, how the collection was
built, and what fpp-rust does there. `TreeMap`/`TreeSet` are sorted and not
listed. Keep the table current: a new iteration over a map that is hashed in
the reference needs a row, and a comment at the Rust site.

How a collection is built decides which function orders it:

| History in the reference | Order | fpp-rust |
| --- | --- | --- |
| grow-only: `+`, `updated`, a builder (`toMap`, `toSet`, `map` of a list) | insertion up to four, hash beyond | `collection_order`, `string_map_values`, `big_int_map_values` |
| derived from a collection of more than four elements by `filter`, `collect`, `map`, `flatMap`, `-` | hash, whatever the size | `hash_set_order` |
| union of sets (`union`, `++`) | merge of the two trees | `Collection::concat_set` |
| union of maps with distinct keys (`++`) | merge of the two trees; equal hashes: right operand first | `Collection::concat_map` |
| holds a `Location` (identity hash) | not deterministic | declared in HISTORY.md |

"sorted" means that the reference sorts the elements before it uses them and
"lookup" that it only tests membership or gets a value, so the order of the
collection does not reach the output.

## Analysis

| Scala site | Collection (history) | fpp-rust site | Handling |
| --- | --- | --- | --- |
| `PortInterface.scala:26`, `:45` | `portMap`, `specialPortMap` (grow-only) | `port_interface.rs` `add_imported_interface` | `collection_order` |
| `PortInterface.scala:95` | `portMap.values` (grow-only) | `port_interface.rs` `implements` | `string_map_values` |
| `Component.scala:333`, `:342` | `recordMap.head`, `containerMap.head` (grow-only) | `component.rs` | `big_int_map_values` |
| `Component.scala:368` | `portMap.values` (grow-only) | `component.rs` | `string_map_values` |
| `Component.scala:391` | `commandMap.values` (grow-only) | `component.rs` | `big_int_map_values` |
| `Component.scala:399` | `stateMachineInstanceMap.values` (grow-only) | `component.rs` | `string_map_values` |
| `CheckComponentInstanceDefs.scala:47` | `componentInstanceMap.values` (grow-only) | `check_component_instance_defs.rs` | `collection_order` |
| `CheckInterfaceDefs.scala:27` | `importMap` (grow-only) | `interface.rs` | `collection_order` |
| `CheckFrameworkConstantValues.scala:10` | `constantMap` (grow-only) | `check_framework_constant_values.rs` | `collection_order` |
| `CheckTemplateInterfaceArgs.scala:11`, `:13-14`, `:16` | `templateExpansionMap`, `params.values` (grow-only) | `check_template_interface_args.rs` | `collection_order`, `params_in_map_order` |
| `TemplateExpandAnalyzer.scala:40`, `CheckUses.scala:238` | `params.values` (grow-only) | `template_expansion.rs` | `param_indices_in_map_order` |
| `EnterTemplateExpansionSymbols.scala:191-193` | scope maps (grow-only) | `enter_template_expansion_symbols.rs` | `collection_order`, `string_map_values` |
| `BasicUseAnalyzer.scala:293-303` | `getImpliedUses`: `Set[ImpliedUse]` (grow-only) | `int_values.rs`, implied uses | `collection_order` |
| `CheckSystemDefs.scala:16` | `systemMap.keys` | `check_system_defs.rs` | at most one entry when the error is raised |
| `CheckTopologyInstances.scala:28` | `directTopologies` (grow-only) | `check_topology_instances.rs` | `Topology::in_map_order` |
| `ResolveTopologyInstances.scala:12`, `:20`, `:28` | `directTopologies`, `directComponentInstances`, `directTemplateArgs` (grow-only) | `resolve_topology_instances.rs` | `Topology::in_map_order` |
| `Topology.scala:54-55` | `directTopologies.keys`, `directTemplateArgs.keys` (grow-only) | `topology.rs` `get_imported_topology_symbols` | `Topology::in_map_order` |
| `ResolvePartiallyNumbered.scala:68-70` | `tis.union(transitiveImportSet) + ts` (union) | `resolve_partially_numbered.rs` `compute_transitive_imports` | `Collection::concat_set` |
| `ResolvePartiallyNumbered.scala:114`, `:115` | `transitiveImportSet`, `localConnectionMap` (grow-only) | `resolve_partially_numbered.rs` | stored in set order; `collection_order` |
| `ResolvePartiallyNumbered.scala:23`, `:40` | `connectionMap`, `portMap` (grow-only) | `resolve_partially_numbered.rs` | `string_map_values` |
| `ResolvePartiallyNumbered.scala:78` | `patternMap.values` (grow-only) | `resolve_partially_numbered.rs` | `collection_order` |
| `ResolvePartiallyNumbered.scala:140-148` | `localConnectionMap` folded into new maps | `resolve_partially_numbered.rs` | the result is a map of at most four graphs in the same order, or a hashed one; connections go to `TreeSet`s |
| `PatternResolver.scala:54`, `:144`, `:147` | `portMap.values.filter` (grow-only), the ports found and their names in the "ambiguous" error | `pattern_resolver.rs` | `string_map_values` |
| `PatternResolver.scala:40`, `:76`, `ResolvePartiallyNumbered.scala:57` | `ConnectionPattern.targets` (identity hash) | `pattern_resolver.rs` | not deterministic (HISTORY.md) |
| `MatchedPortNumbering.scala:207` | `unmatchedConnectionSet` (identity hash) | `matched_port_numbering.rs` | not deterministic (HISTORY.md) |
| `MatchedPortNumbering.scala:213`, `ResolveUnconnectedPorts.scala:12`, `GeneralPortNumbering.scala:48`, `ResolvePartiallyNumbered.scala:79`, `DictionaryEntries.scala:49`, `DictionaryUsedSymbols.scala:17` | `componentInstanceMap.keys`: a `TreeMap` behind a `Map` type | `Topology::component_instance_map` | sorted (`BTreeMap`) |
| `ResolveUnconnectedPorts.scala:13`, `GeneralPortNumbering.scala:49` | `portMap.values` (grow-only) | `resolve_unconnected_ports.rs`, `general_port_numbering.rs` | each port is handled on its own; results go to sorted collections |
| `MatchedPortNumbering.scala:228` | `icm1.toList`: remote instances to connections (grow-only), first missing connection | `matched_port_numbering.rs` `check_for_missing_connections` | `collection_order` by `component_instance_scala_hash` (found by the run of the reference, `rev3s_missing_connection_*`) |
| `MatchedPortNumbering.scala:166` | `icm1.toList.sortWith` | `matched_port_numbering.rs` | sorted by connection |
| `MatchedPortNumbering.scala:188` | `pcm1.keys.toSet ++ pcm2.keys.toSet` | `matched_port_numbering.rs` | lookup |
| `TransitionGraph.scala:39-40` | `arcMap.values`, each `Set[Arc]` (grow-only) | `transition_graph.rs` `get_reverse_graph` | `TransitionGraph::nodes`, `::arcs` |
| `ComputeTypeOptionMap.scala:24`, `CheckChoiceCycles.scala:45` | `arcMap(node)`: `Set[Arc]` (grow-only) | `compute_type_option_map.rs`, `check_choice_cycles.rs` | `TransitionGraph::arcs` |
| `CheckChoiceCycles.scala:10`, `CheckTGReachability.scala:10` | `arcMap.keys` (grow-only) | same | `TransitionGraph::nodes` |
| `CheckTGReachability.scala:26` | visited `Set[Node]` | `check_tg_reachability.rs` | lookup |
| `EvalConstantExprs.scala:327` | `anonStruct.members` (grow-only) | `eval_constant_exprs.rs` `struct_` | `collection_order` |
| `FinalizeTypeDefs.scala:238`, `Type.scala:324`, `:370`, `Value.scala:90`, `:460`, `:479`, `:496` | members of an anonymous struct mapped to a new map | `types.rs`, `value.rs`, `finalize_type_defs.rs` | the new map has the same keys in the same order, and at most one error is raised. The values are what matters: see "Hashes that depend on finalization" |
| `Type.scala:380`, `Value.scala:487` | members shown in an error message (grow-only) | `types.rs`, `value/display.rs` | `collection_order` |
| `Type.scala:560-561` | `members2.filter`, then `t1ResolvedMembers ++ t2ResolvedMembers` (`Map`s from names to types) | `types/convert.rs` `two_anon_structs` | `Collection::filter` and `Collection::concat_map` on the member names: the merge of the two tries, where of several names with one hash (`AaAa`, `BBBB`) those of the second struct come first (`HashCollisionMapNode.concat`; a set keeps the left ones first) |
| `CheckTGReachability.scala:40` | `arcMap(node)` folded into the visited set | `check_tg_reachability.rs` | order-independent: the result is the set of reachable nodes |
| `ComputeFlattenedStateTransitionMap.scala:49` | `signalTransitionMap` folded into `flattenedStateTransitionMap` | `compute_flattened_state_transition_map.rs` | the result is only looked up (`StateMachineCppWriter.scala:231`) |
| `EnterTemplateExpansionSymbols.scala:176-179` | module symbols of a scope collected to a set and folded into `localScopeMap` | `enter_template_expansion_symbols.rs` | the result is only looked up (`CheckUses.scala:21`, `:27`) |
| `Component.scala:79` | `map.keys.max` | `component.rs` | a maximum |
| `DictionaryEntries.scala:47` | specifier map of a component folded into an entry map (grow-only) | `dictionary` entries | the entry maps are sorted by identifier where written; `collection_order` among equal names (`TlmPacketSetCppWriter.scala:37`) |
| `DictionaryUsedSymbols.scala:13-20`, `:53-60`, `:68-69` | sets of symbols united into `usedSymbolSet` (`flatMap`, `Set.concat`) | `fpp_dict_writer/src/encoder/symbols.rs` | `hash_set_order`: more than four framework definitions, so the set is hashed; symbols with equal hashes are ordered by definition (HISTORY.md) |
| `PatternResolver.scala:70`, `:71`, `ResolvePartiallyNumbered.scala:85` | targets of a pattern and the connections made from them (identity hash) | `pattern_resolver.rs` | not deterministic (HISTORY.md); the connections go to `TreeSet`s |
| `Lexer.scala:139` | `keywords.keys` to a set | `fpp_lexer` | lookup |
| `Type.scala:668` | members summed | `serialized_size.rs` | a sum |
| `TlmPacketSet.scala:50` | `getUsedIdSet` | `tlm_packet_set.rs` | lookup |
| `TlmPacketSet.scala:54` | `packetMap.values.flatMap(...).toMap` (grow-only; the last packet wins) | `tlm_packet_set.rs` `get_used_id_location_map` | `big_int_map_values` |
| `TlmPacketSet.scala:134` | `tlmChannelEntryMap.keys` (grow-only) | `tlm_packet_set.rs` `check_channel_usage` | `collection_order` |
| `Dictionary.scala:32` | `tlmChannelEntryMap` folded into the reverse map | `dictionary.rs` | lookup |
| `Analysis.scala:632` | `checkDictionaryNames(dictionary.toList)`: the command, event, channel, parameter, record, container and packet maps (grow-only) | `checks.rs` `check_dictionary_names` | `big_int_map_values` (`IdMap::values_in_order`) |
| `UsedSymbols.scala:132-134` | `usedSymbolSet.flatMap` | `used_symbols.rs` | the consumers sort or reorder the set (below) |
| `AddDependencies.scala:44`, `:45` | `locationSpecifierMap.values` (grow-only), folded with `addDependencies`: the first dependency file that does not parse is the error | `add_dependencies.rs` `visit_def_topology` | `collection_order` by `location_specifier_key_scala_hash` |
| `ComputeDependencies.scala:29` | `dependencyFileSet.diff` | `fpp_analysis` dependencies | the files go to sets that `fpp-depend` sorts |
| `AddStateEnums.scala:63`, `:114-115` | `aNames`: `Set` of annotated names | `add_state_enums.rs` | sorted by name; two equal names are an error located at the state machine either way |
| `GenericScope.scala:34-35` | scope shown as text | none | not printed by any tool |

## Tools and code generation

| Scala site | Collection (history) | fpp-rust site | Handling |
| --- | --- | --- | --- |
| `fpp-check.scala:37` | `topologyMap` (grow-only) | `fpp/src/tools/check.rs` | `collection_order` |
| `fpp-depend.scala:37-111` | file sets | `fpp/src/tools/depend.rs` | sorted |
| `fpp-locate-uses.scala:34` | `usedSymbolSet.flatMap` | `locate_uses.rs` | sorted |
| `fpp-to-cpp.scala:76`, `ComputeGeneratedFiles.scala:57-111` | `locationMap` | `to_cpp.rs`, `computed_names.rs` | sorted |
| `TopConfigObjects.scala:141` | `portMap.values.filter` (grow-only) | `config_objects.rs` `get_health_code` | `string_map_values` |
| `TopConfigObjects.scala:98-151` | `Map[Int, ComponentInstance]` of ping entries | `config_objects.rs` | indexed by port number |
| `TlmPacketSetCppWriter.scala:256` | `omittedIdSet.map(...)`, then a stable sort by name | `tlm_packet_set.rs` `write_omitted_entry_array` | `collection_order` of the identifiers, then of the entries by `tlm_channel_entry_scala_hashes`. The hash of an entry holds the type of its channel, which depends on the files of the model and their order: see "Hashes that depend on finalization" |
| `TlmPacketSetCppWriter.scala:26`, `:37` | `packetMap`, `tlmChannelEntryMap` | `tlm_packet_set.rs` | sorted; `collection_order` among equal names |
| `StructCppWriter.scala:57-69` | `anonStruct.members.filter` (grow-only) | `fpp_cpp_writer` struct writer | `collection_order` |
| `ComponentCppWriterUtils.scala:53-296` | port, command, event, channel, parameter, record, container and state machine maps | `fpp_cpp_writer` component utilities | sorted |
| `TopComponents.scala:17-76`, `TopHelperFns.scala:153`, `TopologyCppWriterUtils.scala:21`, `TopComponentCppWriter.scala:41` | instance, connection and port maps | `fpp_cpp_writer/src/topology` | sorted |
| `TopComponentIncludes.scala:15`, `TopTlmPacketIncludes.scala:15`, `CppWriterState.scala:191-212`, `AliasCppWriter.scala:59` | include paths from maps and from `usedSymbolSet` | `fpp_cpp_writer` includes | sorted by the writer of each file |
| `ComputeCppFiles.scala:142-144`, `:150` | `templateMap` (five patterns) folded over a file name | `compute_cpp_files.rs` `is_template`, `convert_template_to_actual` | order-independent: each pattern is anchored at the end of the name, three replace a match by itself and the other two cannot produce a match of another |
| `TopHelperFns.scala:58` | `fnNames: Set[String]` | `fpp_cpp_writer/src/topology` | lookup |
| `StateMachineCppWriterUtils.scala:36` | leaf states | `fpp_cpp_writer` state machines | sorted |
| `ComponentInternalStateMachines.scala:630`, `:658` | `Set[Type]` of the signal types, sorted by name where written | `internal_state_machines.rs` `signal_types_and_string_size` | sorted by name; the set is one of `Type` values, not of names: two readings of one definition that differ (a member type read before and after its definition was finalized, in another file) are two elements and the name is written twice. The elements are told apart by `type_scala_hash` |
| `DictionaryJsonEncoder.scala:41-66`, `:669-671`, `:681-682` | `usedSymbolSet` and the sets selected from it (`filter`, `collect`: derived from more than four framework definitions) | `fpp_dict_writer/src/encoder/symbols.rs` | `hash_set_order` |
| `DictionaryJsonEncoder.scala:33-34`, `:71-96` | entry maps keyed by identifier | `encoder/entries.rs` | sorted by identifier |
| `DictionaryJsonEncoder.scala:37-38`, `:584`, `:597` | `tlmPacketSetMap`, `packetMap`, `omittedIdSet` (grow-only) | `encoder/entries.rs` | `collection_order` |
| `DictionaryJsonEncoder.scala:180`, `:492`, `:642`, `:643` | members, limits and optional fields as JSON objects (grow-only) | `encoder/mod.rs` | `collection_order` by key |
| `TopComponentCppWriter.scala:16`, `:234` | `portNameMap`, `portNumberMap` | `fpp_cpp_writer/src/topology` | sorted by key |
| `XmlFppWriter.scala:30-182` | sets inside `scala.xml` (`Node.toString`) | `fpp_from_xml` | internal to the XML library: text and attributes are sequences |
| `LayoutWriter.scala:39` | `connectionMap` (grow-only) | `fpp_layout_writer/src/layout.rs` | `collection_order` by graph name: the order shows where two names are one file (a file system that ignores case) |

## Sites whose order is not observed

The static enumeration (see below) also finds these calls. They produce an
ordered view of a `Set` or `Map`, but what consumes it does not depend on the
order.

| Scala site | Operation | Why the order does not reach the output |
| --- | --- | --- |
| `Component.scala:54`, `ComponentCppWriterUtils.scala:331` | `paramMap.values.exists` | a Boolean |
| `Type.scala:296`, `:374`, `:446` | `members.values.forall` | a Boolean |
| `Topology.scala:350` | `cs.foldLeft` into a `Set[Int]` of used port numbers | the set is looked up only (`GeneralPortNumbering.scala:30`) |
| `ComputeFrameworkDependencies.scala:24` | `s ++ d` on the `Set[FrameworkDependency]` | `fpp-depend.scala:65` sorts the set (`FrameworkDependency.sort`) |
| `DictionaryEntries.scala:10`, `DictionaryJsonEncoder.scala:616` | `componentInstanceMap.keys.toSet` into `componentInstanceSet`, and its `toList` | the list is sorted at once by base identifier and name, and no two instances have one name: `component_instances_as_json` sorts by the same pair |
| `DictionaryJsonEncoder.scala:659` | `optionals.foldLeft` | every caller passes a literal `Map` of at most three entries: insertion order, which `dictionary_json_encoder.rs` follows |

## Hashes that depend on finalization

The order of a hashed collection is that of the hashes of its elements, and
the structural hash of a semantic object covers the types and values it
holds. Those are not a function of the definition alone:

- `FinalizeTypeDefs.scala:181` forgets the visited symbols at each
  translation unit, so an array, struct, alias or enum is finalized again in
  every file that defines it or uses it in a definition, and each time its
  default value (and what it holds) is built from the type of the time
  before. A type defined in one file and used in another therefore hashes
  differently from the same type in a single file, and differently again
  for another order of the files.
- `FinalizeTypeDefs.scala:200-215` (`TypeVisitor`) finalizes a used
  definition on demand, returns its type and drops the analysis: the type
  map keeps the type of the definition as it was, and the using node holds
  the newer one.
- `TlmChannel.scala`, `Param.scala` and `Record.scala` take the type of the
  type name node (`a.typeMap(typeName.id)`), not that of the definition.

`finalize_type_defs.rs` reproduces the three, and the semantic objects of
`tlm_channel.rs`, `param.rs` and `record.rs` hold the type of the type name
node. The only output that the difference reaches is the order of
`omittedArray` above (the hash of a `TlmChannelEntry` holds its channel
type); `rev3s_omitted_*` and `rev3s_refinalized_types_*` cover arrays,
structs, nested types, three and more files and several file orders, and
`scripts/differential-entry-hashes.py` compares the hashes themselves with
the reference in CI.

## Limits

- **Identity hashes.** `Topology.unmatchedConnectionSet` and
  `ConnectionPattern.targets` hold source locations, whose hash is the
  identity hash of an object of the JVM: with five or more elements in
  error, the reference itself does not choose the same one in every
  environment, in any of the tools that run the analysis of topologies
  (`fpp-check`, `fpp-locate-uses`, `fpp-to-cpp`, `fpp-to-dict`,
  `fpp-to-layout`). fpp-rust reports one of the elements in error
  (`HISTORY.md`, `fpp/tests/identity_hash_order.rs`, which runs the five
  tools). A differential run on random models
  shows these as differences of standard error, which hide any other
  difference in the same model: generate models without them to test another
  site.
- **Rejected inputs.** The node identifiers of an input with a syntax error
  are not compared (`HISTORY.md`): the parsers abandon a failed parse at
  different points, and no tool prints anything that depends on an
  identifier after a syntax error.
- **The hash functions mirror the case classes of the reference field by
  field** (`fpp_ast/src/scala_hash.rs`,
  `fpp_analysis/src/semantics/scala_hash.rs`). A field added to or moved in
  a case class changes its hash without any change of the Rust code. CI
  therefore compares the hashes with the reference itself on every pull
  request: syntax trees (`scripts/differential-node-ids.py`), telemetry
  entries (`scripts/differential-entry-hashes.py`), symbols, implied uses
  and used symbols (`scripts/differential-semantic-oracles.py`). An oracle
  ends with status 3 when the reference reports an error in the input and
  with status 4 when the reference throws an exception on it; any other
  failure is the Java runtime and is run again, then stops the script
  (`scripts/scala_oracle.py`): it is never a skipped model. Each script
  fails when it finds fewer models the same than the floor that
  `scripts/ci-differential.sh` gives it.

## How the table is kept complete

A search of the sources for the names of collection fields misses a
collection held in a local variable, returned by a helper or built by a
fold or a `for` comprehension. `scripts/audit-scala-collections.py` checks
the table against the reference itself, in two ways; both fail if a site
has no row, and a row covers exactly the lines it names.

- `--static` (in CI) reads the byte code of `fpp.jar` and lists every call
  in `fpp.compiler` of an order-dependent method whose declared receiver is
  a `Set` or `Map` type, or a type of the Scala library wide enough to hold
  one: `Iterable`, `IterableOnce`, `Iterator`, a view, a mutable or Java
  map (`iterator`, `foreach`, `map`, `filter`, `foldLeft`, `toList`, `head`,
  `keys`, `values`, `++`, `union`, ...). It needs no input, so it also sees
  code that no test reaches. A call on a wide type whose receiver is a
  sequence is listed with its reason in `scripts/scala-audit/sequences.txt`;
  a line of that file that names no such call fails the check. What it
  cannot see: a hashed collection copied into a `List`, `Seq` or `Vector`
  on one line (that line has the row) and iterated on another through the
  sequence type; and the operations it takes as order-free (`exists`,
  `forall`, `toSet`, `toMap`, `diff`, `--`, lookups and insertions), whose
  result is a Boolean or a new collection that is listed where it is
  iterated. It is a check of the table, not a proof of completeness.
- Without options it runs the reference tools on the reference and
  supplemental inputs under a Java agent (`scripts/scala-audit/IterTrace.java`)
  that records, for every method of the Scala hashed and small `Set` and
  `Map` classes other than a lookup or an insertion, the line of
  `fpp.compiler` that called it and the class of the receiver. It sees a
  site whatever the static type, provided some input reaches it, and it
  prints `small only` for a site that no input reaches with a hashed
  collection (more than four elements): such a row is checked by reasoning
  or by a directed supplemental test, not by the corpus. A tool that cannot
  be run or times out fails the audit. A full run takes about an hour and
  JDK 25 or later; run it with `--record` when the pin moves (`AGENTS.md`):
  it writes the counts and the `small only` list to
  `docs/SCALA-COLLECTIONS-RUN.txt`. CI runs one job in 40 (`--every 40`)
  so that the script and the agent keep working.

Rows name line numbers of the pinned reference, for a reader. The identity
of a site is its enclosing class and method, the static type of the receiver
and the callee: `scripts/scala-audit/sites.txt` (generated, checked by CI)
holds both for each call of the static enumeration. When the pin moves,
`scripts/audit-scala-collections.py --static --rekey` carries the line
numbers of the rows and of `scripts/scala-audit/sequences.txt` over to the
new lines of the same calls, and prints the calls whose method or callee
changed or disappeared: those are the ones to read in the reference. A line
of a row that the static enumeration does not list (the inside of a range,
a line found only by the trace) is not moved and shows up as a site without
a row. Each line of `sequences.txt` gives the static type of the receiver
with the callee, which the script checks against the byte code, so that a
classification can be reviewed without opening the reference.

## Evidence

Each handled site has supplemental tests with expected output from the
reference (`hash_order_*`, `advb_*`, `revs_*`, `rev2s_*`, `review_hash_*`,
`rev3s_*`, `rev4s_*`,
`topology_omitted_*`, `c1_anon_struct_order`), with five or more elements so
that the collection is hashed. The functions themselves are compared with
the Scala library for histories of `+`, `-`, `--`, `filter`, `collect`,
`map`, `updated`, `++` of sets and `++` of maps
(`fpp_scala/tests/collection_order.rs`).
