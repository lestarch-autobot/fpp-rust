//! Ports `analysis/ComputeDependencies/AddDependencies.scala` of the Scala
//! implementation.

use super::ComputeDependencies;
use crate::Analysis;
use crate::analyzers::analyzer::Analyzer;
use crate::analyzers::basic_use_analyzer::{BasicUseAnalyzer, UseAnalysisPass};
use crate::semantics::QualifiedName;
use crate::semantics::scala_hash::location_specifier_key_scala_hash;
use fpp_ast::{
    DefModuleTemplate, DefTopology, Expr, Node, QualIdent, SpecLoc, SpecLocKind, TemplateArg,
    TemplateArgKind, TypeName, Visitable, Visitor, Walkable,
};
use fpp_core::{Error, FileReader, SourceFile, Spanned};
use fpp_scala::collections::collection_order;
use std::cell::Cell;
use std::ops::ControlFlow;

/// Add the dependencies of a model: for each use of a definition that a
/// location specifier locates, the file of the specifier and the
/// dependencies of that file
pub(super) struct AddDependencies<'r, R: FileReader> {
    /// Reads the dependency files
    pub(super) reader: &'r R,
}

impl<'ast, R: FileReader> Visitor<'ast> for AddDependencies<'_, R> {
    type Break = ();
    type State = Analysis;

    fn visit_member(
        &self,
        a: &mut Analysis,
        member: fpp_core::Node,
        visit: impl FnOnce(&mut Analysis) -> ControlFlow<()>,
    ) -> ControlFlow<()> {
        a.member(member, visit)
    }

    fn super_visit(&self, a: &mut Analysis, node: Node<'ast>) -> ControlFlow<()> {
        BasicUseAnalyzer::new().visit(self, a, node)
    }

    /// The uses in the body of a template are analyzed at the definition of
    /// the template, after the uses in its parameters
    fn visit_def_module_template(
        &self,
        a: &mut Analysis,
        node: &'ast DefModuleTemplate,
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::DefModuleTemplate(node))?;
        node.members.walk(a, self)
    }

    fn visit_spec_loc(&self, a: &mut Analysis, node: &'ast SpecLoc) -> ControlFlow<()> {
        // A dictionary specifier after the first deployment is a dependency.
        // The dictionary specifiers before it are added at the deployment.
        if a.include_dictionary_deps && node.is_dictionary_def {
            self.add_dependencies(a, node)
        } else {
            ControlFlow::Continue(())
        }
    }

    fn visit_def_topology(&self, a: &mut Analysis, node: &'ast DefTopology) -> ControlFlow<()> {
        // Add dependencies based on explicit and implicit uses in the topology
        self.super_visit(a, Node::DefTopology(node))?;
        if node.is_deployment && !a.include_dictionary_deps {
            // This is the first deployment visited. Add the dependencies of
            // the dictionary specifiers seen so far.
            a.include_dictionary_deps = true;
            // The values of `locationSpecifierMap` in the order of the
            // map (AddDependencies.scala:44-45): the first file that cannot
            // be parsed is the error
            let entries = a.location_specifier_map.iter().collect();
            let dictionary_spec_locs: Vec<_> = collection_order(entries, |((kind, name), _)| {
                location_specifier_key_scala_hash(kind, name)
            })
            .into_iter()
            .map(|(_, spec)| spec.clone())
            .filter(|spec| spec.is_dictionary_def)
            .collect();
            for spec in dictionary_spec_locs {
                self.add_dependencies(a, &spec)?;
            }
        }
        ControlFlow::Continue(())
    }
}

impl<'ast, R: FileReader> UseAnalysisPass<'ast> for AddDependencies<'_, R> {
    fn state_machine_use(
        &self,
        a: &mut Analysis,
        node: &QualIdent,
        use_: QualifiedName,
    ) -> ControlFlow<()> {
        self.analyze_use(a, SpecLocKind::StateMachine, &use_, node.is_absolute())
    }

    fn component_use(
        &self,
        a: &mut Analysis,
        node: &QualIdent,
        use_: QualifiedName,
    ) -> ControlFlow<()> {
        self.analyze_use(a, SpecLocKind::Component, &use_, node.is_absolute())
    }

    fn template_use(
        &self,
        a: &mut Analysis,
        node: &QualIdent,
        use_: QualifiedName,
    ) -> ControlFlow<()> {
        self.analyze_use(a, SpecLocKind::Template, &use_, node.is_absolute())
    }

    fn constant_use(&self, a: &mut Analysis, node: &Expr, use_: QualifiedName) -> ControlFlow<()> {
        let is_absolute = node
            .get_is_absolute_opt()
            .expect("constant use should be a qualified identifier");
        // Analyze as a constant
        self.analyze_use(a, SpecLocKind::Constant, &use_, is_absolute)?;
        // If in the form A.B, also analyze as an enumerated constant
        let mut enum_use = use_.to_ident_list();
        enum_use.pop_back();
        if enum_use.is_empty() {
            a.early();
            return ControlFlow::Continue(());
        }
        self.analyze_use(a, SpecLocKind::Type, &enum_use.into(), is_absolute)
    }

    fn port_use(&self, a: &mut Analysis, node: &QualIdent, use_: QualifiedName) -> ControlFlow<()> {
        self.analyze_use(a, SpecLocKind::Port, &use_, node.is_absolute())
    }

    fn interface_instance_use(
        &self,
        a: &mut Analysis,
        node: &QualIdent,
        use_: QualifiedName,
    ) -> ControlFlow<()> {
        self.analyze_use(a, SpecLocKind::Instance, &use_, node.is_absolute())
    }

    fn interface_use(
        &self,
        a: &mut Analysis,
        node: &QualIdent,
        use_: QualifiedName,
    ) -> ControlFlow<()> {
        self.analyze_use(a, SpecLocKind::Interface, &use_, node.is_absolute())
    }

    fn type_use(&self, a: &mut Analysis, node: &TypeName, use_: QualifiedName) -> ControlFlow<()> {
        let is_absolute = node
            .get_is_absolute_opt()
            .expect("type use should be a qualified identifier");
        self.analyze_use(a, SpecLocKind::Type, &use_, is_absolute)
    }

    fn template_arg_node(&self, a: &mut Analysis, node: &'ast TemplateArg) -> ControlFlow<()> {
        match &node.kind {
            TemplateArgKind::Constant(e) => e.visit(a, self),
            TemplateArgKind::Type(tn) => tn.visit(a, self),
            TemplateArgKind::Interface(instance) => {
                self.interface_instance_use(a, instance, instance.into())
            }
        }
    }
}

impl<R: FileReader> AddDependencies<'_, R> {
    fn analyze_use(
        &self,
        a: &mut Analysis,
        kind: SpecLocKind,
        use_: &QualifiedName,
        is_absolute: bool,
    ) -> ControlFlow<()> {
        match find_location(a, kind, use_, is_absolute) {
            Some(spec) => self.add_dependencies(a, &spec),
            None => ControlFlow::Continue(()),
        }
    }

    /// Add the file that `spec` names, and its dependencies, unless it is an
    /// input file
    fn add_dependencies(&self, a: &mut Analysis, spec: &SpecLoc) -> ControlFlow<()> {
        let file = get_file(spec);
        if a.input_file_set.contains(&file) {
            a.early();
            return ControlFlow::Continue(());
        }
        if a.level == 1 {
            a.direct_dependency_file_set.insert(file.clone());
        }
        if a.dependency_file_set.insert(file.clone()) {
            self.add_dependencies_for_file(a, file)
        } else {
            ControlFlow::Continue(())
        }
    }

    /// Parse the dependency file `file` and add its dependencies. A file
    /// that cannot be opened, or that includes a file that cannot be opened,
    /// is a missing dependency.
    fn add_dependencies_for_file(&self, a: &mut Analysis, file: String) -> ControlFlow<()> {
        let Ok(content) = self.reader.read(&file) else {
            a.missing_dependency_file_set.insert(file);
            a.early();
            return ControlFlow::Continue(());
        };
        let source = SourceFile::new(&file, content);
        let mut tu = fpp_parser::parse(source, |parser| parser.trans_unit(), None);
        let included_files = a.include_context_map.clone();
        let reader = MissingFileReader {
            reader: self.reader,
            is_missing: Cell::new(false),
        };
        crate::resolve_includes(a, &reader, &mut tu)?;
        if reader.is_missing.get() {
            // As the reference does, drop what the file includes
            a.include_context_map = included_files;
            a.missing_dependency_file_set.insert(file);
            a.early();
            return ControlFlow::Continue(());
        }
        let scope_name_list = std::mem::take(&mut a.scope_name_list);
        let result = ComputeDependencies::tu_list(a, self.reader, std::slice::from_mut(&mut tu));
        a.scope_name_list = scope_name_list;
        a.dependency_tu_map.insert(file, tu);
        result
    }
}

/// Reads the files that a dependency file includes. Include resolution
/// reports a file that cannot be opened as an error, where a dependency file
/// with such an include is a missing dependency. So this reader notes the
/// failure and reads the file, and every file after it, as empty.
struct MissingFileReader<'r, R: FileReader> {
    reader: &'r R,
    is_missing: Cell<bool>,
}

impl<R: FileReader> FileReader for &MissingFileReader<'_, R> {
    fn resolve(&self, current: SourceFile, include: &str) -> Result<String, Error> {
        self.reader.resolve(current, include)
    }

    fn read(&self, path: &str) -> Result<String, Error> {
        if self.is_missing.get() {
            return Ok(String::new());
        }
        self.reader.read(path).or_else(|_| {
            self.is_missing.set(true);
            Ok(String::new())
        })
    }
}

/// Find the location specifier for a use in the enclosing scopes, innermost
/// first. An absolute use is not resolved in the enclosing scopes.
fn find_location(
    a: &Analysis,
    kind: SpecLocKind,
    use_: &QualifiedName,
    is_absolute: bool,
) -> Option<std::sync::Arc<SpecLoc>> {
    // The enclosing scope names, innermost first
    let scopes = if is_absolute {
        0
    } else {
        a.scope_name_list.len()
    };
    (0..=scopes).find_map(|i| {
        let mut name: Vec<String> = a.scope_name_list.range(i..scopes).rev().cloned().collect();
        name.extend(use_.to_ident_list());
        a.location_specifier_map
            .get(&(kind.clone(), QualifiedName::from(name)))
            .cloned()
    })
}

/// The path of the file named in a location specifier
fn get_file(spec: &SpecLoc) -> String {
    spec.file
        .span()
        .get_relative_path(&spec.file.data)
        .to_string_lossy()
        .into_owned()
}
