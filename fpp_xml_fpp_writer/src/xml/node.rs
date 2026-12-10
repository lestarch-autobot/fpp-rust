//! The XML tree that `scala.xml` builds, and the queries of the reference on it.
//!
//! The reference tool reads a document with `scala.xml.XML.loadFile` and
//! observes it through `Node.label`, `Node.attribute`, `Node.child`,
//! `Node.text`, `\` and `Node.toString`. This module reproduces these: the text
//! of `toString` reaches error messages and generated annotations.

use std::fmt::{self, Write};

/// A node of an XML document.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Node {
    /// An element, boxed so that the many text nodes of a large document
    /// stay small
    Elem(Box<Elem>),
    /// Character data: adjacent text, character references and entities
    Text(Box<str>),
    /// A CDATA section
    PcData(Box<str>),
    /// A comment
    Comment(Box<str>),
    /// A processing instruction
    ProcInstr(Box<ProcInstr>),
}

/// A processing instruction.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ProcInstr {
    /// The target
    pub target: Box<str>,
    /// The data: empty if there is none
    pub data: Box<str>,
}

/// The namespace that the prefix `xml` always has.
const XML_NAMESPACE: &str = "http://www.w3.org/XML/1998/namespace";

/// An XML element. A large document has one for each of its many small
/// elements: the texts are `Box<str>` (two words, not three), and the
/// reader gives the lists no more room than they need.
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Elem {
    /// The part of the name before the first `:`, if any
    pub prefix: Option<Box<str>>,
    /// The name without the prefix
    pub label: Box<str>,
    /// The attributes that are not namespace declarations, in document order
    pub attributes: Vec<Attribute>,
    /// The namespace declarations (`xmlns`, `xmlns:prefix`), in document order
    pub namespaces: Vec<Namespace>,
    /// The namespace declarations of the ancestors, the nearest ancestor first
    pub scope: Vec<Namespace>,
    /// The children, in document order
    pub children: Vec<Node>,
}

/// An attribute of an element.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Attribute {
    /// The part of the name before the first `:`, if any
    pub prefix: Option<Box<str>>,
    /// The name without the prefix
    pub key: Box<str>,
    /// The normalized value
    pub value: Box<str>,
}

/// A namespace declaration of an element.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Namespace {
    /// The declared prefix: `None` for the default namespace
    pub prefix: Option<String>,
    /// The namespace name
    pub uri: String,
}

/// Split a name at its first `:` into prefix and local name.
pub fn split_name(name: &str) -> (Option<Box<str>>, Box<str>) {
    match name.split_once(':') {
        Some((prefix, local)) => (Some(prefix.into()), local.into()),
        None => (None, name.into()),
    }
}

/// Escape text as `scala.xml.Utility.escape` does. It drops the control
/// characters other than tab, line feed and carriage return.
pub fn escape(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for c in text.chars() {
        match c {
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '&' => out.push_str("&amp;"),
            '"' => out.push_str("&quot;"),
            '\n' | '\r' | '\t' => out.push(c),
            c if c >= ' ' => out.push(c),
            _ => {}
        }
    }
    out
}

impl Node {
    /// The children of the node: none unless it is an element.
    pub fn children(&self) -> &[Node] {
        match self {
            Node::Elem(elem) => &elem.children,
            _ => &[],
        }
    }

    /// The child elements labeled `name`: `node \ name`.
    pub fn children_named(&self, name: &str) -> impl Iterator<Item = &Node> + use<'_> {
        let name = name.to_string();
        self.children()
            .iter()
            .filter(move |child| matches!(child, Node::Elem(elem) if *elem.label == *name))
    }

    /// The text of the node, as `Node.text` gives it.
    pub fn text(&self) -> String {
        match self {
            Node::Elem(elem) => elem.text(),
            Node::Text(text) | Node::PcData(text) => text.to_string(),
            Node::Comment(_) | Node::ProcInstr(_) => String::new(),
        }
    }
}

impl Elem {
    /// The value of the unprefixed attribute `name`, escaped: what
    /// `node.attribute(name).map(_.toList.head.toString)` gives.
    pub fn attribute(&self, name: &str) -> Option<String> {
        self.attributes
            .iter()
            .find(|attribute| attribute.prefix.is_none() && &*attribute.key == name)
            .map(|attribute| escape(&attribute.value))
    }

    /// The concatenated text of the descendants: `node.text`.
    pub fn text(&self) -> String {
        self.children.iter().map(Node::text).collect()
    }

    /// The URI that the namespace declarations in scope give `prefix`. An
    /// empty URI undeclares the prefix.
    fn uri(&self, prefix: &str) -> Option<&str> {
        if prefix == "xml" {
            return Some(XML_NAMESPACE);
        }
        self.bindings()
            .find(|namespace| namespace.prefix.as_deref() == Some(prefix))
            .map(|namespace| namespace.uri.as_str())
            .filter(|uri| !uri.is_empty())
    }

    /// The namespace declarations in scope, the nearest first.
    fn bindings(&self) -> impl Iterator<Item = &Namespace> {
        self.namespaces.iter().chain(&self.scope)
    }

    /// Drops the attributes that repeat the universal name of an attribute
    /// before them, as `MetaData.normalize` does: the universal name of a
    /// prefixed attribute is the URI of the prefix (`null` if there is
    /// none) followed by the key.
    pub fn normalize_attributes(&mut self) {
        if self.attributes.iter().all(|a| a.prefix.is_none()) {
            // The reader has rejected a repeated name
            return;
        }
        let mut seen: Vec<String> = Vec::new();
        let mut keep = Vec::new();
        for attribute in &self.attributes {
            let universal = match &attribute.prefix {
                Some(prefix) => format!("{}{}", self.uri(prefix).unwrap_or("null"), attribute.key),
                None => attribute.key.to_string(),
            };
            keep.push(!seen.contains(&universal));
            seen.push(universal);
        }
        let mut keep = keep.into_iter();
        self.attributes.retain(|_| keep.next().unwrap_or(true));
    }

    /// The namespace declarations that `toString` writes for the element
    /// when it is not inside another one: all that are in scope. If a prefix
    /// is declared again, `NamespaceBinding.shadowRedefined` reorders them.
    fn standalone_namespaces(&self) -> Vec<&Namespace> {
        let chain: Vec<&Namespace> = self.bindings().collect();
        let redefined = chain
            .iter()
            .enumerate()
            .any(|(i, a)| chain[..i].iter().any(|b| a.prefix == b.prefix));
        if !redefined {
            return chain;
        }
        let mut result: Vec<&Namespace> = Vec::new();
        for namespace in chain.iter().rev() {
            if result.iter().all(|other| other.prefix != namespace.prefix) {
                // The nearest declaration of the prefix gives the URI
                let nearest = chain.iter().find(|other| other.prefix == namespace.prefix);
                result.push(nearest.unwrap_or(namespace));
            }
        }
        result
    }

    /// Writes the element as `toString` does, with the given namespace
    /// declarations.
    fn write(&self, f: &mut fmt::Formatter<'_>, namespaces: &[&Namespace]) -> fmt::Result {
        f.write_char('<')?;
        self.write_name(f)?;
        for attribute in &self.attributes {
            f.write_char(' ')?;
            if let Some(prefix) = &attribute.prefix {
                write!(f, "{prefix}:")?;
            }
            write!(f, "{}=\"{}\"", attribute.key, escape(&attribute.value))?;
        }
        for namespace in namespaces {
            f.write_str(" xmlns")?;
            if let Some(prefix) = &namespace.prefix {
                write!(f, ":{prefix}")?;
            }
            write!(f, "=\"{}\"", namespace.uri)?;
        }
        if self.children.is_empty() {
            return f.write_str("/>");
        }
        f.write_char('>')?;
        // scala.xml separates the children with spaces if all of them are
        // atoms that are not text: here, CDATA sections
        let sections_only = self
            .children
            .iter()
            .all(|child| matches!(child, Node::PcData(_)));
        for (index, child) in self.children.iter().enumerate() {
            if sections_only && index > 0 {
                f.write_char(' ')?;
            }
            match child {
                Node::Elem(elem) => {
                    elem.write(f, &elem.namespaces.iter().collect::<Vec<_>>())?;
                }
                _ => fmt::Display::fmt(child, f)?,
            }
        }
        f.write_str("</")?;
        self.write_name(f)?;
        f.write_char('>')
    }

    fn write_name(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        if let Some(prefix) = &self.prefix {
            write!(f, "{prefix}:")?;
        }
        f.write_str(&self.label)
    }
}

/// Writes the element as `Node.toString` does.
impl fmt::Display for Elem {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        self.write(f, &self.standalone_namespaces())
    }
}

/// Writes the node as `Node.toString` does.
impl fmt::Display for Node {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Node::Elem(elem) => elem.fmt(f),
            Node::Text(text) => f.write_str(&escape(text)),
            Node::PcData(data) => {
                write!(f, "<![CDATA[{}]]>", data.replace("]]>", "]]]]><![CDATA[>"))
            }
            Node::Comment(text) => write!(f, "<!--{text}-->"),
            Node::ProcInstr(instruction) if instruction.data.is_empty() => {
                write!(f, "<?{}?>", instruction.target)
            }
            Node::ProcInstr(instruction) => {
                write!(f, "<?{} {}?>", instruction.target, instruction.data)
            }
        }
    }
}
