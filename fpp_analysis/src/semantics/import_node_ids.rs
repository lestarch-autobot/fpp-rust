//! The import specifiers that a port instance came through.
//!
//! The reference keeps them in a `List` and appends one per import
//! (`importNodeIds :+ importNode`, PortInstance.scala), which copies the
//! list: a chain of n interfaces that import each other holds n³/6 list
//! cells. Here the list is persistent, so that an imported port shares the
//! specifiers of the port it was imported from.

use std::ops::Deref;
use std::sync::{Arc, OnceLock};

use fpp_core::Node;

#[derive(Debug)]
struct Cell {
    node: Node,
    /// The specifiers before this one
    before: Option<Arc<Cell>>,
}

impl Drop for Cell {
    /// Drops the list without recursion, so that a long chain of imports
    /// does not exhaust the stack.
    fn drop(&mut self) {
        let mut next = self.before.take();
        while let Some(cell) = next {
            match Arc::try_unwrap(cell) {
                Ok(mut cell) => next = cell.before.take(),
                Err(_) => break,
            }
        }
    }
}

/// The node IDs of the import specifiers of a port instance, innermost
/// first. Dereferences to a slice of them.
#[derive(Debug, Default)]
pub struct ImportNodeIds {
    last: Option<Arc<Cell>>,
    len: usize,
    /// The specifiers in order, built when a slice of them is asked for
    slice: OnceLock<Box<[Node]>>,
}

impl Clone for ImportNodeIds {
    fn clone(&self) -> ImportNodeIds {
        ImportNodeIds {
            last: self.last.clone(),
            len: self.len,
            slice: OnceLock::new(),
        }
    }
}

impl ImportNodeIds {
    /// No import specifiers: the port instance is where it was specified
    pub fn new() -> ImportNodeIds {
        ImportNodeIds::default()
    }

    /// Appends an import specifier. Shares the specifiers before it with the
    /// list this one was cloned from.
    pub fn push(&mut self, node: Node) {
        self.last = Some(Arc::new(Cell {
            node,
            before: self.last.take(),
        }));
        self.len += 1;
        self.slice = OnceLock::new();
    }

    /// The specifiers in order, innermost first, without keeping them
    pub fn to_vec(&self) -> Vec<Node> {
        let mut nodes = Vec::with_capacity(self.len);
        let mut next = &self.last;
        while let Some(cell) = next {
            nodes.push(cell.node);
            next = &cell.before;
        }
        nodes.reverse();
        nodes
    }
}

impl Deref for ImportNodeIds {
    type Target = [Node];

    fn deref(&self) -> &[Node] {
        self.slice.get_or_init(|| self.to_vec().into_boxed_slice())
    }
}
