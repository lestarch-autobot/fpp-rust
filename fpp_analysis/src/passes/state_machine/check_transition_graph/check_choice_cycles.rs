use crate::analyzers::state_machine::SmResult;
use crate::errors::SemanticError;
use crate::semantics::SymbolInterface;
use crate::semantics::state_machine::transition_graph::{Arc as TgArc, Node as TgNode};
use crate::semantics::state_machine::{StateMachineAnalysis, StateMachineSymbol, StateOrChoice};
use rustc_hash::FxHashSet as HashSet;
use std::ops::ControlFlow;

/// Checks for choice cycles
pub struct CheckChoiceCycles;

impl CheckChoiceCycles {
    pub fn state_machine_analysis(sma: &mut StateMachineAnalysis) -> SmResult {
        let nodes: Vec<TgNode> = sma.transition_graph.nodes();
        let mut reported_cycles: Vec<HashSet<TgArc>> = Vec::new();
        // The search of the reference takes every path through the choices,
        // which are 2^n in a chain of n choices whose two branches enter the
        // next one. A search that starts at a choice from which no cycle can
        // be reached finds nothing and leaves nothing behind (each search
        // starts with an empty path), so only the others are run.
        let reaches_cycle = Self::choices_that_reach_a_cycle(sma, &nodes);
        for node in nodes {
            if let StateOrChoice::Choice(c) = node.soc {
                if !reaches_cycle.contains(&c) {
                    continue;
                }
                // Each search starts with an empty path
                if let Err(cycle) = Self::visit(sma, State::default(), c) {
                    // The search reaches a cycle again from every other choice
                    // on it, so emit each cycle once and keep scanning the
                    // remaining choices for other cycles. A cycle is
                    // *blocking*: the typed-element pass walks the choice graph
                    // assuming it is acyclic and would otherwise recurse
                    // forever, so mark it so the gate stops there.
                    let arcs = cycle.arcs();
                    if !reported_cycles.contains(&arcs) {
                        cycle.error().emit();
                        reported_cycles.push(arcs);
                    }
                    sma.blocking_error = true;
                }
            }
        }
        ControlFlow::Continue(())
    }
}

impl CheckChoiceCycles {
    /// The choices from which a cycle of choices can be reached, by a
    /// depth-first search that visits each choice and each arc once
    fn choices_that_reach_a_cycle(
        sma: &StateMachineAnalysis,
        nodes: &[TgNode],
    ) -> HashSet<StateMachineSymbol> {
        /// The choices that the arcs of a choice enter
        fn successors(
            sma: &StateMachineAnalysis,
            c: &StateMachineSymbol,
        ) -> Vec<StateMachineSymbol> {
            let node = TgNode {
                soc: StateOrChoice::Choice(c.clone()),
            };
            let arcs = sma.transition_graph.arcs(&node);
            arcs.iter()
                .filter_map(|a| match &a.get_end_node().soc {
                    StateOrChoice::Choice(c1) => Some(c1.clone()),
                    _ => None,
                })
                .collect()
        }
        let mut on_path: HashSet<StateMachineSymbol> = HashSet::default();
        let mut finished: HashSet<StateMachineSymbol> = HashSet::default();
        let mut reaches_cycle: HashSet<StateMachineSymbol> = HashSet::default();
        for node in nodes {
            let StateOrChoice::Choice(start) = &node.soc else {
                continue;
            };
            if finished.contains(start) {
                continue;
            }
            // The choices on the path, each with the choices it enters that
            // the search has not followed yet
            on_path.insert(start.clone());
            let mut stack = vec![(start.clone(), successors(sma, start))];
            while let Some((c, pending)) = stack.last_mut() {
                match pending.pop() {
                    Some(c1) if on_path.contains(&c1) || reaches_cycle.contains(&c1) => {
                        reaches_cycle.insert(c.clone());
                    }
                    Some(c1) if finished.contains(&c1) => (),
                    Some(c1) => {
                        on_path.insert(c1.clone());
                        let pending = successors(sma, &c1);
                        stack.push((c1, pending));
                    }
                    None => {
                        let (c, _) = stack.pop().expect("the stack has a last element");
                        on_path.remove(&c);
                        let reaches = reaches_cycle.contains(&c);
                        finished.insert(c);
                        if let (true, Some((parent, _))) = (reaches, stack.last()) {
                            reaches_cycle.insert(parent.clone());
                        }
                    }
                }
            }
        }
        reaches_cycle
    }
}

/// The state of a search for a choice cycle
#[derive(Clone, Default)]
struct State {
    path_set: HashSet<StateMachineSymbol>,
    /// The arcs the search took, earliest first: the reverse of the
    /// `pathList` of the reference, so that an arc is added in constant time
    path_list: Vec<TgArc>,
}

impl CheckChoiceCycles {
    fn visit(sma: &StateMachineAnalysis, s: State, c: StateMachineSymbol) -> Result<State, Cycle> {
        if s.path_set.contains(&c) {
            return Err(Cycle {
                choice: c,
                path_list: s.path_list,
            });
        }
        let mut s1 = s;
        s1.path_set.insert(c.clone());
        let soc = StateOrChoice::Choice(c.clone());
        let node = TgNode { soc };
        let arcs: Vec<TgArc> = sma.transition_graph.arcs(&node);
        let mut s = s1;
        for a in arcs {
            if let StateOrChoice::Choice(c1) = &a.get_end_node().soc {
                let c1 = c1.clone();
                let mut s2 = s;
                s2.path_list.push(a);
                s = Self::visit(sma, s2, c1)?;
            }
        }
        s.path_set.remove(&c);
        Ok(s)
    }
}

/// A choice cycle found by the search: the arcs the search took from the start
/// choice, ending with the arc that returns to a choice already on the path
struct Cycle {
    /// The choice that the path returns to
    choice: StateMachineSymbol,
    /// The arcs the search took, earliest first. The list also holds the arcs of
    /// the branches that the search finished before it found the cycle.
    path_list: Vec<TgArc>,
}

impl Cycle {
    /// The arcs that form the cycle itself, without the arcs that lead to it
    /// and the arcs of finished branches
    fn arcs(&self) -> HashSet<TgArc> {
        let mut arcs = HashSet::default();
        // Follow the cycle backwards from the choice it returns to. No arc of a
        // finished branch ends at a choice on the path, since that arc would
        // have closed a cycle there.
        let mut end = self.choice.clone();
        for a in self.path_list.iter().rev() {
            if a.get_end_node().soc.get_symbol() != &end {
                continue;
            }
            arcs.insert(a.clone());
            let start = a.get_start_node().soc.get_symbol().clone();
            if start == self.choice {
                break;
            }
            end = start;
        }
        arcs
    }

    /// The error that reports the cycle
    fn error(&self) -> SemanticError {
        let path = self
            .path_list
            .iter()
            .map(|a| {
                let end_name = a.get_end_node().soc.get_name();
                (a.get_loc(), a.show_kind().to_string(), end_name)
            })
            .collect();
        SemanticError::ChoiceCycle {
            loc: self.choice.get_loc(),
            path,
        }
    }
}
