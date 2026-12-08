use crate::Analysis;
use crate::errors::SemanticResult;
use crate::semantics::{InterfaceInstance, PortInstance};
use fpp_ast::{self as ast, AstNode};
use std::cmp::Ordering;
use std::sync::Arc;

/// An FPP port instance identifier
///
/// The identifier is shared: a clone costs a reference count, so that the
/// connections and port maps of a topology and of the topologies that import
/// it hold one copy of the instance and of the port.
#[derive(Debug, Clone)]
pub struct PortInstanceIdentifier {
    /// The interface instance, shared with the topologies that hold it
    pub interface_instance: Arc<InterfaceInstance>,
    /// The port instance
    pub port_instance: Arc<PortInstance>,
    /// The qualified name, computed once: it is the first key of the order
    qualified_name: Arc<str>,
}

impl std::fmt::Display for PortInstanceIdentifier {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.qualified_name())
    }
}

impl PartialEq for PortInstanceIdentifier {
    fn eq(&self, other: &Self) -> bool {
        self.cmp(other) == Ordering::Equal
    }
}
impl Eq for PortInstanceIdentifier {}
impl PartialOrd for PortInstanceIdentifier {
    fn partial_cmp(&self, other: &Self) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}
impl Ord for PortInstanceIdentifier {
    /// Compare two port instance identifiers
    fn cmp(&self, other: &Self) -> Ordering {
        if Arc::ptr_eq(&self.port_instance, &other.port_instance)
            && Arc::ptr_eq(&self.interface_instance, &other.interface_instance)
        {
            return Ordering::Equal;
        }
        self.qualified_name
            .cmp(&other.qualified_name)
            .then_with(|| self.interface_instance.cmp(&other.interface_instance))
            .then_with(|| {
                self.port_instance
                    .get_node_id()
                    .cmp(&other.port_instance.get_node_id())
            })
    }
}

impl PortInstanceIdentifier {
    /// Creates the identifier of a port instance of an interface instance
    pub fn new(
        interface_instance: impl Into<Arc<InterfaceInstance>>,
        port_instance: PortInstance,
    ) -> PortInstanceIdentifier {
        let interface_instance = interface_instance.into();
        let qualified_name = format!(
            "{}.{}",
            interface_instance.qualified_name(),
            port_instance.get_unqualified_name()
        );
        PortInstanceIdentifier {
            interface_instance,
            port_instance: Arc::new(port_instance),
            qualified_name: qualified_name.into(),
        }
    }

    /// The identifier of a port instance of an interface instance, shared
    /// with every other caller that asks for the same one in this analysis.
    pub(crate) fn shared(
        a: &Analysis,
        interface_instance: &Arc<InterfaceInstance>,
        port_instance: &PortInstance,
    ) -> PortInstanceIdentifier {
        let qualified_name = format!(
            "{}.{}",
            interface_instance.qualified_name(),
            port_instance.get_unqualified_name()
        );
        let mut cache = a
            .port_instance_identifiers
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner);
        let same = |pii: &&PortInstanceIdentifier| {
            pii.port_instance.get_node_id() == port_instance.get_node_id()
                && (Arc::ptr_eq(&pii.interface_instance, interface_instance)
                    || pii.interface_instance == *interface_instance)
        };
        if let Some(pii) = cache.get(&qualified_name).and_then(|v| v.iter().find(same)) {
            return pii.clone();
        }
        let pii = PortInstanceIdentifier {
            interface_instance: interface_instance.clone(),
            port_instance: Arc::new(port_instance.clone()),
            qualified_name: qualified_name.as_str().into(),
        };
        cache.entry(qualified_name).or_default().push(pii.clone());
        pii
    }

    /// The qualified name, borrowed
    pub(crate) fn name(&self) -> &str {
        &self.qualified_name
    }

    /// Gets the qualified name
    pub fn qualified_name(&self) -> String {
        self.qualified_name.to_string()
    }

    /// Gets the unqualified name
    pub fn get_unqualified_name(&self) -> String {
        format!(
            "{}.{}",
            self.interface_instance.unqualified_name(),
            self.port_instance.get_unqualified_name()
        )
    }

    /// Creates a port instance identifier from an AST node. Returns `None` if
    /// the interface instance use is unresolved, or names an instance whose
    /// definition failed to check (both already reported).
    pub fn from_node(
        a: &Analysis,
        node: &ast::PortInstanceIdentifier,
    ) -> SemanticResult<Option<PortInstanceIdentifier>> {
        let Some(interface_instance) = a.get_interface_instance(node.interface_instance.id())?
        else {
            return Ok(None);
        };
        let port_instance = interface_instance.lookup_port_instance(a, &node.port_name)?;
        Ok(Some(PortInstanceIdentifier::new(
            interface_instance,
            port_instance,
        )))
    }
}
