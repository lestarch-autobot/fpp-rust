use fpp_ast::AstNode;
use fpp_core::{Node, Span, Spanned};
use std::sync::Arc;

use crate::Analysis;

/// The interface for an FPP symbol
pub trait SymbolInterface: Clone {
    /// Gets the location of the symbol
    fn get_loc(&self) -> Span {
        self.node().span()
    }
    /// Gets the AST node ID of the symbol
    fn node(&self) -> Node;
    /// Gets the unqualified name of the symbol
    fn name(&self) -> &fpp_ast::Name;
}

/// The definition of a module symbol: the id and the name of a module
/// definition.
///
/// A module may be defined in several parts, which share one symbol, and the
/// symbol stands for the module rather than for one part, so it does not hold
/// the members of a definition.
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct DefModuleStub {
    pub node_id: Node,
    pub name: fpp_ast::Name,
}

/// The module definitions of the translation units that a pass visits, to
/// print a module symbol as the reference does ([`Symbol::scala_string`])
#[derive(Default)]
pub struct ModuleDefs<'ast> {
    trans_units: Vec<&'ast fpp_ast::TransUnit>,
    /// The template expansion specifiers with generated members
    /// (`Analysis::generated_expansions`)
    generated_expansions: Vec<Node>,
}

impl<'ast> ModuleDefs<'ast> {
    /// The module definitions of the translation units that a pass visits
    pub fn new(
        trans_units: impl Iterator<Item = &'ast fpp_ast::TransUnit>,
        generated_expansions: impl IntoIterator<Item = Node>,
    ) -> Self {
        Self {
            trans_units: trans_units.collect(),
            generated_expansions: generated_expansions.into_iter().collect(),
        }
    }

    /// The text of the annotated node of the module definition `stub`
    fn scala_string(&self, stub: &DefModuleStub) -> String {
        fn find(members: &[fpp_ast::ModuleMember], node: Node) -> Option<&fpp_ast::DefModule> {
            members.iter().find_map(|member| match member {
                fpp_ast::ModuleMember::DefModule(def) if def.node_id == node => Some(def),
                fpp_ast::ModuleMember::DefModule(def) => find(&def.members, node),
                _ => None,
            })
        }
        match self
            .trans_units
            .iter()
            .find_map(|trans_unit| find(&trans_unit.0, stub.node_id))
        {
            Some(def) => fpp_ast::scala_string::without_generated_expansions(
                self.generated_expansions.iter().copied(),
                || fpp_ast::scala_string::annotated_node(def),
            ),
            // A module that no translation unit of the pass defines: the
            // name is all that is known of it
            None => format!(
                "(List(),AstNode(DefModule({},List()),?),List())",
                stub.name.data
            ),
        }
    }
}

/// The stub of a module definition
impl From<&fpp_ast::DefModule> for DefModuleStub {
    fn from(value: &fpp_ast::DefModule) -> Self {
        Self {
            name: value.name.clone(),
            node_id: value.node_id,
        }
    }
}

/// A data structure that represents a definition
#[derive(Debug, PartialEq, Eq, Hash, Clone)]
pub enum Symbol {
    AbsType(Arc<fpp_ast::DefAbsType>),
    AliasType(Arc<fpp_ast::DefAliasType>),
    ArrayType(Arc<fpp_ast::DefArray>),
    VectorType(Arc<fpp_ast::DefVector>),
    Component(Arc<fpp_ast::DefComponent>),
    ComponentInstance(Arc<fpp_ast::DefComponentInstance>),
    Constant(Arc<fpp_ast::DefConstant>),
    EnumType(Arc<fpp_ast::DefEnum>),
    EnumConstant(Arc<fpp_ast::DefEnumConstant>),
    Interface(Arc<fpp_ast::DefInterface>),
    Module(Arc<DefModuleStub>),
    Port(Arc<fpp_ast::DefPort>),
    StateMachine(Arc<fpp_ast::DefStateMachine>),
    StructType(Arc<fpp_ast::DefStruct>),
    System(Arc<fpp_ast::DefSystem>),
    Template(Arc<fpp_ast::DefModuleTemplate>),
    Topology(Arc<fpp_ast::DefTopology>),
    /// A constant template parameter bound to a constant template argument
    TemplateConstantArg {
        param_def: Arc<fpp_ast::TemplateParamConstant>,
        value: Arc<fpp_ast::Expr>,
    },
    /// A type template parameter bound to a type template argument
    TemplateTypeArg {
        param_def: Arc<fpp_ast::TemplateParamType>,
        value: Arc<fpp_ast::TypeName>,
    },
    /// A port interface instance template parameter bound to a port interface
    /// instance template argument
    TemplateInterfaceArg {
        param_def: Arc<fpp_ast::TemplateParamInterface>,
        value: Arc<fpp_ast::QualIdent>,
    },
}

impl Symbol {
    /// The hash code of the symbol in the reference implementation
    /// (`Symbol.scala`): the structural hash of the case class of the same
    /// kind, which covers the syntax tree of the definition and the
    /// identifiers of its nodes. It decides the iteration order of the sets
    /// and maps of symbols of the reference (`fpp_scala::collections`).
    ///
    /// A module symbol holds no members here (see [`DefModuleStub`]), so its
    /// hash is not that of the reference. No output depends on the place of
    /// a module in a hashed collection.
    pub fn scala_hash(&self) -> i32 {
        use fpp_ast::scala_hash::{ScalaHash, annotated_node, node};
        use fpp_scala::hash::product_hash;
        let definition = |class: &str, node: i32| product_hash(class, &[node]);
        match self {
            Symbol::AbsType(d) => definition("AbsType", annotated_node(&**d)),
            Symbol::AliasType(d) => definition("AliasType", annotated_node(&**d)),
            Symbol::ArrayType(d) => definition("Array", annotated_node(&**d)),
            Symbol::VectorType(d) => definition("Vector", annotated_node(&**d)),
            Symbol::Component(d) => definition("Component", annotated_node(&**d)),
            Symbol::ComponentInstance(d) => definition("ComponentInstance", annotated_node(&**d)),
            Symbol::Constant(d) => definition("Constant", annotated_node(&**d)),
            Symbol::EnumType(d) => definition("Enum", annotated_node(&**d)),
            Symbol::EnumConstant(d) => definition("EnumConstant", annotated_node(&**d)),
            Symbol::Interface(d) => definition("Interface", annotated_node(&**d)),
            Symbol::Module(d) => definition("Module", fpp_ast::scala_hash::reference_id(d.node_id)),
            Symbol::Port(d) => definition("Port", annotated_node(&**d)),
            Symbol::StateMachine(d) => definition("StateMachine", annotated_node(&**d)),
            Symbol::StructType(d) => definition("Struct", annotated_node(&**d)),
            Symbol::System(d) => definition("System", annotated_node(&**d)),
            Symbol::Template(d) => definition("Template", annotated_node(&**d)),
            Symbol::Topology(d) => definition("Topology", annotated_node(&**d)),
            Symbol::TemplateConstantArg { param_def, value } => product_hash(
                "TemplateConstantArg",
                &[param_def.scala_hash(), node(&**value)],
            ),
            Symbol::TemplateTypeArg { param_def, value } => {
                product_hash("TemplateTypeArg", &[param_def.scala_hash(), node(&**value)])
            }
            Symbol::TemplateInterfaceArg { param_def, value } => product_hash(
                "TemplateInterfaceArg",
                &[param_def.scala_hash(), node(&**value)],
            ),
        }
    }

    /// The name of the case class of the symbol in the reference
    /// (`Symbol.scala`)
    pub fn scala_class(&self) -> &'static str {
        match self {
            Symbol::AbsType(_) => "AbsType",
            Symbol::AliasType(_) => "AliasType",
            Symbol::ArrayType(_) => "Array",
            Symbol::VectorType(_) => "Vector",
            Symbol::Component(_) => "Component",
            Symbol::ComponentInstance(_) => "ComponentInstance",
            Symbol::Constant(_) => "Constant",
            Symbol::EnumType(_) => "Enum",
            Symbol::EnumConstant(_) => "EnumConstant",
            Symbol::Interface(_) => "Interface",
            Symbol::Module(_) => "Module",
            Symbol::Port(_) => "Port",
            Symbol::StateMachine(_) => "StateMachine",
            Symbol::StructType(_) => "Struct",
            Symbol::System(_) => "System",
            Symbol::Template(_) => "Template",
            Symbol::Topology(_) => "Topology",
            Symbol::TemplateConstantArg { .. } => "TemplateConstantArg",
            Symbol::TemplateTypeArg { .. } => "TemplateTypeArg",
            Symbol::TemplateInterfaceArg { .. } => "TemplateInterfaceArg",
        }
    }

    /// The `toString` of the symbol in the reference: the case class of its
    /// kind, which prints the syntax tree of the definition. The reference
    /// prints it where it ends with an uncaught exception that names a
    /// symbol.
    ///
    /// A module symbol holds no members here (see [`DefModuleStub`]):
    /// `modules` gives the text of a module definition.
    pub fn scala_string(&self, modules: &ModuleDefs<'_>) -> String {
        use fpp_ast::scala_string::{ScalaString, annotated_node, node};
        let class = self.scala_class();
        let definition = match self {
            Symbol::AbsType(d) => annotated_node(&**d),
            Symbol::AliasType(d) => annotated_node(&**d),
            Symbol::ArrayType(d) => annotated_node(&**d),
            Symbol::VectorType(d) => annotated_node(&**d),
            Symbol::Component(d) => annotated_node(&**d),
            Symbol::ComponentInstance(d) => annotated_node(&**d),
            Symbol::Constant(d) => annotated_node(&**d),
            Symbol::EnumType(d) => annotated_node(&**d),
            Symbol::EnumConstant(d) => annotated_node(&**d),
            Symbol::Interface(d) => annotated_node(&**d),
            Symbol::Module(d) => modules.scala_string(d),
            Symbol::Port(d) => annotated_node(&**d),
            Symbol::StateMachine(d) => annotated_node(&**d),
            Symbol::StructType(d) => annotated_node(&**d),
            Symbol::System(d) => annotated_node(&**d),
            Symbol::Template(d) => annotated_node(&**d),
            Symbol::Topology(d) => annotated_node(&**d),
            Symbol::TemplateConstantArg { param_def, value } => {
                format!("{},{}", param_def.scala_string(), node(&**value))
            }
            Symbol::TemplateTypeArg { param_def, value } => {
                format!("{},{}", param_def.scala_string(), node(&**value))
            }
            Symbol::TemplateInterfaceArg { param_def, value } => {
                format!("{},{}", param_def.scala_string(), node(&**value))
            }
        };
        format!("{class}({definition})")
    }

    /// Gets the unqualified name of the symbol
    pub fn unqualified_name(&self) -> &str {
        &self.name().data
    }

    /// The qualified name of the symbol in an analysis.
    /// See [`Analysis::get_qualified_name`].
    pub fn qualified_name(&self, a: &Analysis) -> String {
        a.get_qualified_name(self)
    }

    /// The parent (enclosing) symbol of the symbol in an analysis, if any
    pub fn parent<'a>(&self, a: &'a Analysis) -> Option<&'a Symbol> {
        a.parent_symbol_map.get(self)
    }

    /// Whether the definition named by this symbol is a dictionary definition.
    pub fn is_dictionary_def(&self) -> bool {
        match self {
            Symbol::AliasType(def) => def.is_dictionary_def,
            Symbol::ArrayType(def) => def.is_dictionary_def,
            Symbol::VectorType(def) => def.is_dictionary_def,
            Symbol::Constant(def) => def.is_dictionary_def,
            Symbol::EnumType(def) => def.is_dictionary_def,
            Symbol::StructType(def) => def.is_dictionary_def,
            _ => false,
        }
    }

    /// Whether this is a template argument symbol: a template parameter bound
    /// to a template argument. It is not a global definition, so it has no
    /// qualified name.
    pub fn is_template_arg(&self) -> bool {
        matches!(
            self,
            Symbol::TemplateConstantArg { .. }
                | Symbol::TemplateTypeArg { .. }
                | Symbol::TemplateInterfaceArg { .. }
        )
    }

    /// Whether this is a port interface instance symbol
    pub fn is_interface_instance(&self) -> bool {
        matches!(
            self,
            Symbol::ComponentInstance(_)
                | Symbol::Topology(_)
                | Symbol::TemplateInterfaceArg { .. }
        )
    }
}

impl SymbolInterface for Symbol {
    fn node(&self) -> Node {
        match self {
            Symbol::AbsType(node) => node.node_id,
            Symbol::AliasType(node) => node.node_id,
            Symbol::ArrayType(node) => node.node_id,
            Symbol::VectorType(node) => node.node_id,
            Symbol::Component(node) => node.node_id,
            Symbol::ComponentInstance(node) => node.node_id,
            Symbol::Constant(node) => node.node_id,
            Symbol::EnumType(node) => node.node_id,
            Symbol::EnumConstant(node) => node.node_id,
            Symbol::Interface(node) => node.node_id,
            Symbol::Module(node) => node.node_id,
            Symbol::StateMachine(node) => node.node_id,
            Symbol::StructType(node) => node.node_id,
            Symbol::System(node) => node.node_id,
            Symbol::Template(node) => node.node_id,
            Symbol::Topology(node) => node.node_id,
            Symbol::Port(node) => node.node_id,
            // A bound template parameter is identified by the argument bound to
            // it, so that two expansions of the same template with different
            // arguments give distinct symbols
            Symbol::TemplateConstantArg { value, .. } => value.node_id,
            Symbol::TemplateTypeArg { value, .. } => value.node_id,
            Symbol::TemplateInterfaceArg { value, .. } => value.id(),
        }
    }

    fn name(&self) -> &fpp_ast::Name {
        match self {
            Symbol::AbsType(def) => &def.name,
            Symbol::AliasType(def) => &def.name,
            Symbol::ArrayType(def) => &def.name,
            Symbol::VectorType(def) => &def.name,
            Symbol::Component(def) => &def.name,
            Symbol::ComponentInstance(def) => &def.name,
            Symbol::Constant(def) => &def.name,
            Symbol::EnumType(def) => &def.name,
            Symbol::EnumConstant(def) => &def.name,
            Symbol::Interface(def) => &def.name,
            Symbol::Module(def) => &def.name,
            Symbol::StateMachine(def) => &def.name,
            Symbol::StructType(def) => &def.name,
            Symbol::System(def) => &def.name,
            Symbol::Template(def) => &def.name,
            Symbol::Topology(def) => &def.name,
            Symbol::Port(def) => &def.name,
            Symbol::TemplateConstantArg { param_def, .. } => &param_def.name,
            Symbol::TemplateTypeArg { param_def, .. } => &param_def.name,
            Symbol::TemplateInterfaceArg { param_def, .. } => &param_def.name,
        }
    }
}
