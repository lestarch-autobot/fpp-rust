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
        // One depth-first search with on-path markers visits each choice and
        // each arc once. It finds the choices that reach a cycle and one
        // cycle for each arc that returns to the path.
        let search = Search::run(sma, &nodes);
        // The reference searches from each choice in turn and stops at the
        // first search that finds a cycle. A search from a choice that
        // reaches no cycle leaves nothing behind (each starts with an empty
        // path), so only the path of that first search is reconstructed:
        // its error is the one the compiler tools print.
        let first = nodes.iter().find_map(|node| match &node.soc {
            StateOrChoice::Choice(c) if search.reaches_cycle.contains(c) => Some(c.clone()),
            _ => None,
        });
        if let Some(first) = first {
            let mut reported_cycles: Vec<HashSet<StateMachineSymbol>> = Vec::new();
            let cycle = Search::first_cycle(sma, &first);
            cycle.error().emit();
            reported_cycles.push(cycle.choices());
            // The other cycles, each once, for the editor
            for cycle in search.cycles {
                let choices = cycle.choices();
                if !reported_cycles.contains(&choices) {
                    cycle.error().emit();
                    reported_cycles.push(choices);
                }
            }
            // A cycle is *blocking*: the typed-element pass walks the choice
            // graph assuming it is acyclic and would otherwise recurse forever,
            // so mark it so the gate stops there.
            sma.blocking_error = true;
        }
        ControlFlow::Continue(())
    }
}

/// The result of the depth-first search of the choice graph
struct Search {
    /// The choices from which a cycle of choices can be reached
    reaches_cycle: HashSet<StateMachineSymbol>,
    /// A cycle for each arc that enters a choice on the path of the search
    cycles: Vec<Cycle>,
}

impl Search {
    /// The arcs of a choice that enter a choice, with the choice entered
    fn arcs(
        sma: &StateMachineAnalysis,
        c: &StateMachineSymbol,
    ) -> Vec<(TgArc, StateMachineSymbol)> {
        let node = TgNode {
            soc: StateOrChoice::Choice(c.clone()),
        };
        let mut arcs: Vec<(TgArc, StateMachineSymbol)> = sma
            .transition_graph
            .arcs(&node)
            .into_iter()
            .filter_map(|a| match &a.get_end_node().soc {
                StateOrChoice::Choice(c1) => {
                    let c1 = c1.clone();
                    Some((a, c1))
                }
                _ => None,
            })
            .collect();
        // The search takes the arcs from the end of the list
        arcs.reverse();
        arcs
    }

    fn run(sma: &StateMachineAnalysis, nodes: &[TgNode]) -> Search {
        let mut on_path: HashSet<StateMachineSymbol> = HashSet::default();
        let mut finished: HashSet<StateMachineSymbol> = HashSet::default();
        let mut reaches_cycle: HashSet<StateMachineSymbol> = HashSet::default();
        let mut cycles: Vec<Cycle> = Vec::new();
        for node in nodes {
            let StateOrChoice::Choice(start) = &node.soc else {
                continue;
            };
            if finished.contains(start) {
                continue;
            }
            // The choices on the path, each with its arcs that the search
            // has not followed yet, and the arcs that the path took
            on_path.insert(start.clone());
            let mut stack = vec![(start.clone(), Self::arcs(sma, start))];
            let mut path: Vec<TgArc> = Vec::new();
            while let Some((c, pending)) = stack.last_mut() {
                match pending.pop() {
                    Some((a, c1)) if on_path.contains(&c1) => {
                        reaches_cycle.insert(c.clone());
                        let mut path_list = path.clone();
                        path_list.push(a);
                        cycles.push(Cycle {
                            choice: c1,
                            path_list,
                        });
                    }
                    Some((_, c1)) if finished.contains(&c1) => {
                        if reaches_cycle.contains(&c1) {
                            reaches_cycle.insert(c.clone());
                        }
                    }
                    Some((a, c1)) => {
                        on_path.insert(c1.clone());
                        let pending = Self::arcs(sma, &c1);
                        stack.push((c1, pending));
                        path.push(a);
                    }
                    None => {
                        let c = c.clone();
                        stack.pop();
                        path.pop();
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
        Search {
            reaches_cycle,
            cycles,
        }
    }
}

impl Search {
    /// The cycle that the search of the reference finds from `start`, a
    /// choice that reaches a cycle.
    ///
    /// The reference does not mark the choices it has finished, and its
    /// error lists every arc it followed, the arcs of finished branches
    /// included and as often as it followed them. So this walk is as long
    /// as the message it produces, and no longer. It keeps its own stack:
    /// the length of a path is bounded by the model, not by the call stack.
    fn first_cycle(sma: &StateMachineAnalysis, start: &StateMachineSymbol) -> Cycle {
        let mut on_path: HashSet<StateMachineSymbol> = HashSet::default();
        on_path.insert(start.clone());
        let mut stack = vec![(start.clone(), Self::arcs(sma, start))];
        let mut path_list: Vec<TgArc> = Vec::new();
        loop {
            let (_, pending) = stack
                .last_mut()
                .expect("a choice that reaches a cycle has a path that returns to itself");
            match pending.pop() {
                Some((a, choice)) => {
                    path_list.push(a);
                    if on_path.contains(&choice) {
                        return Cycle { choice, path_list };
                    }
                    on_path.insert(choice.clone());
                    let pending = Self::arcs(sma, &choice);
                    stack.push((choice, pending));
                }
                None => {
                    if let Some((c, _)) = stack.pop() {
                        on_path.remove(&c);
                    }
                }
            }
        }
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
    /// The choices on the cycle itself, without those that lead to it and
    /// those of finished branches. Parallel arcs between the same choices
    /// form the same cycle.
    fn choices(&self) -> HashSet<StateMachineSymbol> {
        let mut choices = HashSet::default();
        // Follow the cycle backwards from the choice it returns to. No arc of a
        // finished branch ends at a choice on the path, since that arc would
        // have closed a cycle there.
        let mut end = self.choice.clone();
        for a in self.path_list.iter().rev() {
            if a.get_end_node().soc.get_symbol() != &end {
                continue;
            }
            choices.insert(end.clone());
            let start = a.get_start_node().soc.get_symbol().clone();
            if start == self.choice {
                break;
            }
            end = start;
        }
        choices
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
