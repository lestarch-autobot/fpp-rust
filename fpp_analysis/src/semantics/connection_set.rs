//! The connections at one port of a topology, in order.
//!
//! The reference holds a `Set[Connection]` per port and sorts it where the
//! order matters. Nearly every port has one or two connections, and a
//! topology holds its own set for every port of the topologies it imports,
//! so a few connections are held in a sorted list and many in a tree.

use super::Connection;
use std::collections::BTreeSet;

/// The number of connections held in a list
const SMALL: usize = 8;

/// A set of connections, iterated in order
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ConnectionSet {
    /// One connection, the usual case: no list is allocated. The field is
    /// named so that the bindings generated from the public types keep
    /// `Connection` as a type of its own (a struct that is the one unnamed
    /// field of a variant becomes that variant there).
    One {
        /// The connection
        connection: Connection,
    },
    /// At most `SMALL` connections, sorted
    Small(Vec<Connection>),
    /// More connections
    Large(BTreeSet<Connection>),
}

impl Default for ConnectionSet {
    fn default() -> ConnectionSet {
        ConnectionSet::Small(Vec::new())
    }
}

impl ConnectionSet {
    /// Adds a connection, unless the set holds it
    pub fn insert(&mut self, connection: Connection) {
        match self {
            ConnectionSet::One { connection: first } => {
                if *first != connection {
                    let mut list = vec![first.clone(), connection];
                    list.sort();
                    *self = ConnectionSet::Small(list);
                }
            }
            ConnectionSet::Small(list) if list.is_empty() => {
                *self = ConnectionSet::One { connection };
            }
            ConnectionSet::Small(list) => {
                if let Err(at) = list.binary_search(&connection) {
                    if list.len() < SMALL {
                        list.insert(at, connection);
                    } else {
                        let mut set: BTreeSet<Connection> =
                            std::mem::take(list).into_iter().collect();
                        set.insert(connection);
                        *self = ConnectionSet::Large(set);
                    }
                }
            }
            ConnectionSet::Large(set) => {
                set.insert(connection);
            }
        }
    }

    /// The number of connections
    pub fn len(&self) -> usize {
        match self {
            ConnectionSet::One { connection: _ } => 1,
            ConnectionSet::Small(list) => list.len(),
            ConnectionSet::Large(set) => set.len(),
        }
    }

    /// Whether the set holds no connection
    pub fn is_empty(&self) -> bool {
        self.len() == 0
    }

    /// The connections, in order
    pub fn iter(&self) -> Box<dyn Iterator<Item = &Connection> + '_> {
        match self {
            ConnectionSet::One { connection } => Box::new(std::iter::once(connection)),
            ConnectionSet::Small(list) => Box::new(list.iter()),
            ConnectionSet::Large(set) => Box::new(set.iter()),
        }
    }
}

impl<'a> IntoIterator for &'a ConnectionSet {
    type Item = &'a Connection;
    type IntoIter = Box<dyn Iterator<Item = &'a Connection> + 'a>;

    fn into_iter(self) -> Self::IntoIter {
        self.iter()
    }
}
