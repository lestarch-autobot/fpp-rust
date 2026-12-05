//! Utilities for constructing FPP ASTs: `XmlFppWriter.FppBuilder` of
//! `codegen/XmlFppWriter/XmlFppWriter.scala`.

use super::{Annotations, File, Result, construct_note, get_attribute_comment, get_attribute_opt};
use crate::java;
use crate::xml::Node;
use fpp_ast::{
    DefEnum, DefEnumConstant, DefModule, Expr, ExprKind, Ident, LitString, ModuleMember, Name,
    QualIdent, TypeName, TypeNameKind,
};
use std::cell::Cell;

thread_local! {
    /// The location and the node identifier that the nodes of a translated
    /// AST share, once made in the compiler context of the translation.
    static SHARED: Cell<Option<(fpp_core::Span, fpp_core::Node)>> = const { Cell::new(None) };
}

/// Forget the shared location and node identifier. They belong to the
/// compiler context in which they were made, so a translation starts and
/// ends with this.
pub fn forget_shared_node() {
    SHARED.set(None);
}

/// The location of every node of a translated AST (an empty source file),
/// and the identifier of every node without annotations.
fn shared() -> (fpp_core::Span, fpp_core::Node) {
    SHARED.get().unwrap_or_else(|| {
        let file = fpp_core::SourceFile::new("", String::new());
        let span = fpp_core::Span::new(file, 0, 0, None);
        let shared = (span, fpp_core::Node::new(span));
        SHARED.set(Some(shared));
        shared
    })
}

/// The AST node identifier of a node without annotations. The FPP writer
/// prints an AST without looking at its locations, and looks at the
/// identifier of a node for its annotations only, so these nodes share one:
/// a large document does not fill the compiler context.
pub fn node() -> fpp_core::Node {
    shared().1
}

/// A fresh AST node identifier with annotations.
pub fn annotated_node((pre, post): Annotations) -> fpp_core::Node {
    let node = fpp_core::Node::new(shared().0);
    fpp_core::Node::annotate(&node, pre, post);
    node
}

/// A definition name.
pub fn name(data: impl Into<String>) -> Name {
    let (node_id, data) = (node(), data.into());
    Name { node_id, data }
}

/// An identifier.
pub fn ident(data: impl Into<String>) -> Ident {
    let (node_id, data) = (node(), data.into());
    Ident { node_id, data }
}

/// An expression.
pub fn expr(kind: ExprKind) -> Expr {
    let node_id = node();
    Expr { node_id, kind }
}

/// An integer literal expression with the text `text`.
pub fn literal_int(text: String) -> Expr {
    expr(ExprKind::LiteralInt(text))
}

/// A string literal.
pub fn lit_string(data: impl Into<String>) -> LitString {
    LitString {
        node_id: node(),
        data: data.into(),
        inner_span: shared().0,
    }
}

/// A type name.
pub fn type_name(kind: TypeNameKind) -> TypeName {
    let node_id = node();
    TypeName { node_id, kind }
}

/// A module definition.
pub fn def_module(module_name: &str, members: Vec<ModuleMember>) -> DefModule {
    DefModule {
        node_id: node(),
        name: name(module_name),
        members,
    }
}

/// Translates a qualified identifier type.
pub fn translate_qual_ident_type(file: &File, xml_type: &str) -> Result<TypeName> {
    let qual_ident = translate_qual_ident(file, xml_type)?;
    Ok(type_name(TypeNameKind::QualIdent(qual_ident)))
}

/// Translates a qualified identifier.
pub fn translate_qual_ident(file: &File, xml_qid: &str) -> Result<QualIdent> {
    qual_ident(file, java::split(xml_qid, "::"))
}

/// The qualified identifier that has the given names. The reference fails
/// with an internal error if there is none.
pub fn qual_ident(file: &File, names: Vec<&str>) -> Result<QualIdent> {
    if names.is_empty() {
        return Err(file.semantic_error("internal error: node list should not be empty".into()));
    }
    Ok(QualIdent::from_node_list(
        names.into_iter().map(ident).collect(),
        false,
    ))
}

/// The conversions of a printf format, in the order in which the reference
/// replaces them. `None` stands for an optional precision (`.` and digits).
const CONVERSIONS: [(&[&str], Option<bool>, &str); 9] = [
    (&["ld", "d", "lu", "u", "s", "g", "llu", "lld"], None, ""),
    (&["c"], None, "c"),
    (&["o", "lo", "llo"], None, "o"),
    (&["x", "lx", "llx"], None, "x"),
    (&["e"], None, "e"),
    (&["f"], None, "f"),
    (&["e"], Some(true), "e"),
    (&["f"], Some(true), "f"),
    (&["g"], Some(true), "g"),
];

/// Replaces in `text` each `%`, optional precision and conversion of
/// `conversions` with `{`, the precision and `replacement`, then `}`.
fn replace_conversions(
    text: &str,
    conversions: &[&str],
    precision: bool,
    replacement: &str,
) -> String {
    let mut out = String::new();
    let mut rest = text;
    while let Some(index) = rest.find('%') {
        out.push_str(&rest[..index]);
        let after = &rest[index + 1..];
        let digits = if precision {
            let digits = after
                .strip_prefix('.')
                .map_or(0, |s| s.chars().take_while(char::is_ascii_digit).count());
            if digits == 0 { None } else { Some(digits + 1) }
        } else {
            Some(0)
        };
        let matched = digits.and_then(|digits| {
            let conversion = conversions
                .iter()
                .find(|conversion| after[digits..].starts_with(**conversion))?;
            Some((digits, conversion.len()))
        });
        match matched {
            Some((digits, length)) => {
                out.push('{');
                out.push_str(&after[..digits]);
                out.push_str(replacement);
                out.push('}');
                rest = &after[digits + length..];
            }
            None => {
                out.push('%');
                rest = after;
            }
        }
    }
    out.push_str(rest);
    out
}

/// Translates an XML format.
pub fn translate_format(xml_format: &str) -> Option<String> {
    let mut s = xml_format.replace('{', "{{").replace('}', "}}");
    for (conversions, precision, replacement) in CONVERSIONS {
        s = replace_conversions(&s, conversions, precision.is_some(), replacement);
    }
    if s.replace("%%", "").contains('%') {
        return None;
    }
    Some(s.replace("%%", "%"))
}

/// Translates an optional XML format. Returns the translated format and a
/// note.
pub fn translate_format_opt(xml_format: Option<&str>) -> (Option<String>, Vec<String>) {
    let fpp_format = xml_format.and_then(translate_format);
    let note = match (xml_format, &fpp_format) {
        (Some(xml_format), None) => vec![construct_note(&format!(
            "could not translate format string \"{xml_format}\""
        ))],
        _ => Vec::new(),
    };
    // Represent default format "{}" more succinctly as no format
    (fpp_format.filter(|format| format != "{}"), note)
}

/// Translates an optional integer attribute.
pub fn translate_integer_opt(xml_node: &Node, name: &str) -> Option<Expr> {
    get_attribute_opt(xml_node, name).map(literal_int)
}

/// Translates a value from XML to FPP.
pub fn translate_value(file: &File, xml_value: &str, tn: &TypeName) -> Result<Option<Expr>> {
    let kind = match (&tn.kind, xml_value) {
        (TypeNameKind::Integer(_), _) => ExprKind::LiteralInt(xml_value.to_string()),
        (TypeNameKind::Floating(_), _) => ExprKind::LiteralFloat(xml_value.to_string()),
        (TypeNameKind::Bool, "true") => ExprKind::LiteralBool(true),
        (TypeNameKind::Bool, "false") => ExprKind::LiteralBool(false),
        (TypeNameKind::String(_), _) => ExprKind::LiteralString(java::strip_quotes(xml_value)),
        _ => {
            let is_qual_ident = |c: char| c.is_ascii_alphanumeric() || c == '_' || c == ':';
            if !xml_value.chars().all(is_qual_ident) {
                // Not a qualified identifier -- don't translate
                return Ok(None);
            }
            // C++ qualified identifier. Translate to an FPP qualified identifier.
            let mut names = java::split(xml_value, "::").into_iter();
            // The reference fails to match a value that has only separators
            let Some(head) = names.next() else {
                return Err(file.semantic_error(
                    "scala.MatchError: List() (of class scala.collection.immutable.Nil$)".into(),
                ));
            };
            let first = ExprKind::Ident {
                value: head.to_string(),
                is_absolute: false,
            };
            return Ok(Some(names.fold(expr(first), |e, id| {
                expr(ExprKind::Dot {
                    e: Box::new(e),
                    id: ident(id),
                })
            })));
        }
    };
    Ok(Some(expr(kind)))
}

/// Translates an enum.
pub fn def_enum(file: &File, node: &Node, annotations: Annotations) -> Result<DefEnum> {
    let enum_name = file.get_attribute(node, "name")?;
    let constants = def_enum_constant_list(file, node)?;
    Ok(DefEnum {
        node_id: annotated_node(annotations),
        name: name(enum_name),
        type_name: None,
        constants,
        default: None,
        is_dictionary_def: false,
    })
}

/// Translates an enum if present in the node.
pub fn def_enum_opt(file: &File, node: &Node) -> Result<Option<DefEnum>> {
    file.get_single_child_opt(node, "enum")?
        .map(|enum_node| def_enum(file, enum_node, Annotations::default()))
        .transpose()
}

/// Translates a list of enum constant nodes. A constant without a value
/// gets the value after that of the constant before it.
pub fn def_enum_constant_list(file: &File, enum_node: &Node) -> Result<Vec<DefEnumConstant>> {
    let mut default_value = java::BigInt::zero();
    let mut constants = Vec::new();
    for node in enum_node.children_named("item") {
        let constant_name = file.get_attribute(node, "name")?;
        let value = file.get_integer_value_attribute(default_value, node)?;
        constants.push(DefEnumConstant {
            node_id: annotated_node((Vec::new(), get_attribute_comment(node))),
            name: name(constant_name),
            value: Some(literal_int(value.to_string())),
        });
        default_value = value.successor();
    }
    Ok(constants)
}

#[cfg(test)]
mod tests {
    use super::translate_format;

    #[test]
    fn formats() {
        let translate = |format: &str| translate_format(format);
        assert_eq!(translate("%d %lu %llu %s").as_deref(), Some("{} {} {} {}"));
        assert_eq!(translate("%c%o%lx%e%f").as_deref(), Some("{c}{o}{x}{e}{f}"));
        assert_eq!(
            translate("%.3f %.10e %.2g").as_deref(),
            Some("{.3f} {.10e} {.2g}")
        );
        assert_eq!(translate("{%d}%%").as_deref(), Some("{{{}}}%"));
        assert_eq!(translate("%lld%llo").as_deref(), Some("{}{o}"));
        assert_eq!(translate("%5d"), None);
        assert_eq!(translate("%.f"), None);
        assert_eq!(translate("%"), None);
        // The replacements run one after the other, as in the reference
        assert_eq!(translate("%%d"), None);
        assert_eq!(translate("%lf"), None);
    }
}
