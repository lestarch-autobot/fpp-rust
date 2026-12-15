//! The functions that enter the states and choices of a state machine
//! (`StateMachineCppWriter/StateMachineEntryFns.scala`, with the traversal
//! of `StateMachineCppVisitor.scala`).

use super::RESOLVED;
use super::utils::{Context, SIGNAL_PARAM_NAME, VALUE_PARAM_NAME, function_class_member};
use crate::cpp_doc::{ClassMember, SvQualifier};
use crate::utils::wrap_in_if_else;
use fpp_analysis::semantics::state_machine::{State, StateMachineSymbol};
use fpp_ast::{AstNode, DefChoice, DefState, StateMachineMember, StateMember, TransitionExpr};
use fpp_codegen::{Line, line};
use std::sync::Arc;

/// The entry functions. The reference lists the members of the state machine
/// last to first, and within a state the state itself, then its members in
/// source order.
pub fn write(c: &Context) -> Vec<ClassMember> {
    let members = c.def.members.as_deref().unwrap_or_default();
    members
        .iter()
        .rev()
        .flat_map(|member| match member {
            StateMachineMember::DefChoice(def) => vec![choice_enter_fn(c, def)],
            StateMachineMember::DefState(def) => state_enter_fns(c, def),
            _ => Vec::new(),
        })
        .collect()
}

fn state_enter_fns(c: &Context, def: &DefState) -> Vec<ClassMember> {
    let initial_or_update =
        match State::get_initial_specifier(def).unwrap_or_else(|crash| crash.raise()) {
            Some(specifier) if !State::get_substates(def).is_empty() => {
                initial_transition(c, &specifier.transition)
            }
            _ => {
                let state_sym = StateMachineSymbol::State(Arc::new(def.clone()));
                Line::add_prefix_line(
                    line("// Update the state"),
                    c.write_state_update(&state_sym),
                )
            }
        };
    let mut members = vec![state_enter_fn(c, def, initial_or_update)];
    for member in def.members.iter() {
        match member {
            StateMember::DefChoice(def) => members.push(choice_enter_fn(c, def)),
            StateMember::DefState(def) => members.extend(state_enter_fns(c, def)),
            _ => {}
        }
    }
    members
}

/// The code of the initial transition of a state with substates.
fn initial_transition(c: &Context, transition: &TransitionExpr) -> Vec<Line> {
    let sma = &c.state_machine.sma;
    let actions = transition.actions.iter().flat_map(|e| &e.actions);
    let action_lines: Vec<Line> = actions
        .flat_map(|action| {
            c.write_action_call(
                SIGNAL_PARAM_NAME,
                None,
                &sma.get_action_symbol(action).expect(RESOLVED),
            )
        })
        .collect();
    let target_symbol = &sma.use_def_map[&transition.target.id()];
    let enter_lines = c.write_enter_call(SIGNAL_PARAM_NAME, None, target_symbol);
    [
        Line::add_prefix_line(
            line("// Do the actions for the initial transition"),
            action_lines,
        ),
        Line::add_prefix_line(
            line("// Enter the target of the initial transition"),
            enter_lines,
        ),
    ]
    .concat()
}

fn state_enter_fn(c: &Context, def: &DefState, initial_or_update: Vec<Line>) -> ClassMember {
    let sma = &c.state_machine.sma;
    let state_sym = StateMachineSymbol::State(Arc::new(def.clone()));
    let state_name = c.write_sm_symbol_name(&state_sym);
    let entry_action_lines: Vec<Line> = State::get_entry_actions(def)
        .unwrap_or_else(|crash| crash.raise())
        .iter()
        .flat_map(|action| {
            c.write_action_call(
                SIGNAL_PARAM_NAME,
                None,
                &sma.get_action_symbol(action).expect(RESOLVED),
            )
        })
        .collect();
    function_class_member(
        Some(format!("Enter state {state_name}")),
        c.get_enter_function_name(&state_sym),
        vec![c.signal_param()],
        "void",
        [
            Line::add_prefix_line(line("// Do the entry actions"), entry_action_lines),
            initial_or_update,
        ]
        .concat(),
        SvQualifier::NonSv,
        false,
    )
}

fn choice_enter_fn(c: &Context, def: &DefChoice) -> ClassMember {
    let sma = &c.state_machine.sma;
    let def_arc = Arc::new(def.clone());
    let type_opt = c.choice_type(&def_arc);
    let choice_sym = StateMachineSymbol::Choice(def_arc);
    let choice_name = c.write_sm_symbol_name(&choice_sym);
    let value_arg_opt = type_opt.as_ref().map(|_| VALUE_PARAM_NAME);
    let guard_sym = sma.get_guard_symbol(&def.guard).expect(RESOLVED);
    let write_choice_transition = |e: &TransitionExpr| {
        let transition = &sma.flattened_choice_transition_map[&e.node_id];
        c.write_transition(SIGNAL_PARAM_NAME, value_arg_opt, transition)
    };
    function_class_member(
        Some(format!("Enter choice {choice_name}")),
        c.get_enter_function_name(&choice_sym),
        c.get_params_with_type_opt(&type_opt),
        "void",
        wrap_in_if_else(
            &c.write_guard_call(SIGNAL_PARAM_NAME, value_arg_opt, &guard_sym),
            write_choice_transition(&def.if_transition),
            write_choice_transition(&def.else_transition),
        ),
        SvQualifier::NonSv,
        false,
    )
}
