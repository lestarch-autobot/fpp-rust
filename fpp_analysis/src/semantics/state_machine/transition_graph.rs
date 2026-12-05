use crate::semantics::SymbolInterface;
use crate::semantics::state_machine::{
    StateMachineSymbol, StateMachineTypedElement, StateOrChoice,
};
use fpp_core::{Span, Spanned};
use indexmap::{IndexMap, IndexSet};
use rustc_hash::FxHashMap as HashMap;

/// A node in a transition graph
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct Node {
    pub soc: StateOrChoice,
}

/// An arc in a transition graph
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub enum Arc {
    Initial {
        start_state: StateMachineSymbol,
        a_node: std::sync::Arc<fpp_ast::SpecInitialTransition>,
        end_node: Node,
    },
    State {
        start_state: StateMachineSymbol,
        a_node: std::sync::Arc<fpp_ast::SpecStateTransition>,
        end_node: Node,
    },
    Choice {
        start_choice: StateMachineSymbol,
        a_node: std::sync::Arc<fpp_ast::TransitionExpr>,
        end_node: Node,
    },
}

impl Arc {
    pub fn get_start_node(&self) -> Node {
        match self {
            Arc::Initial { start_state, .. } => Node {
                soc: StateOrChoice::State(start_state.clone()),
            },
            Arc::State { start_state, .. } => Node {
                soc: StateOrChoice::State(start_state.clone()),
            },
            Arc::Choice { start_choice, .. } => Node {
                soc: StateOrChoice::Choice(start_choice.clone()),
            },
        }
    }

    pub fn get_end_node(&self) -> &Node {
        match self {
            Arc::Initial { end_node, .. } => end_node,
            Arc::State { end_node, .. } => end_node,
            Arc::Choice { end_node, .. } => end_node,
        }
    }

    pub fn get_typed_element(&self) -> StateMachineTypedElement {
        match self {
            Arc::Initial { a_node, .. } => {
                StateMachineTypedElement::InitialTransition(a_node.clone())
            }
            Arc::State { a_node, .. } => StateMachineTypedElement::StateTransition(a_node.clone()),
            Arc::Choice { start_choice, .. } => match start_choice {
                StateMachineSymbol::Choice(node) => StateMachineTypedElement::Choice(node.clone()),
                _ => panic!("expected choice symbol"),
            },
        }
    }

    pub fn show_kind(&self) -> &'static str {
        match self {
            Arc::Initial { .. } => "initial transition",
            Arc::State { .. } => "state transition",
            Arc::Choice { .. } => "choice transition",
        }
    }

    /// Gets the location of the transition that the arc represents
    pub(crate) fn get_loc(&self) -> Span {
        match self {
            Arc::Initial { a_node, .. } => a_node.span(),
            Arc::State { a_node, .. } => a_node.span(),
            Arc::Choice { a_node, .. } => a_node.span(),
        }
    }

    pub fn show_transition(&self) -> String {
        let span = self.get_loc();
        let end_name = self.get_end_node().soc.get_name();
        let start = span.start();
        format!(
            "{} at {}:{}.{} to {}",
            self.show_kind(),
            span.file(),
            start.line() + 1,
            start.column() + 1,
            end_name
        )
    }
}

/// A map from nodes to their sets of arcs
///
/// The nodes and the arcs of each node are kept in the order they were
/// added. The reference keeps a Scala `Map[Node, Set[Arc]]`: iterate with
/// [`TransitionGraph::nodes`] and [`TransitionGraph::arcs`] wherever the
/// order reaches a diagnostic.
pub type ArcMap = IndexMap<Node, IndexSet<Arc>>;

/// An FPP transition graph
#[derive(Debug, Clone, Default)]
pub struct TransitionGraph {
    pub initial_node: Option<Node>,
    pub arc_map: ArcMap,
    /// The hash code in the reference of each symbol of the graph, by the
    /// node of its definition. The hash of a state covers its whole
    /// definition, so it is computed once rather than for every arc.
    symbol_hashes: HashMap<fpp_core::Node, i32>,
}

impl Node {
    /// The hash code of the node in the reference
    pub fn scala_hash(&self) -> i32 {
        self.hash_with(&StateMachineSymbol::scala_hash)
    }

    /// The hash code of the node, given the hash codes of symbols
    fn hash_with(&self, symbol_hash: &impl Fn(&StateMachineSymbol) -> i32) -> i32 {
        use fpp_scala::hash::product_hash;
        let soc = match &self.soc {
            StateOrChoice::State(symbol) => product_hash("State", &[symbol_hash(symbol)]),
            StateOrChoice::Choice(symbol) => product_hash("Choice", &[symbol_hash(symbol)]),
        };
        product_hash("Node", &[soc])
    }
}

impl Arc {
    /// The hash code of the arc in the reference
    pub fn scala_hash(&self) -> i32 {
        self.hash_with(&StateMachineSymbol::scala_hash)
    }

    /// The hash code of the arc, given the hash codes of symbols
    fn hash_with(&self, symbol_hash: &impl Fn(&StateMachineSymbol) -> i32) -> i32 {
        use fpp_ast::scala_hash::{annotated_node, node};
        use fpp_scala::hash::product_hash;
        let (name, start, transition, end_node) = match self {
            Arc::Initial {
                start_state,
                a_node,
                end_node,
            } => ("Initial", start_state, annotated_node(&**a_node), end_node),
            Arc::State {
                start_state,
                a_node,
                end_node,
            } => ("State", start_state, annotated_node(&**a_node), end_node),
            Arc::Choice {
                start_choice,
                a_node,
                end_node,
            } => ("Choice", start_choice, node(&**a_node), end_node),
        };
        product_hash(
            name,
            &[
                symbol_hash(start),
                transition,
                end_node.hash_with(symbol_hash),
            ],
        )
    }
}

impl TransitionGraph {
    /// The nodes of the graph in the order in which the reference iterates
    /// the keys of its arc map, a Scala `Map`
    pub fn nodes(&self) -> Vec<Node> {
        let nodes = self.arc_map.keys().cloned().collect();
        fpp_scala::collections::collection_order(nodes, |n| n.hash_with(&|s| self.symbol_hash(s)))
    }

    /// The arcs of `node` in the order in which the reference iterates
    /// them, a Scala `Set[Arc]`
    pub fn arcs(&self, node: &Node) -> Vec<Arc> {
        let arcs = self.arc_map.get(node).into_iter().flatten().cloned();
        fpp_scala::collections::collection_order(arcs.collect(), |a| {
            a.hash_with(&|s| self.symbol_hash(s))
        })
    }

    /// The hash code of `symbol` in the reference
    fn symbol_hash(&self, symbol: &StateMachineSymbol) -> i32 {
        match self.symbol_hashes.get(&symbol.node()) {
            Some(hash) => *hash,
            None => symbol.scala_hash(),
        }
    }

    /// Records the hash code of the symbol of `node`
    fn record_hash(&mut self, node: &Node) {
        let symbol = node.soc.get_symbol();
        self.symbol_hashes
            .entry(symbol.node())
            .or_insert_with(|| symbol.scala_hash());
    }
}

impl TransitionGraph {
    /// Adds a node to this graph
    pub fn insert_node(&mut self, node: Node) {
        self.record_hash(&node);
        self.arc_map.entry(node).or_default();
    }

    /// Adds an arc to this graph
    pub fn insert_arc(&mut self, arc: Arc) {
        let start_node = arc.get_start_node();
        self.record_hash(&start_node);
        self.record_hash(arc.get_end_node());
        self.arc_map.entry(start_node).or_default().insert(arc);
    }

    /// Adds a reverse arc to this graph
    pub fn insert_reverse_arc(&mut self, arc: Arc) {
        let end_node = arc.get_end_node().clone();
        self.record_hash(&arc.get_start_node());
        self.record_hash(&end_node);
        self.arc_map.entry(end_node).or_default().insert(arc);
    }

    /// A copy of this graph with `node` added. The analysis builds a graph
    /// in place ([`TransitionGraph::insert_node`]); the copying operations
    /// are for the consumers that hold a finished graph.
    pub fn add_node(&self, node: Node) -> TransitionGraph {
        let mut result = self.clone();
        result.insert_node(node);
        result
    }

    /// A copy of this graph with `arc` added
    pub fn add_arc(&self, arc: Arc) -> TransitionGraph {
        let mut result = self.clone();
        result.insert_arc(arc);
        result
    }

    /// A copy of this graph with the reverse of `arc` added
    pub fn add_reverse_arc(&self, arc: Arc) -> TransitionGraph {
        let mut result = self.clone();
        result.insert_reverse_arc(arc);
        result
    }

    /// Gets the reverse of this transition graph
    pub fn get_reverse_graph(&self) -> TransitionGraph {
        let mut tg = TransitionGraph {
            initial_node: self.initial_node.clone(),
            arc_map: ArcMap::default(),
            symbol_hashes: self.symbol_hashes.clone(),
        };
        if let Some(node) = &self.initial_node {
            tg.arc_map.insert(node.clone(), IndexSet::new());
        }
        // The reference folds over `arcMap.values`, then over each set
        for node in self.nodes() {
            for a in self.arcs(&node) {
                tg.insert_reverse_arc(a);
            }
        }
        tg
    }
}
