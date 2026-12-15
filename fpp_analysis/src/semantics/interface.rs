use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{PortInstance, PortInterface, Symbol, SymbolInterface};
use fpp_ast::{DefInterface, SpecInterfaceImport};
use fpp_core::{Node, Span, Spanned};
use indexmap::IndexMap;
use rustc_hash::FxBuildHasher;
use std::sync::Arc;

/// An FPP interface
#[derive(Debug, Clone)]
pub struct Interface {
    /// The AST node defining the interface
    pub node: Arc<DefInterface>,
    /// The imported interfaces, in the order of their import specifiers:
    /// symbol -> (import node, import location).
    pub import_map: IndexMap<Symbol, (Node, Span), FxBuildHasher>,
    /// The definition of each imported interface, by the symbols of
    /// `import_map`
    pub(crate) import_definitions: IndexMap<Symbol, Arc<DefInterface>, FxBuildHasher>,
    /// The port interface of the interface
    pub port_interface: PortInterface,
}

impl Interface {
    /// The number of ports of the resolved interface, imported ones
    /// included: the unit of work of resolving it
    /// ([`crate::Analysis::spend`])
    pub fn members(&self) -> u64 {
        (self.port_interface.port_map.len() + self.port_interface.special_port_map.len()) as u64
    }

    /// Creates an interface with no ports and no imports
    pub fn new(node: Arc<DefInterface>) -> Interface {
        Interface {
            node,
            import_map: IndexMap::default(),
            import_definitions: IndexMap::default(),
            port_interface: PortInterface::new("interface"),
        }
    }

    /// Gets the unqualified name of the interface
    pub fn get_unqualified_name(&self) -> &str {
        &self.node.name.data
    }

    /// Add a port instance
    pub fn insert_port_instance(&mut self, instance: PortInstance) -> SemanticResult {
        self.port_interface.insert_port_instance(instance)
    }

    /// Add the ports of an imported interface. On failure `self` is left
    /// unchanged, discarding the ports already merged from `interface`.
    pub fn add_imported_interface(
        &mut self,
        interface: &Interface,
        import_node: Node,
    ) -> SemanticResult {
        self.port_interface
            .insert_imported_interface(interface, import_node)
    }

    /// Add the symbol of an imported interface
    pub fn insert_imported_interface_symbol(
        &mut self,
        symbol: Symbol,
        definition: Arc<DefInterface>,
        import: &SpecInterfaceImport,
    ) -> SemanticResult {
        if let Some((_, prev_loc)) = self.import_map.get(&symbol) {
            return Err(SemanticError::DuplicateInterface {
                name: symbol.name().data.clone(),
                loc: import.span(),
                prev_loc: *prev_loc,
            });
        }
        self.import_definitions.insert(symbol.clone(), definition);
        self.import_map
            .insert(symbol, (import.node_id, import.span()));
        Ok(())
    }

    /// The interfaces imported by this one, as (symbol, import specifier node)
    /// pairs in the iteration order of the Scala map `importMap`
    /// (Interface.scala): the order of the import specifiers for up to four
    /// imports, the order of the symbol hashes beyond.
    pub fn imports_in_map_order(&self) -> Vec<(Symbol, Node)> {
        self.imported_definitions_in_map_order()
            .into_iter()
            .map(|(symbol, _, node)| (symbol, node))
            .collect()
    }

    /// [`Interface::imports_in_map_order`] with the definition of each
    /// imported interface
    pub fn imported_definitions_in_map_order(&self) -> Vec<(Symbol, Arc<DefInterface>, Node)> {
        let entries = fpp_scala::collections::collection_order(
            self.import_map
                .iter()
                .filter_map(|entry| Some((entry, self.import_definitions.get(entry.0)?)))
                .collect(),
            |entry| entry.0.0.scala_hash(),
        );
        entries
            .into_iter()
            .map(|((symbol, (node, _)), definition)| (symbol.clone(), definition.clone(), *node))
            .collect()
    }
}

#[cfg(test)]
mod tests {
    use crate::semantics::SymbolInterface;
    use crate::{Analysis, CheckSemantics};
    use fpp_core::{SourceFile, Spanned};

    /// `Interface::imports_in_map_order` lists up to four imports in the
    /// order of the import specifiers, so `resolve_topology::resolve_interface::resolve`
    /// merges them in that order.
    #[test]
    fn few_imports_are_merged_in_source_order() {
        const IMPORTS: &str = r#"
interface A {}
interface B {}
interface C {}
interface D {}

interface I {
  import D
  import C
  import B
  import A
}
"#;
        let mut diagnostics = vec![];
        let mut ctx =
            fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
        fpp_core::run(&mut ctx, || {
            let source = SourceFile::new("interface_imports.fpp", IMPORTS.to_string());
            let mut ast = fpp_parser::parse(source, |p| p.trans_unit(), None);
            let mut a = Analysis::new();
            let _ = CheckSemantics::tu_list(
                &mut a,
                fpp_fs::FsReader {},
                std::slice::from_mut(&mut ast),
            );
            let interface = a
                .interface_map
                .values()
                .find(|i| i.get_unqualified_name() == "I")
                .expect("interface I was resolved");
            let imports = interface.imports_in_map_order();
            let names: Vec<&str> = imports
                .iter()
                .map(|(symbol, _)| symbol.name().data.as_str())
                .collect();
            assert_eq!(names, vec!["D", "C", "B", "A"]);
            // The import specifier nodes are in source order too.
            let starts: Vec<_> = imports
                .iter()
                .map(|(_, node)| node.span().start().line())
                .collect();
            assert!(starts.windows(2).all(|w| w[0] < w[1]));
        });
        let output = String::from_utf8(diagnostics).expect("diagnostics are UTF-8");
        assert_eq!(output, "", "expected no diagnostics");
    }
}
