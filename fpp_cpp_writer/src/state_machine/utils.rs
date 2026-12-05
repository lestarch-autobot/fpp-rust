//! Utilities for writing C++ state machines
//! (`StateMachineCppWriter/StateMachineCppWriterUtils.scala`).

use crate::annotation_cpp_writer;
use crate::compute_cpp_files::file_names;
use crate::cpp_doc::{ClassMember, Function, Param, SvQualifier, Type};
use crate::cpp_writer_state::{CppWriterState, ident_from_qualified_name};
use crate::type_cpp_writer;
use crate::utils::wrap_in_if;
use fpp_analysis::semantics::state_machine::{
    GuardedTransition, Kind, StateMachine, StateMachineSymbol, StateMachineTypedElement,
    Transition, TypeOptionT,
};
use fpp_analysis::semantics::{Symbol, Type as FppType};
use fpp_ast::{DefStateMachine, TypeName};
use fpp_codegen::{Line, line, lines};
use std::sync::Arc;

/// The name of the enumerated constant of the initial transition.
pub const INITIAL_TRANSITION_NAME: &str = "__FPRIME_INITIAL_TRANSITION";

/// The name of the signal parameter of generated functions.
pub const SIGNAL_PARAM_NAME: &str = "signal";

/// The name of the value parameter of generated functions.
pub const VALUE_PARAM_NAME: &str = "value";

/// What the generators of one state machine share: the definition, its
/// analysis and the names derived from them.
pub struct Context<'s, 'a> {
    /// The writer state.
    pub s: &'s CppWriterState<'a>,
    /// The definition.
    pub def: &'s DefStateMachine,
    /// The symbol of the definition.
    pub symbol: Symbol,
    /// The state machine and its analysis.
    pub state_machine: StateMachine,
    /// The C++ name of the state machine.
    pub name: String,
    /// The name of the generated class.
    pub class_name: String,
    /// The base name of the generated files.
    pub file_name: String,
    /// The leaf states, sorted by C++ name.
    pub leaf_state_symbols: Vec<StateMachineSymbol>,
}

impl<'s, 'a> Context<'s, 'a> {
    /// The context of a state machine definition.
    pub fn new(s: &'s CppWriterState<'a>, def: &'s DefStateMachine) -> Context<'s, 'a> {
        let symbol = s.a.symbol_map[&def.node_id].clone();
        let state_machine = s.a.state_machine_map[&symbol].clone();
        let name = s.get_name(&symbol);
        let mut c = Context {
            s,
            def,
            class_name: format!("{name}StateMachineBase"),
            file_name: file_names::get_state_machine(&name, Kind::Internal),
            symbol,
            state_machine,
            name,
            leaf_state_symbols: Vec::new(),
        };
        let mut leaf_states: Vec<StateMachineSymbol> = StateMachine::get_leaf_states(def)
            .into_iter()
            .map(StateMachineSymbol::State)
            .collect();
        leaf_states.sort_by_cached_key(|state| c.write_sm_symbol_name(state));
        c.leaf_state_symbols = leaf_states;
        c
    }

    /// The parameter that carries the signal.
    pub fn signal_param(&self) -> Param {
        Param::new(Type::new("Signal"), SIGNAL_PARAM_NAME).with_comment("The signal")
    }

    /// The name of the function of an action.
    pub fn get_action_function_name(&self, sym: &StateMachineSymbol) -> String {
        format!("action_{}", sym.get_unqualified_name())
    }

    /// The name of the function of a guard.
    pub fn get_guard_function_name(&self, sym: &StateMachineSymbol) -> String {
        format!("guard_{}", sym.get_unqualified_name())
    }

    /// The name of the function that sends a signal.
    pub fn get_send_signal_function_name(&self, sym: &StateMachineSymbol) -> String {
        format!("sendSignal_{}", sym.get_unqualified_name())
    }

    /// The name of the function that enters a state or choice.
    pub fn get_enter_function_name(&self, sym: &StateMachineSymbol) -> String {
        format!("enter_{}", self.write_sm_symbol_name(sym))
    }

    /// The signals with their comments, sorted by C++ name.
    pub fn commented_signal_names(&self) -> Vec<(Vec<Line>, String)> {
        let mut pairs: Vec<(Vec<Line>, String)> = self
            .state_machine
            .signals
            .iter()
            .map(|sym| (pre_comment(sym), self.write_sm_symbol_name(sym)))
            .collect();
        pairs.sort_by(|a, b| a.1.cmp(&b.1));
        pairs
    }

    /// The parameters of a function with a signal and an optional value of
    /// the type named.
    pub fn get_params_with_type_name_opt(&self, type_name: Option<&TypeName>) -> Vec<Param> {
        self.get_params_with_type_opt(&self.type_of(type_name))
    }

    /// The parameters of a function with a signal and an optional value.
    pub fn get_params_with_type_opt(&self, type_opt: &TypeOptionT) -> Vec<Param> {
        let mut params = vec![self.signal_param()];
        params.extend(self.get_value_params_with_type_opt(type_opt));
        params
    }

    /// The parameters of a function with an optional value of the type named.
    pub fn get_value_params_with_type_name_opt(&self, type_name: Option<&TypeName>) -> Vec<Param> {
        self.get_value_params_with_type_opt(&self.type_of(type_name))
    }

    fn get_value_params_with_type_opt(&self, type_opt: &TypeOptionT) -> Vec<Param> {
        type_opt
            .iter()
            .map(|t| {
                Param::new(self.get_value_param_type(t), VALUE_PARAM_NAME).with_comment("The value")
            })
            .collect()
    }

    fn type_of(&self, type_name: Option<&TypeName>) -> TypeOptionT {
        type_name.map(|tn| self.s.a.type_map[&tn.node_id].clone())
    }

    /// The C++ type of a value parameter: by value for a primitive type, by
    /// constant reference otherwise. As in the reference, an alias of a
    /// primitive type is passed by constant reference.
    fn get_value_param_type(&self, t: &Arc<FppType>) -> Type {
        let type_name = type_cpp_writer::get_name(self.s, t);
        if t.is_primitive() {
            Type::new(type_name)
        } else {
            Type::new(format!("const {type_name}&"))
        }
    }

    /// A call of the function of an action.
    pub fn write_action_call(
        &self,
        signal_arg: &str,
        value_arg_opt: Option<&str>,
        sym: &StateMachineSymbol,
    ) -> Vec<Line> {
        let function_name = self.get_action_function_name(sym);
        let args =
            write_args_with_value_opt(signal_arg, value_arg_opt, value_type_name(sym).is_some());
        lines(&format!("this->{function_name}({args});"))
    }

    /// A call of the function that enters a state or choice.
    pub fn write_enter_call(
        &self,
        signal_arg: &str,
        value_arg_opt: Option<&str>,
        sym: &StateMachineSymbol,
    ) -> Vec<Line> {
        let function_name = self.get_enter_function_name(sym);
        let has_type = match sym {
            StateMachineSymbol::Choice(def) => self.choice_type(def).is_some(),
            _ => false,
        };
        let args = write_args_with_value_opt(signal_arg, value_arg_opt, has_type);
        lines(&format!("this->{function_name}({args});"))
    }

    /// The type of the value that a choice receives, if any.
    pub fn choice_type(&self, def: &Arc<fpp_ast::DefChoice>) -> TypeOptionT {
        let te = StateMachineTypedElement::Choice(def.clone());
        self.state_machine.sma.type_option_map[&te].clone()
    }

    /// A call of the function of a guard.
    pub fn write_guard_call(
        &self,
        signal_arg: &str,
        value_arg_opt: Option<&str>,
        sym: &StateMachineSymbol,
    ) -> String {
        let function_name = self.get_guard_function_name(sym);
        let args =
            write_args_with_value_opt(signal_arg, value_arg_opt, value_type_name(sym).is_some());
        format!("this->{function_name}({args})")
    }

    /// The code of a guarded transition on a signal.
    pub fn write_guarded_transition(
        &self,
        signal: &StateMachineSymbol,
        gt: &GuardedTransition,
    ) -> Vec<Line> {
        let signal_arg = self.write_signal_name(signal);
        let value_arg_opt = value_type_name(signal).map(|_| VALUE_PARAM_NAME);
        let transition_lines = self.write_transition(&signal_arg, value_arg_opt, &gt.transition);
        match &gt.guard_opt {
            Some(guard) => {
                let guard_call = self.write_guard_call(&signal_arg, value_arg_opt, guard);
                wrap_in_if(&guard_call, transition_lines)
            }
            None => transition_lines,
        }
    }

    /// The enumerated constant of a signal.
    pub fn write_signal_name(&self, signal: &StateMachineSymbol) -> String {
        format!("Signal::{}", self.write_sm_symbol_name(signal))
    }

    /// The C++ identifier of a state machine symbol.
    pub fn write_sm_symbol_name(&self, sym: &StateMachineSymbol) -> String {
        ident_from_qualified_name(&self.state_machine.sma.get_qualified_name(sym))
    }

    /// The enumerated constant of a state.
    pub fn write_state_name(&self, state: &StateMachineSymbol) -> String {
        format!("State::{}", self.write_sm_symbol_name(state))
    }

    /// The assignment that makes a state the current state.
    pub fn write_state_update(&self, sym: &StateMachineSymbol) -> Vec<Line> {
        let state_name = self.write_sm_symbol_name(sym);
        lines(&format!("this->m_state = State::{state_name};"))
    }

    /// The code of a transition: its actions, then the entry of its target.
    pub fn write_transition(
        &self,
        signal_arg: &str,
        value_arg_opt: Option<&str>,
        transition: &Transition,
    ) -> Vec<Line> {
        let action_lines: Vec<Line> = transition
            .get_actions()
            .iter()
            .flat_map(|action| self.write_action_call(signal_arg, value_arg_opt, action))
            .collect();
        let entry_lines = match transition.get_target_opt() {
            Some(target) => self.write_enter_call(signal_arg, value_arg_opt, target.get_symbol()),
            None => Vec::new(),
        };
        [
            Line::add_prefix_line(line("// Do the actions for the transition"), action_lines),
            Line::add_prefix_line(line("// Enter the target"), entry_lines),
        ]
        .concat()
    }
}

/// The arguments of a call: the signal, and the value if there is one and
/// the function called takes one.
fn write_args_with_value_opt(
    signal_arg: &str,
    value_arg_opt: Option<&str>,
    has_type: bool,
) -> String {
    match value_arg_opt {
        Some(value_arg) if has_type => format!("{signal_arg}, {value_arg}"),
        _ => signal_arg.to_string(),
    }
}

/// The type of the value that a signal, an action or a guard carries, if
/// it carries one. A state or a choice carries none.
pub fn value_type_name(sym: &StateMachineSymbol) -> Option<&TypeName> {
    match sym {
        StateMachineSymbol::Action(def) => def.type_name.as_ref(),
        StateMachineSymbol::Guard(def) => def.type_name.as_ref(),
        StateMachineSymbol::Signal(def) => def.type_name.as_ref(),
        StateMachineSymbol::Choice(_) | StateMachineSymbol::State(_) => None,
    }
}

/// The annotation of the definition of a symbol as a string, if there is one.
pub fn annotation(sym: &StateMachineSymbol) -> Option<String> {
    match sym {
        StateMachineSymbol::Action(def) => annotation_cpp_writer::as_string_opt(&**def),
        StateMachineSymbol::Guard(def) => annotation_cpp_writer::as_string_opt(&**def),
        StateMachineSymbol::Choice(def) => annotation_cpp_writer::as_string_opt(&**def),
        StateMachineSymbol::Signal(def) => annotation_cpp_writer::as_string_opt(&**def),
        StateMachineSymbol::State(def) => annotation_cpp_writer::as_string_opt(&**def),
    }
}

/// The annotation of the definition of a symbol as a doxygen comment.
pub fn pre_comment(sym: &StateMachineSymbol) -> Vec<Line> {
    match sym {
        StateMachineSymbol::Action(def) => annotation_cpp_writer::write_pre_comment(&**def),
        StateMachineSymbol::Guard(def) => annotation_cpp_writer::write_pre_comment(&**def),
        StateMachineSymbol::Choice(def) => annotation_cpp_writer::write_pre_comment(&**def),
        StateMachineSymbol::Signal(def) => annotation_cpp_writer::write_pre_comment(&**def),
        StateMachineSymbol::State(def) => annotation_cpp_writer::write_pre_comment(&**def),
    }
}

/// A member function of the generated class.
pub fn function_class_member(
    comment: Option<String>,
    name: String,
    params: Vec<Param>,
    ret_type: &str,
    body: Vec<Line>,
    sv_qualifier: SvQualifier,
    is_const: bool,
) -> ClassMember {
    ClassMember::Function(Function {
        comment,
        name,
        params,
        ret_type: Type::new(ret_type),
        body,
        sv_qualifier,
        is_const,
        cpp_file_name_base: None,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::test_support::{find_symbol, with_analysis};

    const MODEL: &str = r#"
type T = U32
struct S { x: U32 }
module M {
  state machine Sm {
    @ Signal b
    signal b: S
    signal a @< Signal a
    signal c: T
    action act
    guard g
    initial enter Z
    state Z {
      initial enter Y
      state Y { on a if g do { act } enter C }
      state X
    }
    choice C { if g enter A else enter Z.X }
    state A
  }
}
"#;

    /// Runs `f` with the context of the state machine `Sm` of the model.
    fn with_context(f: impl FnOnce(&Context)) {
        with_analysis(MODEL, |a| {
            let symbol = find_symbol(a, "Sm", |s| matches!(s, Symbol::StateMachine(_)));
            let Symbol::StateMachine(def) = &symbol else {
                unreachable!("find_symbol selected a state machine")
            };
            let s = CppWriterState::new(a);
            f(&Context::new(&s, def));
        });
    }

    fn signal(c: &Context, name: &str) -> StateMachineSymbol {
        let signals = &c.state_machine.signals;
        signals
            .iter()
            .find(|signal| c.write_sm_symbol_name(signal) == name)
            .expect("the machine has the signal")
            .clone()
    }

    #[test]
    fn names_derive_from_the_qualified_name() {
        with_context(|c| {
            assert_eq!(c.name, "Sm");
            assert_eq!(c.class_name, "SmStateMachineBase");
            assert_eq!(c.file_name, "SmStateMachineAc");
            assert_eq!(c.signal_param().name, SIGNAL_PARAM_NAME);
            assert_eq!(c.signal_param().t.hpp_type, "Signal");
        });
    }

    #[test]
    fn leaf_states_are_sorted_by_cpp_name() {
        with_context(|c| {
            let names: Vec<String> = c
                .leaf_state_symbols
                .iter()
                .map(|state| c.write_state_name(state))
                .collect();
            assert_eq!(names, ["State::A", "State::Z_X", "State::Z_Y"]);
            let enter = c.get_enter_function_name(&c.leaf_state_symbols[1]);
            assert_eq!(enter, "enter_Z_X");
        });
    }

    #[test]
    fn signals_are_sorted_by_name_and_keep_their_annotations() {
        with_context(|c| {
            let signals = c.commented_signal_names();
            let names: Vec<&str> = signals.iter().map(|(_, name)| name.as_str()).collect();
            assert_eq!(names, ["a", "b", "c"]);
            let comments: Vec<String> = signals
                .iter()
                .map(|(comment, _)| comment.iter().map(Line::to_string).collect())
                .collect();
            assert_eq!(comments, ["//! Signal a", "//! Signal b", ""]);
            assert_eq!(c.write_signal_name(&signal(c, "b")), "Signal::b");
            assert_eq!(
                c.get_send_signal_function_name(&signal(c, "b")),
                "sendSignal_b"
            );
        });
    }

    #[test]
    fn a_value_is_passed_by_value_only_if_its_type_is_primitive() {
        with_context(|c| {
            let type_of = |name: &str| {
                let StateMachineSymbol::Signal(def) = signal(c, name) else {
                    unreachable!("signal returns a signal")
                };
                let params = c.get_value_params_with_type_name_opt(def.type_name.as_ref());
                params
                    .into_iter()
                    .map(|p| format!("{} {}", p.t.hpp_type, p.name))
                    .collect::<Vec<_>>()
            };
            assert!(type_of("a").is_empty());
            assert_eq!(type_of("b"), ["const S& value"]);
            // An alias of a primitive type is not primitive
            assert_eq!(type_of("c"), ["const T& value"]);
        });
    }

    #[test]
    fn the_value_argument_is_passed_only_to_a_typed_function() {
        assert_eq!(write_args_with_value_opt("s", Some("v"), true), "s, v");
        assert_eq!(write_args_with_value_opt("s", Some("v"), false), "s");
        assert_eq!(write_args_with_value_opt("s", None, true), "s");
    }

    #[test]
    fn an_annotation_is_the_pre_annotation_then_the_post_annotation() {
        with_context(|c| {
            let StateMachineSymbol::Signal(b) = signal(c, "b") else {
                unreachable!("signal returns a signal")
            };
            let StateMachineSymbol::Signal(c_signal) = signal(c, "c") else {
                unreachable!("signal returns a signal")
            };
            assert_eq!(
                annotation_cpp_writer::as_string_opt(&*b).as_deref(),
                Some("Signal b")
            );
            assert_eq!(annotation_cpp_writer::as_string_opt(&*c_signal), None);
            assert!(annotation_cpp_writer::write_pre_comment(&*c_signal).is_empty());
        });
    }
}
