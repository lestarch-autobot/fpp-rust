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
| holds a `Location` (identity hash) | not deterministic | declared in STATUS.md |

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
| `CheckTemplateInterfaceArgs.scala:11`, `:13` | `templateExpansionMap`, `params.values` (grow-only) | `check_template_interface_args.rs` | `collection_order`, `params_in_map_order` |
| `TemplateExpandAnalyzer.scala:40`, `CheckUses.scala:238` | `params.values` (grow-only) | `template_expansion.rs` | `param_indices_in_map_order` |
| `EnterTemplateExpansionSymbols.scala:191` | scope maps (grow-only) | `enter_template_expansion_symbols.rs` | `collection_order`, `string_map_values` |
| `BasicUseAnalyzer.scala:293-303` | `getImpliedUses`: `Set[ImpliedUse]` (grow-only) | `int_values.rs`, implied uses | `collection_order` |
| `CheckSystemDefs.scala:16` | `systemMap.keys` | `check_system_defs.rs` | at most one entry when the error is raised |
| `CheckTopologyInstances.scala:28` | `directTopologies` (grow-only) | `check_topology_instances.rs` | `Topology::in_map_order` |
| `ResolveTopologyInstances.scala:12`, `:20`, `:28` | `directTopologies`, `directComponentInstances`, `directTemplateArgs` (grow-only) | `resolve_topology_instances.rs` | `Topology::in_map_order` |
| `Topology.scala:54` | `directTopologies.keys`, `directTemplateArgs.keys` (grow-only) | `topology.rs` `get_imported_topology_symbols` | `Topology::in_map_order` |
| `ResolvePartiallyNumbered.scala:68` | `tis.union(transitiveImportSet) + ts` (union) | `resolve_partially_numbered.rs` `compute_transitive_imports` | `Collection::concat_set` |
| `ResolvePartiallyNumbered.scala:114`, `:115` | `transitiveImportSet`, `localConnectionMap` (grow-only) | `resolve_partially_numbered.rs` | stored in set order; `collection_order` |
| `ResolvePartiallyNumbered.scala:23`, `:40` | `connectionMap`, `portMap` (grow-only) | `resolve_partially_numbered.rs` | `string_map_values` |
| `ResolvePartiallyNumbered.scala:78` | `patternMap.values` (grow-only) | `resolve_partially_numbered.rs` | `collection_order` |
| `ResolvePartiallyNumbered.scala:140` | `localConnectionMap` folded into new maps | `resolve_partially_numbered.rs` | the result is a map of at most four graphs in the same order, or a hashed one; connections go to `TreeSet`s |
| `PatternResolver.scala:54` | `portMap.values.filter` (grow-only) | `pattern_resolver.rs` | `string_map_values` |
| `PatternResolver.scala:40`, `:76`, `ResolvePartiallyNumbered.scala:57` | `ConnectionPattern.targets` (identity hash) | `pattern_resolver.rs` | not deterministic (STATUS.md) |
| `MatchedPortNumbering.scala:207` | `unmatchedConnectionSet` (identity hash) | `matched_port_numbering.rs` | not deterministic (STATUS.md) |
| `MatchedPortNumbering.scala:213`, `ResolveUnconnectedPorts.scala:12`, `GeneralPortNumbering.scala:48`, `ResolvePartiallyNumbered.scala:79`, `DictionaryEntries.scala:48`, `DictionaryUsedSymbols.scala:17` | `componentInstanceMap.keys`: a `TreeMap` behind a `Map` type | `Topology::component_instance_map` | sorted (`BTreeMap`) |
| `ResolveUnconnectedPorts.scala:13`, `GeneralPortNumbering.scala:49` | `portMap.values` (grow-only) | `resolve_unconnected_ports.rs`, `general_port_numbering.rs` | each port is handled on its own; results go to sorted collections |
| `MatchedPortNumbering.scala:188` | `pcm1.keys.toSet ++ pcm2.keys.toSet` | `matched_port_numbering.rs` | lookup |
| `TransitionGraph.scala:39` | `arcMap.values`, each `Set[Arc]` (grow-only) | `transition_graph.rs` `get_reverse_graph` | `TransitionGraph::nodes`, `::arcs` |
| `ComputeTypeOptionMap.scala:24`, `CheckChoiceCycles.scala:45` | `arcMap(node)`: `Set[Arc]` (grow-only) | `compute_type_option_map.rs`, `check_choice_cycles.rs` | `TransitionGraph::arcs` |
| `CheckChoiceCycles.scala:10`, `CheckTGReachability.scala:10` | `arcMap.keys` (grow-only) | same | `TransitionGraph::nodes` |
| `CheckTGReachability.scala:26` | visited `Set[Node]` | `check_tg_reachability.rs` | lookup |
| `EvalConstantExprs.scala:327` | `anonStruct.members` (grow-only) | `eval_constant_exprs.rs` `struct_` | `collection_order` |
| `FinalizeTypeDefs.scala:238`, `Type.scala:324`, `:370`, `Value.scala:90`, `:460`, `:479`, `:496` | members of an anonymous struct mapped to a new map | `types.rs`, `value.rs` | no error is raised per member; the new map has the same keys in the same order |
| `Type.scala:380`, `Value.scala:487` | members shown in an error message (grow-only) | `types.rs`, `value/display.rs` | `collection_order` |
| `Type.scala:668` | members summed | `serialized_size.rs` | a sum |
| `TlmPacketSet.scala:50` | `getUsedIdSet` | `tlm_packet_set.rs` | lookup |
| `TlmPacketSet.scala:54` | `packetMap.values.flatMap(...).toMap` (grow-only; the last packet wins) | `tlm_packet_set.rs` `get_used_id_location_map` | `big_int_map_values` |
| `TlmPacketSet.scala:134` | `tlmChannelEntryMap.keys` (grow-only) | `tlm_packet_set.rs` `check_channel_usage` | `collection_order` |
| `Dictionary.scala:30` | `tlmChannelEntryMap` folded into the reverse map | `dictionary.rs` | lookup |
| `Analysis.scala:632` | `checkDictionaryNames(dictionary.toList)`: the command, event, channel, parameter, record, container and packet maps (grow-only) | `checks.rs` `check_dictionary_names` | `big_int_map_values` (`IdMap::values_in_order`) |
| `UsedSymbols.scala:132` | `usedSymbolSet.flatMap` | `used_symbols.rs` | the consumers sort or reorder the set (below) |
| `AddDependencies.scala:44`, `ComputeDependencies.scala:29` | `locationSpecifierMap.values`, `dependencyFileSet.diff` | `fpp_analysis` dependencies | the files go to sets that `fpp-depend` sorts |
| `AddStateEnums.scala:63`, `:115` | `aNames`: `Set` of annotated names | `add_state_enums.rs` | sorted by name; two equal names are an error located at the state machine either way |
| `GenericScope.scala:34` | scope shown as text | none | not printed by any tool |

## Tools and code generation

| Scala site | Collection (history) | fpp-rust site | Handling |
| --- | --- | --- | --- |
| `fpp-check.scala:37` | `topologyMap` (grow-only) | `fpp/src/tools/check.rs` | `collection_order` |
| `fpp-depend.scala:37-111` | file sets | `fpp/src/tools/depend.rs` | sorted |
| `fpp-locate-uses.scala:34` | `usedSymbolSet.flatMap` | `locate_uses.rs` | sorted |
| `fpp-to-cpp.scala:76`, `ComputeGeneratedFiles.scala:57-111` | `locationMap` | `to_cpp.rs`, `computed_names.rs` | sorted |
| `TopConfigObjects.scala:141` | `portMap.values.filter` (grow-only) | `config_objects.rs` `get_health_code` | `string_map_values` |
| `TopConfigObjects.scala:98-151` | `Map[Int, ComponentInstance]` of ping entries | `config_objects.rs` | indexed by port number |
| `TlmPacketSetCppWriter.scala:256` | `omittedIdSet.map(...)`, then a stable sort by name | `tlm_packet_set.rs` `write_omitted_entry_array` | `collection_order` of the identifiers, then of the entries |
| `TlmPacketSetCppWriter.scala:26`, `:37` | `packetMap`, `tlmChannelEntryMap` | `tlm_packet_set.rs` | sorted; `collection_order` among equal names |
| `StructCppWriter.scala:57` | `anonStruct.members.filter` (grow-only) | `fpp_cpp_writer` struct writer | `collection_order` |
| `ComponentCppWriterUtils.scala:53-296` | port, command, event, channel, parameter, record, container and state machine maps | `fpp_cpp_writer` component utilities | sorted |
| `TopComponents.scala:17-76`, `TopHelperFns.scala:153`, `TopologyCppWriterUtils.scala:21`, `TopComponentCppWriter.scala:41` | instance, connection and port maps | `fpp_cpp_writer/src/topology` | sorted |
| `TopComponentIncludes.scala:15`, `TopTlmPacketIncludes.scala:15`, `CppWriterState.scala:191-212`, `AliasCppWriter.scala:59` | include paths from maps and from `usedSymbolSet` | `fpp_cpp_writer` includes | sorted by the writer of each file |
| `TopHelperFns.scala:58` | `fnNames: Set[String]` | `fpp_cpp_writer/src/topology` | lookup |
| `StateMachineCppWriterUtils.scala:36`, `ComponentInternalStateMachines.scala:630` | leaf states, signal types | `fpp_cpp_writer` state machines | sorted |
| `DictionaryJsonEncoder.scala:41-66`, `:654`, `:666` | `usedSymbolSet` and the sets selected from it (`filter`, `collect`: derived from more than four framework definitions) | `fpp_dict_writer/src/encoder/symbols.rs` | `hash_set_order` |
| `DictionaryJsonEncoder.scala:33`, `:71-96` | entry maps keyed by identifier | `encoder/entries.rs` | sorted by identifier |
| `DictionaryJsonEncoder.scala:37`, `:574`, `:587` | `tlmPacketSetMap`, `packetMap`, `omittedIdSet` (grow-only) | `encoder/entries.rs` | `collection_order` |
| `DictionaryJsonEncoder.scala:180`, `:492`, `:631`, `:643` | members, limits and optional fields as JSON objects (grow-only) | `encoder/mod.rs` | `collection_order` by key |
| `LayoutWriter.scala:39` | `connectionMap` | `fpp_layout_writer` | one file per graph |

## Evidence

Each handled site has supplemental tests with expected output from the
reference (`hash_order_*`, `advb_*`, `revs_*`, `rev2s_*`, `review_hash_*`,
`topology_omitted_*`, `c1_anon_struct_order`), with five or more elements so
that the collection is hashed. The functions themselves are compared with
the Scala library for histories of `+`, `-`, `--`, `filter`, `collect`,
`map`, `updated` and `++` (`fpp_scala/tests/collection_order.rs`).
