use crate::semantics::{
    Component, ComponentInstance, Dictionary, FppSystem, FrameworkDefinitions, ImpliedUseSet,
    Interface, NestedScope, QualifiedName, Scope, Symbol, SymbolInterface, TemplateExpansion,
    TlmPacketSet, Topology, Type, UseDefMatching, Value, state_machine::StateMachine,
};
use fpp_ast::SpecLoc;
use fpp_core::SourceFile;
use indexmap::IndexMap;
use rustc_hash::{FxBuildHasher, FxHashMap as HashMap, FxHashSet as HashSet};
use std::collections::{BTreeMap, BTreeSet};
use std::sync::Arc;

mod arithmetic;
mod checks;
mod displayable;
mod id_map;
mod int_values;
mod lookups;
mod scopes;
pub use id_map::IdMap;

/// The elements of an array filled with one element whose hashing is one
/// unit of [`Analysis::bound_hash_work`]: 2^20 units are 2^30 elements,
/// about 1.4 s in a release build
pub const HASHED_ELEMENTS_PER_UNIT: u64 = 1 << 10;

/// The result of a pass, in the list of passes
pub(crate) trait Pass {
    /// [`Analysis::after_pass`]
    fn pass(self, a: &mut Analysis) -> std::ops::ControlFlow<()>;
}

impl Pass for std::ops::ControlFlow<()> {
    #[inline]
    fn pass(self, a: &mut Analysis) -> std::ops::ControlFlow<()> {
        a.after_pass(self)
    }
}

/// The members of the definitions of the model, for an analysis that goes
/// on past its errors: which member is in which, and which uses what
#[derive(Debug, Default)]
struct Members {
    /// The members that are being visited, innermost last
    visited: Vec<fpp_core::Node>,
    /// The count of emitted errors (`errors::emitted`) up to which the
    /// member of each error is left out
    errors_left_out: u64,
    /// [`crate::errors::emitted_outside_the_rule`] when the analysis
    /// began to go on past its errors
    outside_before: u64,
    /// The count of emitted errors when the analysis was told to go on
    /// past its errors: a pass that ends with more is one with an error
    errors_before: u64,
    /// The member that each member is in
    around: HashMap<fpp_core::Node, Option<fpp_core::Node>>,
    /// The members that are in each member
    inside: HashMap<fpp_core::Node, Vec<fpp_core::Node>>,
    /// The members with a use of a definition that each member is
    users: HashMap<fpp_core::Node, Vec<fpp_core::Node>>,
    /// The members that each member has a use of a definition of
    uses: HashMap<fpp_core::Node, Vec<fpp_core::Node>>,
    /// The members that hold one that is left out
    hold_one_left_out: HashSet<fpp_core::Node>,
    /// The members that were left out since the last pass ended
    left_out_in_the_pass: Vec<fpp_core::Node>,
    /// The members whose users and members were left out
    followed: HashSet<fpp_core::Node>,
    /// The places where the text was read with a name that is not
    /// written ([`Analysis::names_not_written`]): file and offset
    names_not_written: Vec<(String, fpp_core::BytePos)>,
    /// Where the text of the model is not read as written
    /// ([`Analysis::text_not_read`]): file and the offset it starts at
    text_not_read: Vec<(String, fpp_core::BytePos)>,
    /// Those of them whose innermost member is found
    text_not_read_found: HashSet<usize>,
    /// How many of those places are in a member that is left out for it
    names_not_written_found: HashSet<usize>,
    /// The members that are left out for a name that is not written: the
    /// innermost member around each place, the members around it, and
    /// every member with a use of a definition that one of them is
    without_a_name: HashSet<fpp_core::Node>,
}

/// What a pass keeps of where it is in the model, for
/// [`Analysis::member`]. The stacks of scopes are kept by their depths
/// and not copied: a pass pushes and pops on them and puts back one it
/// replaces before it ends, so what is below the depth at the start of a
/// member is as it was. A copy at each member is the square of the depth
/// of the model.
struct Place {
    scope_names: usize,
    nested_scopes: usize,
    parent_symbol: Option<Symbol>,
    template_def_id: Option<fpp_core::Node>,
    template_expansion: Option<fpp_core::Node>,
    template_expansion_id: Option<fpp_core::Node>,
    /// Whether a component, a component instance, an interface, a
    /// topology, a dictionary, a set of telemetry packets is under
    /// construction
    under_construction: [bool; 6],
    /// Whether a use-def path is open
    on_a_path: bool,
}

/// The analysis data structure
#[derive(Debug)]
pub struct Analysis {
    /// Whether the tool that runs the analysis has reported an error and
    /// stops there, as the reference does. An editor leaves it unset: its
    /// analysis carries on and reports every error, as far as its budget of
    /// work goes. The argument is the work done so far
    /// ([`Analysis::spend`]): a rule that depends on it and on nothing else
    /// stops at the same place on every machine.
    /// Set through [`Analysis::stop_after_error_when`].
    stop_after_error: Option<fn(u64) -> bool>,
    /// Whether [`Analysis::stop_after_error`] has said to stop
    stopped: std::sync::atomic::AtomicBool,
    /// Who is told that the analysis goes on where a compiler tool ends:
    /// see [`Analysis::go_on_past_errors`]. A compiler tool leaves it unset
    goes_on: Option<fn()>,
    /// The members of definitions that ended a pass of an analysis that
    /// goes on: the passes after it leave them out
    left_out: HashSet<fpp_core::Node>,
    /// What an analysis that goes on keeps to tell what depends on a
    /// member that is left out ([`Analysis::leave_out_what_depends`])
    members: Members,
    /// Who is told of every early return ([`Analysis::early`])
    early_returns: Option<fn(&'static std::panic::Location<'static>)>,
    /// The work done so far, in units: see [`Analysis::spend`]
    work: std::sync::atomic::AtomicU64,
    /// The most units that hashing may take ([`Analysis::bound_hash_work`])
    hash_budget: Option<u64>,
    /// The units that hashing took so far ([`Analysis::spend_on_hash`])
    hash_work: std::sync::atomic::AtomicU64,
    /// What the analysis first left out because an earlier pass had failed
    /// on it, if anything: see [`Analysis::skip`]
    skipped: std::sync::OnceLock<&'static str>,
    /// The port instance identifiers of component instances, by qualified
    /// name: a topology and the topologies that import it share one
    /// identifier per port, instead of one copy each.
    pub(crate) port_instance_identifiers:
        std::sync::Mutex<HashMap<String, Vec<crate::semantics::PortInstanceIdentifier>>>,
    /// The mapping from included files `.fppi` to the context they were included in
    pub include_context_map: HashMap<SourceFile, fpp_parser::IncludeParentKind>,
    /// The paths of the files on the command line: these are not dependencies
    pub input_file_set: BTreeSet<String>,
    /// The nesting level of the dependency analysis: 1 while analyzing the
    /// input files, and one more for each dependency file followed
    pub level: u32,
    /// The paths of the dependency files
    pub dependency_file_set: BTreeSet<String>,
    /// The paths of the files the input files depend on directly, including
    /// the files they include
    pub direct_dependency_file_set: BTreeSet<String>,
    /// The paths of the dependency files that cannot be opened
    pub missing_dependency_file_set: BTreeSet<String>,
    /// The dependency files parsed so far, by path
    pub dependency_tu_map: BTreeMap<String, fpp_ast::TransUnit>,
    /// Whether the dependency analysis follows the dictionary location
    /// specifiers: it does after the first deployment
    pub include_dictionary_deps: bool,
    /// A map from pairs (spec loc kind, qualified name) to spec locs.
    pub location_specifier_map: IndexMap<(fpp_ast::SpecLocKind, QualifiedName), Arc<SpecLoc>>,
    /// A list of unqualified names representing the enclosing scope names,
    /// with the innermost name at the head of the list. For example, inside
    /// module B where B is inside A and A is at the top level, the module name
    /// list is [ B, A ].
    pub(crate) scope_name_list: std::collections::VecDeque<String>,
    /// Whether dictionary generation is required
    pub dictionary_generation: bool,
    /// The current nested scope for symbol lookup
    pub(crate) nested_scope: NestedScope,
    /// The outermost scope
    pub global_scope: Scope,
    /// The current parent symbol
    pub(crate) parent_symbol: Option<Symbol>,
    /// The mapping from symbols to their parent symbols
    pub parent_symbol_map: HashMap<Symbol, Symbol>,
    /// The mapping from symbols with scopes to their scopes
    pub symbol_scope_map: HashMap<Symbol, Scope>,
    /// The mapping from uses (by node ID) to their definitions
    pub use_def_map: HashMap<fpp_core::Node, Symbol>,
    /// The mapping from definition node ID to their entered symbol
    pub symbol_map: HashMap<fpp_core::Node, Symbol>,
    /// The set of symbols visited so far
    pub(crate) visited_symbol_set: HashSet<Symbol>,
    /// The set of symbols on the current use-def path.
    /// Used during cycle analysis.
    pub(crate) use_def_symbol_set: HashSet<Symbol>,
    /// The list of use-def matchings on the current use-def path.
    /// Used during cycle analysis.
    pub(crate) use_def_matching_list: Vec<UseDefMatching>,
    /// The mapping from type and constant symbols, expressions,
    /// and type names to their types
    pub type_map: HashMap<fpp_core::Node, Arc<Type>>,
    /// The mapping from constant symbols and expressions to their values.
    pub value_map: HashMap<fpp_core::Node, Value>,
    /// The set of symbols used. Used during code generation.
    pub(crate) used_symbol_set: HashSet<Symbol>,
    /// The framework definitions present in the model
    pub framework_definitions: FrameworkDefinitions,
    /// The map from component symbols to components
    pub component_map: HashMap<Symbol, Component>,
    /// The components that were refused when they were complete (a port
    /// matching or a rule of the whole component), as far as they were
    /// built. No pass of the compiler reads them: an editor resolves the
    /// names of their members in them
    pub refused_component_map: HashMap<Symbol, Component>,
    /// The topologies whose resolution an error ended, in an analysis that
    /// goes on past its errors: they are in no map
    pub(crate) refused_topologies: std::collections::HashSet<Symbol>,
    /// The component under construction
    pub(crate) component: Option<Component>,
    /// The map from component instance symbols to component instances, in
    /// the order the instances were checked
    pub component_instance_map: indexmap::IndexMap<Symbol, ComponentInstance, FxBuildHasher>,
    /// The component instance under construction
    pub(crate) component_instance: Option<ComponentInstance>,
    /// The map from interface symbols to interfaces
    pub interface_map: HashMap<Symbol, Interface>,
    /// The interface under construction
    pub(crate) interface: Option<Interface>,
    /// The map from topology symbols to 'partial' topologies
    /// with only port interface/instance information
    pub(crate) partial_topology_map: HashMap<Symbol, Topology>,
    /// The map from topology symbols to topologies, in the order the
    /// topologies were resolved
    pub topology_map: indexmap::IndexMap<Symbol, Topology, FxBuildHasher>,
    /// The topology under construction
    pub(crate) topology: Option<Topology>,
    /// The map from state machine symbols to state machines
    pub state_machine_map: HashMap<Symbol, StateMachine>,
    /// The map from topology symbols to dictionaries
    pub dictionary_map: HashMap<Symbol, Dictionary>,
    /// The dictionary under construction
    pub(crate) dictionary: Option<Dictionary>,
    /// The telemetry packet set under construction
    pub(crate) tlm_packet_set: Option<TlmPacketSet>,
    /// The mapping from nodes to implied uses
    pub implied_use_map: HashMap<fpp_core::Node, ImpliedUseSet>,
    /// Node of the current template definition
    pub(crate) template_def_id: Option<fpp_core::Node>,
    /// The node of the template expansion specifier whose expansion we are
    /// currently analyzing inside of
    pub(crate) template_expansion: Option<fpp_core::Node>,
    /// Node of the current template expansion specifier
    pub(crate) template_expansion_id: Option<fpp_core::Node>,
    /// The mapping from template expansion specifier nodes to their expansions,
    /// in the order the expansions are entered
    pub template_expansion_map: IndexMap<fpp_core::Node, TemplateExpansion>,
    /// The template expansion specifiers whose members
    /// [`crate::transform::ExpandTemplates`] generated, as opposed to members
    /// written in the source (`expand T { ... }`). A symbol of the reference
    /// holds the node of its definition before the expansion.
    pub generated_expansions: HashSet<fpp_core::Node>,
    /// The expansions that only check a template that the model never
    /// expands (`check_unexpanded_templates`). A compiler tool has none.
    pub(crate) trial_expansions: HashSet<fpp_core::Node>,
    /// The constant arguments of those: each has the type of its parameter
    /// and a value of it
    pub(crate) placeholders: HashSet<fpp_core::Node>,
    /// The set of symbols defined with a dictionary specifier
    pub dictionary_symbol_set: HashSet<Symbol>,
    /// The mapping from system symbols to systems
    pub system_map: HashMap<Symbol, FppSystem>,

    /// The shared "unknown" type of a type name that does not resolve to a
    /// type. Created lazily on first use so that `CheckTypeUses` can give
    /// every type name an entry in `type_map`, letting later passes read a
    /// type without handling the unresolved case.
    unknown_type: Option<Arc<Type>>,
}

impl Default for Analysis {
    fn default() -> Self {
        Self::new()
    }
}

impl Analysis {
    /// Record that the analysis leaves out `what`, where the reference would
    /// look it up unconditionally (`Map.apply`).
    ///
    /// The passes report an error and carry on, for the editor; a later pass
    /// then finds no entry for the definition that failed and leaves it out.
    /// That is sound only if the error was reported. A compiler tool checks
    /// it: analysis that skipped something and reported no error is an
    /// internal error, never a success.
    pub fn skip(&self, what: &'static str) {
        let _ = self.skipped.set(what);
    }

    /// Say that a pass returns here without recording anything
    /// (`docs/CRASH-REACHABILITY.md`, "Early returns"), to whoever asked
    /// with [`Analysis::trace_early_returns`]: the test that every such
    /// return is reached by a model (`tests/early_returns.rs`).
    #[track_caller]
    #[inline]
    pub fn early(&self) {
        if let Some(trace) = self.early_returns {
            trace(std::panic::Location::caller());
        }
    }

    /// Call `trace` with the place of every [`Analysis::early`]
    pub fn trace_early_returns(&mut self, trace: fn(&'static std::panic::Location<'static>)) {
        self.early_returns = Some(trace);
    }

    /// Go on where a compiler tool ends the analysis, for an editor, and
    /// tell `told` each time. A compiler tool never calls this, and then
    /// nothing below differs from the reference: the first error of a
    /// pass that cannot go on ends the analysis.
    ///
    /// With it, a member of a definition (of a module, a component, a
    /// topology, ...) on which a pass ends is left out of that pass and of
    /// every pass after it, and the pass goes on with the next member; a
    /// pass that ends does not end the passes after it. What does not depend on the member that
    /// failed is analyzed as in a model without it. What does depend on
    /// it finds no entry and is left out too ([`Analysis::skip`]), or
    /// reports an error that is a consequence of the first: `told` is
    /// called at each such end, so that the editor can leave out what is
    /// reported after it, as it did when the analysis ended there.
    pub fn go_on_past_errors(&mut self, told: fn()) {
        self.goes_on = Some(told);
        self.members.errors_before = crate::errors::emitted();
        self.members.outside_before = crate::errors::emitted_outside_the_rule();
    }

    /// The places where the text of the model was read with a name that
    /// its author has not written yet (`fpp_parser::parse_with_missing_name`:
    /// the syntax error there is reported), for an analysis that goes on
    /// past its errors. The definition around such a place is not the one
    /// of the finished text: its name, or the name of a member of it, is
    /// unknown. So it is left out as a member that failed, without a
    /// diagnostic, and what uses it is left out by the same rule
    /// ([`Analysis::leave_out_what_depends`]); a use of a name that is not
    /// defined where such a definition is in scope may be a use of it and
    /// is left out too (`CheckUsesHelpers::get_symbol_for_name`).
    pub fn names_not_written(&mut self, places: Vec<(String, fpp_core::BytePos)>) {
        self.members.names_not_written = places;
    }

    /// The places from which the text of a file of the model is not read
    /// as it is written, to the end of that file
    /// (`fpp_parser::parse_with_missing_name`: an enclosure that the parser
    /// closed itself, an element that it skipped, a file that is not
    /// included), for an analysis that goes on past its errors. What is
    /// read there is not what the finished text defines: a definition may
    /// be in another definition, missing, or there twice. So the
    /// innermost member around each place and every member that starts
    /// after it in the file are left out as a definition without its name
    /// is ([`Analysis::names_not_written`]), and a name that is not
    /// defined may be one that is missing there
    /// (`CheckUsesHelpers::get_symbol_for_name`).
    ///
    /// `element_skipped`: the parser skipped an element of an error that
    /// is left, or the text goes on after its end: a definition may be
    /// there too.
    pub fn text_not_read(
        &mut self,
        places: Vec<(String, fpp_core::BytePos)>,
        element_skipped: bool,
    ) {
        crate::errors::definitions_may_be_missing(element_skipped || !places.is_empty());
        self.members.text_not_read = places;
    }

    /// Whether `member`, whose first visit ends, starts in text that is
    /// not read as written or is the innermost member around its start
    fn is_in_text_not_read(&mut self, member: fpp_core::Node) -> bool {
        if self.members.text_not_read.is_empty() {
            return false;
        }
        let span = fpp_core::Spanned::span(&member);
        let (start, end) = (span.start().pos(), span.end().pos());
        let file = span.file().uri();
        let mut holds = false;
        for (place, (uri, at)) in self.members.text_not_read.iter().enumerate() {
            if *uri != file || end < *at {
                continue;
            }
            if start >= *at {
                holds = true;
            } else if self.members.text_not_read_found.insert(place) {
                // (a member around this one comes later and is kept)
                holds = true;
            }
        }
        holds
    }

    /// Leave out `member`, whose first visit ends, if it is the innermost
    /// member around a name that is not written, or is in text that is
    /// not read as written
    fn leave_out_without_a_name(&mut self, member: fpp_core::Node) {
        let mut holds = self.is_in_text_not_read(member);
        if !holds
            && self.members.names_not_written.len() == self.members.names_not_written_found.len()
        {
            return;
        }
        let span = fpp_core::Spanned::span(&member);
        let (start, end) = (span.start(), span.end());
        let mut file = None;
        for (place, (uri, at)) in self.members.names_not_written.iter().enumerate() {
            if self.members.names_not_written_found.contains(&place)
                || !(start.pos()..=end.pos()).contains(at)
                || file.get_or_insert_with(|| span.file().uri()) != uri
            {
                continue;
            }
            self.members.names_not_written_found.insert(place);
            holds = true;
        }
        if !holds {
            return;
        }
        self.leave_out(member);
        let mut around = Some(member);
        while let Some(holds) = around {
            if !self.members.without_a_name.insert(holds) {
                break;
            }
            around = self.members.around.get(&holds).copied().flatten();
        }
    }

    /// An analysis that goes on past its errors keeps here what the
    /// reference drops with the error just reported (a component without
    /// the member that failed): what is reported from here on may be a
    /// consequence of that error, and the editor is told so
    /// ([`Analysis::go_on_past_errors`])
    pub(crate) fn goes_on_after_an_error(&self) {
        if let Some(told) = self.goes_on {
            told();
        }
    }

    /// Whether a topology keeps one port or connection whose check gave
    /// `checked`. An analysis that goes on past its errors keeps the ports
    /// and connections of a topology that are not in error, as a component
    /// keeps its own ports: the error of the one in error is reported and
    /// the topology is without it (`false`). The compiler tools end at
    /// the error.
    pub(crate) fn keeps_in_topology(
        &self,
        checked: crate::errors::SemanticResult,
    ) -> crate::errors::SemanticResult<bool> {
        match checked {
            Ok(()) => Ok(true),
            Err(error) if self.goes_on_past_errors() => {
                error.emit();
                self.goes_on_after_an_error();
                Ok(false)
            }
            Err(error) => Err(error),
        }
    }

    /// of a member that is complete without it (a component whose members
    /// are all built): the member is not left out for the error
    /// ([`Analysis::member`])
    pub(crate) fn goes_on_with_the_member(&mut self) {
        self.goes_on_after_an_error();
        self.members.errors_left_out = crate::errors::emitted();
    }

    /// Whether the analysis goes on past its errors
    /// ([`Analysis::go_on_past_errors`])
    pub(crate) fn goes_on_past_errors(&self) -> bool {
        self.goes_on.is_some()
    }

    fn place(&self) -> Place {
        Place {
            scope_names: self.scope_name_list.len(),
            nested_scopes: self.nested_scope.depth(),
            parent_symbol: self.parent_symbol.clone(),
            template_def_id: self.template_def_id,
            template_expansion: self.template_expansion,
            template_expansion_id: self.template_expansion_id,
            under_construction: [
                self.component.is_some(),
                self.component_instance.is_some(),
                self.interface.is_some(),
                self.topology.is_some(),
                self.dictionary.is_some(),
                self.tlm_packet_set.is_some(),
            ],
            on_a_path: !self.use_def_symbol_set.is_empty()
                || !self.use_def_matching_list.is_empty(),
        }
    }

    /// Back to `place`, after a member that ended its walk there. What
    /// the member left under construction is dropped
    fn return_to(&mut self, place: Place) {
        // The innermost name is at the front
        let above = self.scope_name_list.len().saturating_sub(place.scope_names);
        self.scope_name_list.drain(..above);
        self.nested_scope.pop_to(place.nested_scopes);
        self.parent_symbol = place.parent_symbol;
        self.template_def_id = place.template_def_id;
        self.template_expansion = place.template_expansion;
        self.template_expansion_id = place.template_expansion_id;
        let [
            component,
            instance,
            interface,
            topology,
            dictionary,
            packets,
        ] = place.under_construction;
        if !component {
            self.component = None;
        }
        if !instance {
            self.component_instance = None;
        }
        if !interface {
            self.interface = None;
        }
        if !topology {
            self.topology = None;
        }
        if !dictionary {
            self.dictionary = None;
        }
        if !packets {
            self.tlm_packet_set = None;
        }
        if !place.on_a_path {
            self.use_def_symbol_set.clear();
            self.use_def_matching_list.clear();
        }
    }

    /// Visit a member of a definition with `visit` (the `visit_member` of
    /// the passes). An analysis that goes on past its errors
    /// ([`Analysis::go_on_past_errors`]) goes on with the next member when
    /// this one ends the walk; any other ends there, as the reference.
    #[inline]
    pub(crate) fn member(
        &mut self,
        member: fpp_core::Node,
        visit: impl FnOnce(&mut Analysis) -> std::ops::ControlFlow<()>,
    ) -> std::ops::ControlFlow<()> {
        let Some(told) = self.goes_on else {
            return visit(self);
        };
        if self.left_out.contains(&member) {
            return std::ops::ControlFlow::Continue(());
        }
        let depth = self.members.visited.len();
        if depth == 0 {
            // (what was emitted outside a member is not of this one)
            self.members.errors_left_out = crate::errors::emitted();
        }
        let first_visit = !self.members.around.contains_key(&member);
        if first_visit {
            // The first pass that visits a member visits it where it is
            // written: a later one may come to it from a use
            let around = self.members.visited.last().copied();
            self.members.around.insert(member, around);
            if let Some(around) = around {
                self.members.inside.entry(around).or_default().push(member);
            }
        }
        self.members.visited.push(member);
        let place = self.place();
        let follows = self.uses_what_holds_one_left_out(member);
        let around = crate::errors::enter_member(follows);
        let ended = visit(self);
        crate::errors::leave_member(around);
        self.members.visited.truncate(depth);
        if self.stopped() {
            return ended;
        }
        if first_visit {
            self.leave_out_without_a_name(member);
        }
        // An error that was emitted in the member and did not end its
        // walk leaves it out as well: no later check runs on a member
        // whose error is reported (a member in it that was left out for
        // the error is not counted again)
        let emitted = crate::errors::emitted();
        let reported = emitted > self.members.errors_left_out;
        self.members.errors_left_out = emitted;
        if ended.is_continue() && !reported {
            return ended;
        }
        self.leave_out(member);
        if ended.is_break() {
            // (What is reported after an error that did not end the walk
            // is of other members, as before: the passes that report
            // every error of theirs)
            self.return_to(place);
            told();
        }
        std::ops::ControlFlow::Continue(())
    }

    /// The result of a stage that is no walk of members (the expansion
    /// of a template): `result`, unless the analysis goes on past its
    /// errors. Then the error is reported and `member` is left out, as
    /// [`Analysis::member`] does for a walk.
    pub(crate) fn or_leave_out(
        &mut self,
        member: fpp_core::Node,
        result: crate::errors::SemanticResult,
    ) -> crate::errors::SemanticResult {
        let Some(told) = self.goes_on else {
            return result;
        };
        if let Err(error) = result {
            let around = crate::errors::enter_member(false);
            error.emit();
            crate::errors::leave_member(around);
            if self.stopped() {
                return Ok(());
            }
            self.leave_out(member);
            told();
        }
        Ok(())
    }

    /// Report the errors of a check that is no walk of members (one over
    /// a map of the analysis): each of `errors` is of the member next to
    /// it. A compiler tool reports them as they are; an analysis that
    /// goes on past its errors reports the first one of a member and
    /// leaves the member out, as [`Analysis::member`] does for a walk.
    pub(crate) fn report_of_members(
        &mut self,
        errors: Vec<(fpp_core::Node, crate::errors::SemanticError)>,
    ) -> std::ops::ControlFlow<()> {
        let mut ended = std::ops::ControlFlow::Continue(());
        for (member, error) in errors {
            ended = std::ops::ControlFlow::Break(());
            if self.goes_on.is_none() {
                error.emit();
            } else if !self.left_out.contains(&member) {
                // (the result is the member left out: the pass goes on)
                let _ = self.or_leave_out(member, Err(error));
            }
        }
        ended
    }

    /// Leave `member` out of the passes that follow
    fn leave_out(&mut self, member: fpp_core::Node) {
        if !self.left_out.insert(member) {
            return;
        }
        self.members.left_out_in_the_pass.push(member);
        let mut around = self.members.around.get(&member).copied().flatten();
        while let Some(holds) = around {
            if !self.members.hold_one_left_out.insert(holds) {
                break;
            }
            around = self.members.around.get(&holds).copied().flatten();
        }
    }

    /// Record that the use `used` is resolved to `symbol`
    pub(crate) fn resolved(&mut self, used: fpp_core::Node, symbol: Symbol) {
        if self.goes_on.is_some()
            && let Some(user) = self.members.visited.last().copied()
            && let Some(defined) = self.member_of(&symbol)
        {
            self.members.users.entry(defined).or_default().push(user);
            self.members.uses.entry(user).or_default().push(defined);
            // A module with a definition that has no name yet is the
            // module that it will be: the use of that definition finds
            // no name in it (`CheckUsesHelpers::get_symbol_for_name`)
            if self.members.without_a_name.contains(&defined)
                && !matches!(symbol, Symbol::Module(_))
            {
                self.leave_out_the_user_of_no_name(user);
            }
        }
        self.use_def_map.insert(used, symbol);
    }

    /// Leave out `user`, the member being visited, which uses a
    /// definition without its name or without the name of a member: what
    /// is reported in it from here on follows from the syntax error there
    fn leave_out_the_user_of_no_name(&mut self, user: fpp_core::Node) {
        crate::errors::follows_from_here();
        if self.members.without_a_name.insert(user) {
            self.leave_out(user);
        }
    }

    /// Whether `member`, or a member inside it, uses a definition that
    /// holds a member left out: what a pass reports in it may follow from
    /// what the definition lacks (a port of a topology without one of its
    /// instances), so it is left out without a diagnostic
    fn uses_what_holds_one_left_out(&self, member: fpp_core::Node) -> bool {
        if self.members.hold_one_left_out.is_empty() {
            return false;
        }
        let mut within = vec![member];
        while let Some(member) = within.pop() {
            let uses = self.members.uses.get(&member);
            if (uses.into_iter().flatten())
                .any(|used| *used != member && self.members.hold_one_left_out.contains(used))
            {
                return true;
            }
            within.extend(self.members.inside.get(&member).into_iter().flatten());
        }
        false
    }

    /// The member that defines `symbol`, or that the definition is in (a
    /// constant of an enumeration is no member)
    fn member_of(&self, symbol: &Symbol) -> Option<fpp_core::Node> {
        let mut symbol = symbol;
        loop {
            let node = symbol.node();
            if self.members.around.contains_key(&node) {
                return Some(node);
            }
            symbol = self.parent_symbol_map.get(symbol)?;
        }
    }

    /// The member being visited takes the members of the definition that
    /// the use `used` names (an interface that it imports). When a member
    /// of that definition is left out, the member being visited is
    /// without that member only, as the definition is: it keeps the other
    /// members, and it and the members around it hold one left out
    /// ([`Analysis::uses_what_holds_one_left_out`]: what follows from the
    /// member that is missing is not published, and what is made from the
    /// whole definition is absent, [`Analysis::has_all_of`]).
    pub(crate) fn takes_the_members_of(&mut self, used: fpp_core::Node) {
        let Some(defined) = self.use_def_map.get(&used).map(SymbolInterface::node) else {
            return;
        };
        if !self.left_out_in(defined) {
            return;
        }
        let mut around = self.members.visited.last().copied();
        while let Some(holds) = around {
            if !self.members.hold_one_left_out.insert(holds) {
                break;
            }
            around = self.members.around.get(&holds).copied().flatten();
        }
    }

    /// Whether `member`, or a member in it, is left out of the passes
    /// that follow, in an analysis that goes on past its errors. For a
    /// pass that analyzes a definition as a whole (a state machine).
    pub(crate) fn left_out_in(&self, member: fpp_core::Node) -> bool {
        self.left_out.contains(&member) || self.members.hold_one_left_out.contains(&member)
    }

    /// Whether `symbol` is defined by, in or beside a member that an
    /// analysis that goes on past its errors left out: what a pass did
    /// not record for it (a value, a type) may be missing for that.
    #[doc(hidden)]
    pub fn is_by_what_is_left_out(&self, symbol: &Symbol) -> bool {
        let mut around = self.member_of(symbol);
        while let Some(holds) = around {
            if self.left_out_in(holds) {
                return true;
            }
            around = self.members.around.get(&holds).copied().flatten();
        }
        false
    }

    /// Whether `symbol` is defined inside a member that an analysis that
    /// goes on past its errors left out (in an expansion that failed): the
    /// member is absent for the passes that follow, and so is what it
    /// holds. The name of a member that is itself left out is not: it is
    /// in the text, and a use of it resolves.
    #[doc(hidden)]
    pub fn is_inside_what_is_left_out(&self, symbol: &Symbol) -> bool {
        let Some(member) = self.member_of(symbol) else {
            return false;
        };
        let mut around = self.members.around.get(&member).copied().flatten();
        while let Some(holds) = around {
            if self.left_out.contains(&holds) {
                return true;
            }
            around = self.members.around.get(&holds).copied().flatten();
        }
        false
    }

    /// Whether the analysis has all of the definition `symbol`: false for
    /// a definition that an analysis that goes on past its errors left
    /// out, or left a member out of. What presents a definition as a whole
    /// (a diagram) presents it only then: without a member it would be
    /// another definition, not the one in the text.
    #[doc(hidden)]
    pub fn has_all_of(&self, symbol: &Symbol) -> bool {
        !self.left_out_in(symbol.node())
    }

    /// Whether the analysis has all of `topology`: of its definition, of
    /// the topologies that it imports, of its instances and of their
    /// components ([`Analysis::has_all_of`])
    #[doc(hidden)]
    pub fn has_all_of_topology(&self, topology: &Topology) -> bool {
        self.has_all_of(&topology.symbol)
            && topology
                .transitive_import_set
                .iter()
                .all(|imported| self.has_all_of(imported))
            && topology.component_instance_map().keys().all(|instance| {
                !self.left_out_in(fpp_ast::AstNode::id(&*instance.node))
                    && self.has_all_of(&instance.component_symbol)
            })
    }

    /// The rule that the passes of an analysis that goes on rely on: **a
    /// pass visits a member only if every pass before it went through
    /// that member and through every definition the member uses.** So a
    /// pass finds what the passes before it enter for each definition it
    /// comes to, by a visit or by a use, as in an analysis without errors.
    ///
    /// Enforced here, when a pass ends: every member with a use of a
    /// definition that the pass left out (or of one in a member that it
    /// left out) is left out too, and so on for the uses of what those
    /// define. A pass that analyzes a definition as a whole and not
    /// member by member (a state machine) asks [`Analysis::left_out_in`].
    /// Each member is followed once in an analysis.
    fn leave_out_what_depends(&mut self) {
        while let Some(member) = self.members.left_out_in_the_pass.pop() {
            if !self.members.followed.insert(member) {
                continue;
            }
            let mut within = vec![member];
            while let Some(member) = within.pop() {
                let without_a_name = self.members.without_a_name.contains(&member);
                for user in self.members.users.remove(&member).unwrap_or_default() {
                    self.leave_out(user);
                    if without_a_name {
                        self.members.without_a_name.insert(user);
                    }
                }
                if let Some(inside) = self.members.inside.get(&member) {
                    within.extend(
                        inside
                            .iter()
                            .filter(|member| self.members.followed.insert(**member)),
                    );
                }
            }
        }
    }

    /// The result of a pass that returned `ended`: the same, unless the
    /// analysis goes on past its errors ([`Analysis::go_on_past_errors`]).
    /// Then the passes that follow run, except after a stop
    /// ([`Analysis::stop_after_error`]), without the members that the
    /// pass left out and without what depends on them
    /// ([`Analysis::leave_out_what_depends`]).
    pub(crate) fn after_pass(
        &mut self,
        ended: std::ops::ControlFlow<()>,
    ) -> std::ops::ControlFlow<()> {
        let Some(told) = self.goes_on else {
            return ended;
        };
        if self.stopped() {
            return std::ops::ControlFlow::Break(());
        }
        // The reference ends after a pass with an error, whether or not
        // the error ended the walk of the pass (a pass that reports every
        // error of its own does not end at one)
        if ended.is_break() {
            told();
        }
        self.leave_out_what_depends();
        std::ops::ControlFlow::Continue(())
    }

    /// Whether [`Analysis::stop_after_error`] has said to stop
    fn stopped(&self) -> bool {
        self.stopped.load(std::sync::atomic::Ordering::Relaxed)
    }

    /// Stop the analysis at its stops when `reported` says so, given the work
    /// done so far (the field `stop_after_error`). Set once, before the
    /// analysis runs, by the tool that owns it.
    pub fn stop_after_error_when(&mut self, reported: fn(u64) -> bool) {
        self.stop_after_error = Some(reported);
    }

    /// Break when the tool stops at the error that was reported
    /// ([`Analysis::stop_after_error`]): the work that follows cannot change
    /// what the tool prints.
    pub fn stop_after_error(&self) -> std::ops::ControlFlow<()> {
        match self.stop_after_error {
            Some(reported) if reported(self.work()) => {
                self.stopped
                    .store(true, std::sync::atomic::Ordering::Relaxed);
                std::ops::ControlFlow::Break(())
            }
            _ => std::ops::ControlFlow::Continue(()),
        }
    }

    /// Count `units` of work. The passes whose cost is not linear in the
    /// size of the model count what they do: a unit is one member of a
    /// topology or of an interface that is resolved (an instance, a
    /// connection, a port), imported members included, and one for the
    /// definition itself. The count depends on the model only, not on the
    /// machine or its load, so a tool that goes on after an error can bound
    /// that work without a clock ([`Analysis::stop_after_error`]).
    pub fn spend(&self, units: u64) {
        self.work
            .fetch_add(units, std::sync::atomic::Ordering::Relaxed);
    }

    /// The work counted so far ([`Analysis::spend`])
    pub fn work(&self) -> u64 {
        self.work.load(std::sync::atomic::Ordering::Relaxed)
    }

    /// Bound the hashing of arrays filled with one element to `units`
    /// ([`HASHED_ELEMENTS_PER_UNIT`] elements each) for this analysis. The
    /// reference orders the component instances at a matched port by a
    /// hash that takes one step per element of such an array, 2^31 - 1 of
    /// them in seconds. A compiler tool sets no bound and takes that time.
    /// An editor sets one: when two or more connections have no match and
    /// naming the first takes more hashing than this, the analysis reports
    /// [`SemanticError::MissingConnectionsNotOrdered`] instead. The count
    /// depends on the model only, as [`Analysis::spend`].
    pub fn bound_hash_work(&mut self, units: u64) {
        self.hash_budget = Some(units);
    }

    /// Count the hash of an array of `elements` equal elements; whether
    /// the analysis may compute it
    pub(crate) fn spend_on_hash(&self, elements: usize) -> bool {
        let units = (elements as u64).div_ceil(HASHED_ELEMENTS_PER_UNIT);
        let ordering = std::sync::atomic::Ordering::Relaxed;
        let spent = self.hash_work.fetch_add(units, ordering) + units;
        self.hash_budget.is_none_or(|budget| spent <= budget)
    }

    /// The units that hashing took so far ([`Analysis::spend_on_hash`]).
    /// For the tests of the bound: no tool reads it.
    #[doc(hidden)]
    pub fn hash_work(&self) -> u64 {
        self.hash_work.load(std::sync::atomic::Ordering::Relaxed)
    }

    /// Whether hashing has passed its bound ([`Analysis::bound_hash_work`])
    pub(crate) fn hash_work_is_refused(&self) -> bool {
        self.hash_budget
            .is_some_and(|budget| self.hash_work() > budget)
    }

    /// What the analysis first left out ([`Analysis::skip`]), if anything
    pub fn skipped(&self) -> Option<&'static str> {
        self.skipped.get().copied()
    }

    pub fn new() -> Analysis {
        // Validate that Analysis is thread safe
        fn is_sync<T: Sync>() {}
        is_sync::<Analysis>();

        Analysis {
            skipped: Default::default(),
            stop_after_error: None,
            early_returns: None,
            stopped: std::sync::atomic::AtomicBool::new(false),
            goes_on: None,
            left_out: Default::default(),
            members: Default::default(),
            work: std::sync::atomic::AtomicU64::new(0),
            hash_budget: None,
            hash_work: std::sync::atomic::AtomicU64::new(0),
            port_instance_identifiers: Default::default(),
            include_context_map: Default::default(),
            input_file_set: Default::default(),
            level: 0,
            dependency_file_set: Default::default(),
            direct_dependency_file_set: Default::default(),
            missing_dependency_file_set: Default::default(),
            dependency_tu_map: Default::default(),
            include_dictionary_deps: false,
            location_specifier_map: Default::default(),
            scope_name_list: std::collections::VecDeque::new(),
            dictionary_generation: false,
            nested_scope: NestedScope::empty(),
            global_scope: Scope::empty(),
            parent_symbol: None,
            parent_symbol_map: Default::default(),
            symbol_scope_map: Default::default(),
            use_def_map: Default::default(),
            symbol_map: Default::default(),
            visited_symbol_set: Default::default(),
            use_def_symbol_set: Default::default(),
            use_def_matching_list: vec![],
            type_map: Default::default(),
            value_map: Default::default(),
            used_symbol_set: Default::default(),
            framework_definitions: Default::default(),
            component_map: Default::default(),
            refused_component_map: Default::default(),
            refused_topologies: Default::default(),
            component: None,
            component_instance_map: Default::default(),
            component_instance: None,
            interface_map: Default::default(),
            interface: None,
            partial_topology_map: Default::default(),
            topology_map: Default::default(),
            topology: None,
            state_machine_map: Default::default(),
            dictionary_map: Default::default(),
            dictionary: None,
            tlm_packet_set: None,
            implied_use_map: Default::default(),
            template_def_id: None,
            template_expansion: None,
            template_expansion_id: None,
            template_expansion_map: Default::default(),
            generated_expansions: Default::default(),
            trial_expansions: Default::default(),
            placeholders: Default::default(),
            dictionary_symbol_set: Default::default(),
            system_map: Default::default(),
            unknown_type: None,
        }
    }

    /// Gets the qualified name of a symbol
    pub fn get_qualified_name(&self, symbol: &Symbol) -> String {
        Analysis::get_qualified_name_from_map(&self.parent_symbol_map, symbol).to_string()
    }

    /// The paths of the files included so far
    pub fn included_file_set(&self) -> BTreeSet<String> {
        self.include_context_map
            .keys()
            .map(|file| file.uri())
            .collect()
    }

    /// Gets the short name of a symbol
    /// When generating C++, we may need to keep the component prefix, because
    /// it is part of the symbol name
    pub fn get_short_name(
        &self,
        symbol: &Symbol,
        context: &Symbol,
        component_prefix: ComponentPrefix,
    ) -> QualifiedName {
        let name = Analysis::get_qualified_name_from_map(&self.parent_symbol_map, symbol);
        let mut prefix = self.get_enclosing_names(context);
        match (context, component_prefix) {
            (Symbol::Component(_), ComponentPrefix::Keep) => {}
            _ => prefix.push(context.name().data.clone()),
        }
        name.short_name(&prefix)
    }

    /// Gets the list of enclosing identifiers for a symbol
    pub fn get_enclosing_names(&self, symbol: &Symbol) -> Vec<String> {
        match self.parent_symbol_map.get(symbol) {
            Some(parent) => Analysis::get_qualified_name_from_map(&self.parent_symbol_map, parent)
                .to_ident_list()
                .into(),
            None => Vec::new(),
        }
    }

    /// Add a mapping to the type map
    pub fn assign_type(&mut self, node: fpp_core::Node, ty: Arc<Type>) {
        self.type_map.insert(node, ty);
    }

    /// Add a value to the value map
    pub fn assign_value(&mut self, node: fpp_core::Node, value: Value) {
        self.value_map.insert(node, value);
    }
}

/// Whether to keep or omit a component prefix when computing a short name
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ComponentPrefix {
    Keep,
    Omit,
}

/// The number of errors that `analysis`, one that goes on past its errors,
/// has reported outside the visit of a member: none, when every check that
/// reports goes through [`Analysis::member`], [`Analysis::or_leave_out`] or
/// [`Analysis::report_of_members`] (`docs/lsp-navigation.md`, "Errors
/// outside the rule"). Such an error leaves nothing out, and what depends on
/// its cause reports errors that follow from it. A function of the editor's
/// rule, not a method: the bindings of other languages mirror the methods of
/// [`Analysis`], and they never enter the rule.
pub fn errors_outside_the_rule(analysis: &Analysis) -> u64 {
    match analysis.goes_on {
        Some(_) => crate::errors::emitted_outside_the_rule() - analysis.members.outside_before,
        None => 0,
    }
}
