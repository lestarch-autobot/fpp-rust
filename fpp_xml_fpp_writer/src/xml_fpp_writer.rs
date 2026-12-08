//! The F Prime XML to FPP translator behind `fpp-from-xml`.
//!
//! Ports `codegen/XmlFppWriter/XmlFppWriter.scala`: the XML file with its
//! queries and errors, and the dispatch on the type of the root element.

use crate::java;
use crate::xml::{Elem, Node};
use fpp_ast::{FloatKind, IntegerKind, ModuleMember, TransUnit, TypeName, TypeNameKind};
use fpp_codegen::Line;

pub mod fpp_builder;

/// Why the translation of an XML file stops.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Error {
    /// A semantic error in an XML file.
    Semantic {
        /// The name of the file
        file: String,
        /// The message
        message: String,
    },
    /// The reference ends here with an uncaught exception of the Java
    /// runtime, given by its class and message: it names no file.
    UncaughtException(String),
}

/// The result of a translation step.
pub type Result<T> = std::result::Result<T, Error>;

/// The annotations before and after an AST node.
pub type Annotations = (Vec<String>, Vec<String>);

/// An F Prime XML file.
pub struct File {
    /// The file name
    pub name: String,
    /// The root element
    pub elem: Node,
}

impl File {
    /// An XML file named `name` with the root element `elem`.
    pub fn new(name: String, elem: Elem) -> File {
        let elem = Node::Elem(Box::new(elem));
        File { name, elem }
    }

    /// Constructs a semantic error with the given message.
    pub fn semantic_error(&self, message: String) -> Error {
        let file = self.name.clone();
        Error::Semantic { file, message }
    }

    /// Gets an attribute from a node, returning an error if it is not there.
    pub fn get_attribute(&self, node: &Node, name: &str) -> Result<String> {
        get_attribute_opt(node, name)
            .ok_or_else(|| self.semantic_error(format!("missing attribute {name} for node {node}")))
    }

    /// Gets a comment from a node, returning an empty list if it is not there.
    pub fn get_comment(&self, node: &Node) -> Result<Vec<String>> {
        let Some(child) = self.get_single_child_opt(node, "comment")? else {
            return Ok(Vec::new());
        };
        let lines: Vec<String> = child
            .children()
            .iter()
            .flat_map(|child| java::trimmed_lines(&child.to_string()))
            .collect();
        let first = lines.iter().position(|line| !line.is_empty());
        let last = lines.iter().rposition(|line| !line.is_empty());
        Ok(match (first, last) {
            (Some(first), Some(last)) => lines[first..=last].to_vec(),
            _ => Vec::new(),
        })
    }

    /// Gets the integer value attribute from a node.
    pub fn get_integer_value_attribute(
        &self,
        default_value: java::BigInt,
        node: &Node,
    ) -> Result<java::BigInt> {
        match get_attribute_opt(node, "value") {
            Some(value) => java::BigInt::parse(&value).ok_or_else(|| {
                self.semantic_error(format!("invalid value {value} for node {node}"))
            }),
            None => Ok(default_value),
        }
    }

    /// Gets a single named child from a node, returning an error if it is not
    /// there.
    pub fn get_single_child<'a>(&self, node: &'a Node, name: &str) -> Result<&'a Node> {
        self.get_single_child_opt(node, name)?
            .ok_or_else(|| self.semantic_error(format!("missing child {name} for node {node}")))
    }

    /// Gets an optional single named child from a node.
    pub fn get_single_child_opt<'a>(&self, node: &'a Node, name: &str) -> Result<Option<&'a Node>> {
        let mut children = node.children_named(name);
        match (children.next(), children.next()) {
            (child, None) => Ok(child),
            _ => Err(self.semantic_error(format!("multiple child nodes {name} for node {node}"))),
        }
    }

    /// Gets the unique child of a node.
    pub fn get_unique_child<'a>(&self, node: &'a Node) -> Result<&'a Node> {
        match node.children() {
            [] => Err(self.semantic_error(format!("missing child for node {node}"))),
            [child] => Ok(child),
            _ => Err(self.semantic_error(format!("too many children of node {node}"))),
        }
    }

    /// Reports an invalid attribute.
    pub fn invalid_attribute(&self, name: &str, node: &Node) -> Error {
        self.semantic_error(format!("invalid attribute {name} in node {node}"))
    }

    /// Translates an integer attribute.
    pub fn translate_integer(&self, node: &Node, name: &str) -> Result<fpp_ast::Expr> {
        self.get_attribute(node, name).map(fpp_builder::literal_int)
    }

    /// Translates an XML type to an FPP type name. `xml_type` is the name of
    /// the type in `node`.
    pub fn translate_type(&self, xml_type: &str, node: &Node) -> Result<TypeName> {
        let kind = match xml_type {
            "I16" => TypeNameKind::Integer(IntegerKind::I16),
            "I32" => TypeNameKind::Integer(IntegerKind::I32),
            "I64" => TypeNameKind::Integer(IntegerKind::I64),
            "I8" => TypeNameKind::Integer(IntegerKind::I8),
            "F32" => TypeNameKind::Floating(FloatKind::F32),
            "F64" => TypeNameKind::Floating(FloatKind::F64),
            "U16" => TypeNameKind::Integer(IntegerKind::U16),
            "U32" => TypeNameKind::Integer(IntegerKind::U32),
            "U64" => TypeNameKind::Integer(IntegerKind::U64),
            "U8" => TypeNameKind::Integer(IntegerKind::U8),
            "bool" => TypeNameKind::Bool,
            "ENUM" => {
                let enumeration = self.get_single_child(node, "enum")?;
                let name = self.get_attribute(enumeration, "name")?;
                return fpp_builder::translate_qual_ident_type(&name);
            }
            "string" => {
                TypeNameKind::String(get_attribute_opt(node, "size").map(fpp_builder::literal_int))
            }
            _ => return fpp_builder::translate_qual_ident_type(xml_type),
        };
        Ok(fpp_builder::type_name(kind))
    }

    /// Writes a file as lines.
    pub fn write(&self) -> Result<Vec<Line>> {
        use crate::component_xml_fpp_writer as component;
        let label = match &self.elem {
            Node::Elem(elem) => elem.label.as_str(),
            _ => "",
        };
        let imported = |member_generator| {
            let members = component::write_imported_file(self, &member_generator)?;
            Ok(Line::blank_separated(
                fpp_fpp_writer::fpp_writer::component_member,
                &members,
            ))
        };
        let members = match label {
            "array" => crate::array_xml_fpp_writer::write_file(self),
            "assembly" => crate::topology_xml_fpp_writer::write_file(self),
            "commands" => return imported(component::COMMAND),
            "component" => component::write_component_file(self),
            "enum" => crate::enum_xml_fpp_writer::write_file(self),
            "events" => return imported(component::EVENT),
            "interface" => crate::port_xml_fpp_writer::write_file(self),
            "internal_interfaces" => return imported(component::INTERNAL_PORT),
            "packets" => {
                let member = crate::tlm_packet_set_xml_fpp_writer::write_file(self)?;
                return Ok(fpp_fpp_writer::fpp_writer::topology_member(&member));
            }
            "parameters" => return imported(component::PARAM),
            "ports" => return imported(component::PORT),
            "serializable" => crate::struct_xml_fpp_writer::write_file(self),
            "telemetry" => return imported(component::TLM_CHANNEL),
            _ => Err(self.semantic_error(format!("invalid element type {label}"))),
        }?;
        Ok(fpp_fpp_writer::fpp_writer::trans_unit(&TransUnit(members)))
    }
}

/// Constructs a translator note.
pub fn construct_note(s: &str) -> String {
    format!("FPP from XML: {s}")
}

/// Gets an attribute comment.
pub fn get_attribute_comment(node: &Node) -> Vec<String> {
    get_attribute_opt(node, "comment").map_or_else(Vec::new, |s| java::trimmed_lines(&s))
}

/// Gets an attribute namespace.
pub fn get_attribute_namespace(node: &Node) -> Vec<String> {
    get_attribute_opt(node, "namespace").map_or_else(Vec::new, |s| {
        java::split(&s, "::")
            .into_iter()
            .map(str::to_string)
            .collect()
    })
}

/// Gets an optional attribute.
pub fn get_attribute_opt(node: &Node, name: &str) -> Option<String> {
    match node {
        Node::Elem(elem) => elem.attribute(name),
        _ => None,
    }
}

/// Writes a file list: the translations of the files, separated by blank
/// lines.
pub fn write_file_list(files: &[File]) -> Result<Vec<Line>> {
    fpp_builder::forget_shared_node();
    let files = files.iter().map(File::write).collect::<Result<Vec<_>>>();
    fpp_builder::forget_shared_node();
    let files: Vec<Vec<Line>> = files?;
    Ok(Line::blank_separated(Clone::clone, &files))
}

/// Builds the members of a translation unit from module members: the members
/// themselves, or the modules that the namespace of `file` names around them.
pub fn tu_member_list(members: Vec<ModuleMember>, file: &File) -> Vec<ModuleMember> {
    let module_names = get_attribute_namespace(&file.elem);
    if module_names.is_empty() {
        return members;
    }
    module_names.iter().rev().fold(members, |members, name| {
        vec![ModuleMember::DefModule(fpp_builder::def_module(
            name, members,
        ))]
    })
}
