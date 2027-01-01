use super::{
    GeneralKind, GeneralPortInstance, ImportNodeIds, InternalPortInstance, SpecialPortInstance,
    TopologyPortInstance,
};
use crate::Analysis;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{Symbol, SymbolInterface};
use fpp_ast::{
    AstNode, Expr, FormalParam, GeneralPortInstanceKind, InputPortKind, SpecGeneralPortInstance,
    SpecInternalPort, SpecPortInstance, SpecSpecialPortInstance, SpecTopPort,
    SpecialPortInstanceKind,
};
use fpp_core::{Node, Span, Spanned};
use std::sync::Arc;

/// An FPP port instance signature: the parts of a port instance that must
/// agree for one port instance to stand in for another
#[derive(Debug, PartialEq, Eq)]
pub(crate) struct PortInstanceSignature {
    pub(super) direction: Option<Direction>,
    pub(super) array_size: i128,
    pub(super) ty: Option<PortInstanceType>,
    pub(super) name: String,
}

/// An FPP port instance.
///
/// The payload of each variant is its own struct, so that code which requires a
/// particular kind of port instance can say so in its types.
#[derive(Debug, Clone)]
pub enum PortInstance {
    /// A general port instance
    General(GeneralPortInstance),
    /// A special port instance
    Special(SpecialPortInstance),
    /// An internal port instance
    Internal(InternalPortInstance),
    /// A topology port instance
    Topology(TopologyPortInstance),
}

impl PortInstance {
    /// Gets the size of the port array
    pub fn get_array_size(&self) -> i128 {
        match self {
            PortInstance::General(pi) => pi.get_array_size(),
            PortInstance::Topology(pi) => pi.underlying_port.get_array_size(),
            PortInstance::Special(_) | PortInstance::Internal(_) => 1,
        }
    }

    /// Gets the direction of the port instance
    pub fn get_direction(&self) -> Option<Direction> {
        match self {
            PortInstance::General(pi) => Some(pi.get_direction()),
            PortInstance::Topology(pi) => pi.underlying_port.get_direction(),
            PortInstance::Special(pi) => Some(pi.get_direction()),
            PortInstance::Internal(_) => None,
        }
    }

    /// Gets the type of the port instance
    pub fn get_type(&self) -> Option<PortInstanceType> {
        match self {
            PortInstance::General(pi) => Some(pi.get_type()),
            PortInstance::Topology(pi) => pi.underlying_port.get_type(),
            PortInstance::Special(pi) => Some(pi.get_type()),
            PortInstance::Internal(_) => None,
        }
    }

    /// Gets the location of the port instance
    pub fn get_loc(&self) -> Span {
        self.get_node_id().span()
    }

    /// Gets the AST node ID of the port instance
    pub fn get_node_id(&self) -> Node {
        match self {
            PortInstance::General(pi) => pi.get_node_id(),
            PortInstance::Topology(pi) => pi.get_node_id(),
            PortInstance::Special(pi) => pi.get_node_id(),
            PortInstance::Internal(pi) => pi.get_node_id(),
        }
    }

    /// Gets the special kind of the port instance, if any
    pub fn get_special_kind(&self) -> Option<SpecialPortInstanceKind> {
        match self {
            PortInstance::Special(pi) => Some(pi.get_special_kind()),
            PortInstance::General(_) | PortInstance::Topology(_) | PortInstance::Internal(_) => {
                None
            }
        }
    }

    /// Gets the locations of the import specifiers (if this port was imported).
    /// The first item is the import of the parent interface. The final item is
    /// the import into the component. All the in-between locations are for
    /// imports into other interfaces.
    pub fn get_import_locs(&self) -> Vec<Span> {
        match self {
            PortInstance::General(pi) => pi.get_import_locs(),
            PortInstance::Special(pi) => pi.get_import_locs(),
            // Internal and topology ports cannot be imported
            PortInstance::Topology(_) | PortInstance::Internal(_) => vec![],
        }
    }

    /// Gets the node IDs of the import specifiers (if this port was imported),
    /// in the order of [`PortInstance::get_import_locs`]
    pub fn get_import_node_ids(&self) -> &[Node] {
        match self {
            PortInstance::General(pi) => pi.get_import_node_ids(),
            PortInstance::Special(pi) => pi.get_import_node_ids(),
            // Internal and topology ports cannot be imported
            PortInstance::Topology(_) | PortInstance::Internal(_) => &[],
        }
    }

    /// Returns a copy of this port instance imported through `import_node`
    pub fn with_import_specifier(&self, import_node: Node) -> PortInstance {
        match self {
            PortInstance::General(pi) => {
                PortInstance::General(pi.with_import_specifier(import_node))
            }
            PortInstance::Special(pi) => {
                PortInstance::Special(pi.with_import_specifier(import_node))
            }
            // Internal and topology ports cannot be imported
            PortInstance::Topology(_) | PortInstance::Internal(_) => self.clone(),
        }
    }

    /// Gets the unqualified name of the port instance
    pub fn get_unqualified_name(&self) -> &str {
        match self {
            PortInstance::General(pi) => pi.get_unqualified_name(),
            PortInstance::Topology(pi) => pi.get_unqualified_name(),
            PortInstance::Special(pi) => pi.get_unqualified_name(),
            PortInstance::Internal(pi) => pi.get_unqualified_name(),
        }
    }

    /// Checks whether a port instance may be connected.
    ///
    /// `loc` is the location where the connection is requested.
    pub fn require_connection_at(&self, loc: Span) -> SemanticResult {
        match self {
            PortInstance::Internal(pi) => Err(SemanticError::InvalidPortKind {
                loc,
                msg: "cannot connect to internal port".to_string(),
                spec_loc: pi.get_loc(),
            }),
            _ => Ok(()),
        }
    }

    /// Builds a topology port aliasing an underlying port instance. Rust-only,
    /// for [`Topology::add_port`](crate::semantics::Topology::add_port).
    pub(crate) fn topology(
        node: Arc<SpecTopPort>,
        underlying_port: Arc<PortInstance>,
    ) -> PortInstance {
        PortInstance::Topology(TopologyPortInstance {
            node,
            underlying_port,
        })
    }

    /// Whether this port instance is an async input (general async, special
    /// async, or internal). Rust-only, for the Python bindings.
    pub fn is_async_input(&self) -> bool {
        match self {
            PortInstance::General(pi) => pi.is_async_input(),
            PortInstance::Topology(pi) => pi.underlying_port.is_async_input(),
            PortInstance::Special(pi) => pi.is_async_input(),
            PortInstance::Internal(_) => true,
        }
    }

    pub(crate) fn signature(&self) -> PortInstanceSignature {
        match self {
            PortInstance::General(pi) => pi.signature(),
            PortInstance::Topology(pi) => pi.signature(),
            PortInstance::Special(pi) => pi.signature(),
            PortInstance::Internal(pi) => pi.signature(),
        }
    }

    /// Whether two port instances have the same connection signature.
    /// Rust-only, for
    /// [`PortInterface::implements`](crate::semantics::PortInterface::implements)
    /// and the Python bindings.
    pub fn signature_eq(&self, other: &PortInstance) -> bool {
        self.signature() == other.signature()
    }

    /// Creates a port instance from an internal port specifier
    pub fn from_spec_internal_port(
        a: &Analysis,
        node: &SpecInternalPort,
    ) -> SemanticResult<InternalPortInstance> {
        let loc = node.span();
        let check_ref_params = |params: &[FormalParam]| {
            if Analysis::get_num_ref_params(params) != 0 {
                Err(SemanticError::InvalidInternalPort {
                    loc,
                    msg: "internal port may not have ref parameters".to_string(),
                })
            } else {
                Ok(())
            }
        };
        let priority = a.get_big_int_value_opt(&node.priority)?;
        Analysis::check_for_duplicate_parameter(&node.params)?;
        check_ref_params(&node.params)?;
        Ok(InternalPortInstance {
            node: Arc::new(node.clone()),
            priority,
            queue_full: Analysis::get_queue_full(&node.queue_full),
        })
    }

    /// Creates a general port instance
    fn create_general_port_instance(
        a: &Analysis,
        specifier: &SpecGeneralPortInstance,
    ) -> SemanticResult<GeneralPortInstance> {
        if !matches!(
            specifier.kind,
            GeneralPortInstanceKind::Input(InputPortKind::Async)
        ) {
            // Check the priority specifier
            if let Some(priority) = &specifier.priority {
                return Err(SemanticError::InvalidPriority {
                    loc: priority.span(),
                });
            }
            // Check the queue full specifier
            if let Some(queue_full) = &specifier.queue_full {
                return Err(SemanticError::InvalidQueueFull {
                    loc: queue_full.span(),
                });
            }
        }
        // Get the size
        let size = get_array_size(a, &specifier.size)?;
        // Get the priority
        let priority = a.get_big_int_value_opt(&specifier.priority)?;
        // Get the type
        let ty = match &specifier.port {
            Some(qid) => match a.use_def_map.get(&qid.id()) {
                Some(Symbol::Port(symbol)) => PortInstanceType::DefPort(symbol.clone()),
                Some(symbol) => {
                    return Err(SemanticError::InvalidSymbol {
                        name: symbol.name().data.clone(),
                        loc: qid.span(),
                        msg: "not a port symbol".to_string(),
                        def_loc: symbol.node().span(),
                    });
                }
                None => PortInstanceType::Serial,
            },
            None => PortInstanceType::Serial,
        };
        let kind = match &specifier.kind {
            GeneralPortInstanceKind::Input(InputPortKind::Async) => GeneralKind::AsyncInput {
                priority,
                queue_full: Analysis::get_queue_full(
                    &specifier.queue_full.as_ref().map(|q| q.kind.clone()),
                ),
            },
            GeneralPortInstanceKind::Input(InputPortKind::Guarded) => GeneralKind::GuardedInput,
            GeneralPortInstanceKind::Output => GeneralKind::Output,
            GeneralPortInstanceKind::Input(InputPortKind::Sync) => GeneralKind::SyncInput,
        };
        Ok(GeneralPortInstance {
            node: Arc::new(specifier.clone()),
            kind,
            size,
            ty,
            import_node_ids: ImportNodeIds::new(),
        })
    }

    /// The exception of the reference for a special port whose implied use
    /// (`Fw.Time` for `time get port`) names a symbol that is not a port,
    /// such as a module `Fw.Time`: the pattern
    /// `val symbol @ Symbol.Port(_) = a.useDefMap(node.id)` of
    /// `PortInstance.createSpecialPortInstance` throws a `MatchError`.
    pub fn check_special_port_symbol(
        a: &Analysis,
        specifier: &SpecSpecialPortInstance,
        modules: &crate::semantics::ModuleDefs<'_>,
    ) -> SemanticResult<()> {
        match a.use_def_map.get(&specifier.node_id) {
            Some(Symbol::Port(_)) | None => Ok(()),
            Some(symbol) => Err(SemanticError::InvalidSymbol {
                name: symbol.name().data.clone(),
                loc: specifier.span(),
                msg: "not a port symbol".to_string(),
                def_loc: symbol.node().span(),
            }
            .reference_exception(format!(
                "scala.MatchError: {} (of class fpp.compiler.analysis.Symbol${})",
                symbol.scala_string(modules),
                symbol.scala_class()
            ))),
        }
    }

    /// Creates a special port instance
    pub fn create_special_port_instance(
        a: &Analysis,
        specifier: &SpecSpecialPortInstance,
    ) -> SemanticResult<SpecialPortInstance> {
        let loc = specifier.span();
        let def = match a.use_def_map.get(&specifier.node_id) {
            Some(Symbol::Port(def)) => def.clone(),
            // The implied use names a symbol of another kind, such as a module
            // Fw.Time
            Some(symbol) => {
                return Err(SemanticError::InvalidSymbol {
                    name: symbol.name().data.clone(),
                    loc,
                    msg: "not a port symbol".to_string(),
                    def_loc: symbol.node().span(),
                });
            }
            None => {
                return Err(SemanticError::InvalidSpecialPort {
                    loc,
                    msg: "not a port symbol".to_string(),
                });
            }
        };
        let kind_string = specifier.kind.to_string();
        // Check the input kind
        match (&specifier.input_kind, &specifier.kind) {
            (Some(_), SpecialPortInstanceKind::ProductRecv) => {}
            (Some(_), _) => {
                return Err(SemanticError::InvalidSpecialPort {
                    loc,
                    msg: format!("{} port may not specify input kind", kind_string),
                });
            }
            (None, SpecialPortInstanceKind::ProductRecv) => {
                return Err(SemanticError::InvalidSpecialPort {
                    loc,
                    msg: format!("{} port must specify input kind", kind_string),
                });
            }
            _ => {}
        }
        if !matches!(specifier.input_kind, Some(InputPortKind::Async)) {
            // Check the priority specifier
            if let Some(priority) = &specifier.priority {
                return Err(SemanticError::InvalidPriority {
                    loc: priority.span(),
                });
            }
            // Check the queue full specifier
            if let Some(queue_full) = &specifier.queue_full {
                return Err(SemanticError::InvalidQueueFull {
                    loc: queue_full.span(),
                });
            }
        }
        // Get the priority
        let priority = a.get_big_int_value_opt(&specifier.priority)?;
        let queue_full = match specifier.kind {
            SpecialPortInstanceKind::ProductRecv => Some(Analysis::get_queue_full(
                &specifier.queue_full.as_ref().map(|q| q.kind.clone()),
            )),
            _ => None,
        };
        Ok(SpecialPortInstance {
            node: Arc::new(specifier.clone()),
            def,
            priority,
            queue_full,
            import_node_ids: ImportNodeIds::new(),
        })
    }

    /// Creates a port instance from a port instance specifier
    pub fn from_spec_port_instance(
        a: &Analysis,
        node: &SpecPortInstance,
    ) -> SemanticResult<PortInstance> {
        match node {
            SpecPortInstance::General(specifier) => {
                let instance = PortInstance::create_general_port_instance(a, specifier)?;
                check_general_async_input(&instance)?;
                Ok(PortInstance::General(instance))
            }
            SpecPortInstance::Special(specifier) => Ok(PortInstance::Special(
                PortInstance::create_special_port_instance(a, specifier)?,
            )),
        }
    }
}

/// Gets an array size from an AST node
fn get_array_size(a: &Analysis, size_opt: &Option<Expr>) -> SemanticResult<i128> {
    match size_opt {
        Some(size) => a.get_array_size(size.node_id, size.span()),
        None => Ok(1),
    }
}

/// Checks general async input port specifiers
fn check_general_async_input(instance: &GeneralPortInstance) -> SemanticResult {
    let loc = instance.get_loc();
    if let GeneralKind::AsyncInput { .. } = instance.kind
        && let PortInstanceType::DefPort(def_port) = &instance.ty
        && def_port.return_type.is_some()
    {
        return Err(SemanticError::InvalidPortInstance {
            loc,
            msg: "async input port may not return a value".to_string(),
            def_loc: def_port.span(),
        });
    }
    Ok(())
}

/// Gets the locations of a list of import specifier node IDs
pub(super) fn get_import_locs(import_node_ids: &[Node]) -> Vec<Span> {
    import_node_ids.iter().map(Spanned::span).collect()
}

/// A port instance type
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum PortInstanceType {
    DefPort(Arc<fpp_ast::DefPort>),
    Serial,
}

impl PortInstanceType {
    /// Show a type option. A defined port shows as the qualified name of its
    /// definition.
    pub fn show(a: &Analysis, ty: &Option<PortInstanceType>) -> String {
        match ty {
            Some(PortInstanceType::DefPort(port)) => {
                a.get_qualified_name(&Symbol::Port(port.clone()))
            }
            Some(PortInstanceType::Serial) => "serial".to_string(),
            None => "none".to_string(),
        }
    }

    /// Check whether types are compatible
    pub fn are_compatible(t1: &Option<PortInstanceType>, t2: &Option<PortInstanceType>) -> bool {
        match (t1, t2) {
            (Some(PortInstanceType::Serial), _) => true,
            (_, Some(PortInstanceType::Serial)) => true,
            (Some(t1), Some(t2)) => t1 == t2,
            _ => false,
        }
    }

    /// If this is a defined port with a return type, gets the location of the
    /// port definition. Rust-only, for the connection checks.
    pub fn port_returns_value(&self) -> Option<Span> {
        match self {
            PortInstanceType::DefPort(def) => def.return_type.as_ref().map(|_| def.span()),
            _ => None,
        }
    }
}

impl std::fmt::Display for PortInstanceType {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            PortInstanceType::DefPort(port) => f.write_str(&port.name.data),
            PortInstanceType::Serial => f.write_str("serial"),
        }
    }
}

/// A port direction
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Direction {
    Input,
    Output,
}

impl Direction {
    /// Show a direction option
    pub fn show(dir: &Option<Direction>) -> &'static str {
        match dir {
            Some(Direction::Input) => "input",
            Some(Direction::Output) => "output",
            None => "none",
        }
    }

    /// Check whether directions are compatible
    pub fn are_compatible(from: &Option<Direction>, to: &Option<Direction>) -> bool {
        matches!(
            (from, to),
            (Some(Direction::Output), Some(Direction::Input))
        )
    }
}

impl std::fmt::Display for Direction {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(Direction::show(&Some(*self)))
    }
}

impl std::fmt::Display for PortInstance {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            PortInstance::General(pi) => pi.fmt(f),
            PortInstance::Topology(pi) => pi.fmt(f),
            PortInstance::Special(pi) => pi.fmt(f),
            PortInstance::Internal(pi) => pi.fmt(f),
        }
    }
}

impl std::fmt::Display for GeneralPortInstance {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(self.get_unqualified_name())
    }
}

impl std::fmt::Display for TopologyPortInstance {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(
            f,
            "{} -> {}",
            self.get_unqualified_name(),
            self.underlying_port
        )
    }
}

impl std::fmt::Display for SpecialPortInstance {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(self.get_unqualified_name())
    }
}

impl std::fmt::Display for InternalPortInstance {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(self.get_unqualified_name())
    }
}

#[cfg(test)]
mod tests;
