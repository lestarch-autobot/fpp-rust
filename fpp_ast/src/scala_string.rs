//! `toString` of values of the Scala syntax tree (`ast/Ast.scala`,
//! `ast/AstNode.scala`).
//!
//! The reference prints a case class as its name and its fields in
//! parentheses. The text reaches the user where the reference ends with an
//! uncaught `NoSuchElementException` whose key is a symbol: a member of an
//! enumerated constant, `E.A.x`.

use crate::scala_hash::reference_id;
use crate::*;
use fpp_core::Annotated;

/// `Annotated[AstNode[DefEnumConstant]]`: the tuple `(pre, node, post)`
pub fn annotated_def_enum_constant(def: &DefEnumConstant) -> String {
    let annotation = |lines: Vec<String>| format!("List({})", lines.join(", "));
    let value = match &def.value {
        Some(value) => format!("Some({})", node(value.id(), expr(value))),
        None => "None".to_string(),
    };
    format!(
        "({},{},{})",
        annotation(def.node_id.pre_annotation()),
        node(
            def.node_id,
            format!("DefEnumConstant({},{value})", def.name.data)
        ),
        annotation(def.node_id.post_annotation()),
    )
}

/// `AstNode(data, id)`
fn node(id: fpp_core::Node, data: String) -> String {
    format!("AstNode({data},{})", reference_id(id))
}

fn expr_node(e: &Expr) -> String {
    node(e.id(), expr(e))
}

fn list(elements: impl Iterator<Item = String>) -> String {
    format!("List({})", elements.collect::<Vec<_>>().join(", "))
}

fn expr(e: &Expr) -> String {
    match &e.kind {
        ExprKind::Array(elts) => format!("ExprArray({})", list(elts.iter().map(expr_node))),
        ExprKind::ArraySubscript { e1, e2 } => {
            format!("ExprArraySubscript({},{})", expr_node(e1), expr_node(e2))
        }
        ExprKind::Binop { left, op, right } => {
            format!("ExprBinop({},{op},{})", expr_node(left), expr_node(right))
        }
        ExprKind::Dot { e, id } => {
            format!(
                "ExprDot({},{})",
                expr_node(e),
                node(id.id(), id.data.clone())
            )
        }
        ExprKind::Ident { value, is_absolute } => format!("ExprIdent({value},{is_absolute})"),
        ExprKind::LiteralBool(value) => format!("ExprLiteralBool({value})"),
        ExprKind::LiteralInt(value) => format!("ExprLiteralInt({value})"),
        ExprKind::LiteralFloat(value) => format!("ExprLiteralFloat({value})"),
        ExprKind::LiteralString(value) => format!("ExprLiteralString({value})"),
        ExprKind::Paren(e) => format!("ExprParen({})", expr_node(e)),
        ExprKind::SizeOf(type_name) => {
            format!(
                "ExprSizeOf({})",
                node(type_name.id(), self::type_name(type_name))
            )
        }
        ExprKind::Struct(members) => {
            let member = |m: &StructExprMember| {
                let data = format!("StructMember({},{})", m.name.data, expr_node(&m.value));
                node(m.id(), data)
            };
            format!("ExprStruct({})", list(members.iter().map(member)))
        }
        ExprKind::Unop { op: Unop::Minus, e } => format!("ExprUnop(-,{})", expr_node(e)),
    }
}

fn type_name(t: &TypeName) -> String {
    match &t.kind {
        TypeNameKind::Bool => "TypeNameBool".to_string(),
        TypeNameKind::Floating(name) => format!("TypeNameFloat({name})"),
        TypeNameKind::Integer(name) => format!("TypeNameInt({name})"),
        TypeNameKind::QualIdent(name) => {
            format!("TypeNameQualIdent({})", node(name.id(), qual_ident(name)))
        }
        TypeNameKind::String(None) => "TypeNameString(None)".to_string(),
        TypeNameKind::String(Some(size)) => format!("TypeNameString(Some({}))", expr_node(size)),
    }
}

fn qual_ident(q: &QualIdent) -> String {
    match q {
        QualIdent::Unqualified(q) => format!("Unqualified({},{})", q.name.data, q.is_absolute),
        QualIdent::Qualified(q) => format!(
            "Qualified({},{})",
            node(q.qualifier.id(), qual_ident(&q.qualifier)),
            node(q.name.id(), q.name.data.clone())
        ),
    }
}
