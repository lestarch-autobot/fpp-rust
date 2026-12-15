use fpp_ast::{DefState, Ident, SpecInitialTransition, SpecStateEntry, SpecStateExit, StateMember};
use fpp_core::ReferenceCrash;

/// A state of an FPP state machine
///
/// The reference checks nowhere that a state has at most one entry
/// specifier, one exit specifier and one initial transition: its generator
/// ends with an exception where it asks for the one (State.scala,
/// `listToOpt`). The functions here that ask for the one return that
/// exception as a value.
pub struct State;

fn list_to_opt<T>(mut list: Vec<T>, item_kind: &str) -> Result<Option<T>, ReferenceCrash> {
    match list.len() {
        0 => Ok(None),
        1 => Ok(Some(list.remove(0))),
        // The reference checks neither: a second specifier is found by the
        // generator that asks for the one (State.scala, `listToOpt`)
        _ => Err(ReferenceCrash(format!(
            "internal error: state should have at most one {item_kind}"
        ))),
    }
}

impl State {
    pub fn get_substates(state: &DefState) -> Vec<&DefState> {
        state
            .members
            .iter()
            .filter_map(|m| match m {
                StateMember::DefState(node) => Some(node),
                _ => None,
            })
            .collect()
    }

    pub fn get_entry_specifier_opt(
        state: &DefState,
    ) -> Result<Option<&SpecStateEntry>, ReferenceCrash> {
        let specifiers: Vec<&SpecStateEntry> = state
            .members
            .iter()
            .filter_map(|m| match m {
                StateMember::SpecStateEntry(node) => Some(node),
                _ => None,
            })
            .collect();
        list_to_opt(specifiers, "entry specifier")
    }

    pub fn get_entry_actions(state: &DefState) -> Result<&[Ident], ReferenceCrash> {
        Ok(match Self::get_entry_specifier_opt(state)? {
            Some(spec) => &spec.actions.actions,
            None => &[],
        })
    }

    pub fn get_exit_specifier_opt(
        state: &DefState,
    ) -> Result<Option<&SpecStateExit>, ReferenceCrash> {
        let specifiers: Vec<&SpecStateExit> = state
            .members
            .iter()
            .filter_map(|m| match m {
                StateMember::SpecStateExit(node) => Some(node),
                _ => None,
            })
            .collect();
        list_to_opt(specifiers, "exit specifier")
    }

    pub fn get_initial_specifier(
        state: &DefState,
    ) -> Result<Option<&SpecInitialTransition>, ReferenceCrash> {
        let specifiers: Vec<&SpecInitialTransition> = state
            .members
            .iter()
            .filter_map(|m| match m {
                StateMember::SpecInitialTransition(node) => Some(node),
                _ => None,
            })
            .collect();
        list_to_opt(specifiers, "initial transition")
    }

    pub fn get_exit_actions(state: &DefState) -> Result<&[Ident], ReferenceCrash> {
        Ok(match Self::get_exit_specifier_opt(state)? {
            Some(spec) => &spec.actions.actions,
            None => &[],
        })
    }
}
