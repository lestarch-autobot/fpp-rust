//! The kinds of port instance: general, topology, special and internal.

use super::port_instance::get_import_locs;
use super::{Direction, ImportNodeIds, PortInstance, PortInstanceSignature, PortInstanceType};
use fpp_ast::{
    InputPortKind, QueueFull, SpecGeneralPortInstance, SpecInternalPort, SpecSpecialPortInstance,
    SpecTopPort, SpecialPortInstanceKind,
};
use fpp_core::{Node, Span, Spanned};
use num_bigint::BigInt;
use std::sync::Arc;

/// A general port kind
#[derive(Debug, Clone)]
pub enum GeneralKind {
    AsyncInput {
        priority: Option<BigInt>,
        queue_full: QueueFull,
    },
    GuardedInput,
    Output,
    SyncInput,
}

/// A general port instance
#[derive(Debug, Clone)]
pub struct GeneralPortInstance {
    /// The specifier defining the port instance
    pub node: Arc<SpecGeneralPortInstance>,
    /// The kind of the general port
    pub kind: GeneralKind,
    /// The size of the port array
    pub size: i128,
    /// The type of the port
    pub ty: PortInstanceType,
    /// The node IDs of the import specifiers this port came through
    pub(crate) import_node_ids: ImportNodeIds,
}

impl GeneralPortInstance {
    /// Gets the direction of the port instance. A general port always has one.
    pub fn get_direction(&self) -> Direction {
        match self.kind {
            GeneralKind::Output => Direction::Output,
            _ => Direction::Input,
        }
    }

    /// Gets the size of the port array
    pub fn get_array_size(&self) -> i128 {
        self.size
    }

    /// Gets the node ID of the port instance
    pub fn get_node_id(&self) -> Node {
        self.node.node_id
    }

    /// Gets the location of the port instance
    pub fn get_loc(&self) -> Span {
        self.get_node_id().span()
    }

    /// Gets the type of the port instance. A general port always has one.
    pub fn get_type(&self) -> PortInstanceType {
        self.ty.clone()
    }

    /// Gets the unqualified name of the port instance
    pub fn get_unqualified_name(&self) -> &str {
        &self.node.name.data
    }

    /// Returns a copy of this port instance imported through `import_node`
    pub fn with_import_specifier(&self, import_node: Node) -> GeneralPortInstance {
        let mut result = self.clone();
        result.import_node_ids.push(import_node);
        result
    }

    /// Gets the node IDs of the import specifiers (if this port was imported)
    pub fn get_import_node_ids(&self) -> &[Node] {
        &self.import_node_ids
    }

    /// Gets the locations of the import specifiers (if this port was imported)
    pub fn get_import_locs(&self) -> Vec<Span> {
        get_import_locs(&self.import_node_ids.to_vec())
    }

    /// Whether this port instance is an async input
    pub fn is_async_input(&self) -> bool {
        matches!(self.kind, GeneralKind::AsyncInput { .. })
    }

    pub(super) fn signature(&self) -> PortInstanceSignature {
        PortInstanceSignature {
            direction: Some(self.get_direction()),
            array_size: self.get_array_size(),
            ty: Some(self.get_type()),
            name: self.get_unqualified_name().to_string(),
        }
    }
}

/// A topology port instance, aliasing an underlying port instance
#[derive(Debug, Clone)]
pub struct TopologyPortInstance {
    /// The specifier defining the topology port
    pub node: Arc<SpecTopPort>,
    /// The port instance this topology port aliases. It is shared with the
    /// topology (or component) that defines it: a chain of topologies that
    /// forward a port holds one link per level, not a copy of the chain.
    pub underlying_port: Arc<PortInstance>,
}

impl TopologyPortInstance {
    /// Gets the node ID of the port instance
    pub fn get_node_id(&self) -> Node {
        self.node.node_id
    }

    /// Gets the location of the port instance
    pub fn get_loc(&self) -> Span {
        self.get_node_id().span()
    }

    /// Gets the unqualified name of the port instance
    pub fn get_unqualified_name(&self) -> &str {
        &self.node.name.data
    }

    pub(super) fn signature(&self) -> PortInstanceSignature {
        // The topology port takes its own name, but everything else from the
        // port it aliases.
        PortInstanceSignature {
            name: self.get_unqualified_name().to_string(),
            ..self.underlying_port.signature()
        }
    }
}

/// A special port instance
#[derive(Debug, Clone)]
pub struct SpecialPortInstance {
    /// The specifier defining the port instance
    pub node: Arc<SpecSpecialPortInstance>,
    /// The definition of the port that the special port's implied use names
    pub def: Arc<fpp_ast::DefPort>,
    /// The queue priority, for an async special port
    pub priority: Option<BigInt>,
    /// The queue-full behavior, for a product receive port
    pub queue_full: Option<QueueFull>,
    /// The node IDs of the import specifiers this port came through
    pub(crate) import_node_ids: ImportNodeIds,
}

impl SpecialPortInstance {
    /// Gets the direction of the port instance. A special port always has one.
    pub fn get_direction(&self) -> Direction {
        match self.node.kind {
            SpecialPortInstanceKind::CommandRecv | SpecialPortInstanceKind::ProductRecv => {
                Direction::Input
            }
            _ => Direction::Output,
        }
    }

    /// Gets the node ID of the port instance
    pub fn get_node_id(&self) -> Node {
        self.node.node_id
    }

    /// Gets the location of the port instance
    pub fn get_loc(&self) -> Span {
        self.get_node_id().span()
    }

    /// Gets the type of the port instance. A special port always has one.
    pub fn get_type(&self) -> PortInstanceType {
        PortInstanceType::DefPort(self.def.clone())
    }

    /// Gets the unqualified name of the port instance
    pub fn get_unqualified_name(&self) -> &str {
        &self.node.name.data
    }

    /// Gets the special kind of the port instance
    pub fn get_special_kind(&self) -> SpecialPortInstanceKind {
        self.node.kind.clone()
    }

    /// Returns a copy of this port instance imported through `import_node`
    pub fn with_import_specifier(&self, import_node: Node) -> SpecialPortInstance {
        let mut result = self.clone();
        result.import_node_ids.push(import_node);
        result
    }

    /// Gets the node IDs of the import specifiers (if this port was imported)
    pub fn get_import_node_ids(&self) -> &[Node] {
        &self.import_node_ids
    }

    /// Gets the locations of the import specifiers (if this port was imported)
    pub fn get_import_locs(&self) -> Vec<Span> {
        get_import_locs(&self.import_node_ids.to_vec())
    }

    /// Whether this port instance is an async input
    pub fn is_async_input(&self) -> bool {
        matches!(self.node.input_kind, Some(InputPortKind::Async))
    }

    pub(crate) fn signature(&self) -> PortInstanceSignature {
        PortInstanceSignature {
            direction: Some(self.get_direction()),
            array_size: 1,
            ty: Some(self.get_type()),
            name: self.get_unqualified_name().to_string(),
        }
    }
}

/// An internal port instance. Internal ports cannot be imported, so they carry
/// no import specifiers.
#[derive(Debug, Clone)]
pub struct InternalPortInstance {
    /// The specifier defining the port instance
    pub node: Arc<SpecInternalPort>,
    /// The queue priority
    pub priority: Option<BigInt>,
    /// The queue-full behavior
    pub queue_full: QueueFull,
}

impl InternalPortInstance {
    /// Gets the node ID of the port instance
    pub fn get_node_id(&self) -> Node {
        self.node.node_id
    }

    /// Gets the location of the port instance
    pub fn get_loc(&self) -> Span {
        self.get_node_id().span()
    }

    /// Gets the unqualified name of the port instance
    pub fn get_unqualified_name(&self) -> &str {
        &self.node.name.data
    }

    pub(super) fn signature(&self) -> PortInstanceSignature {
        PortInstanceSignature {
            direction: None,
            array_size: 1,
            ty: None,
            name: self.get_unqualified_name().to_string(),
        }
    }
}

// A port instance shows as its unqualified name, except for a topology port,
// which also shows the port it aliases.
