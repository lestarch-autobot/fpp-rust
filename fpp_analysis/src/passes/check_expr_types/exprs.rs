//! The type of each kind of expression.

use super::CheckExprTypes;
use crate::Analysis;
use crate::analyzers::basic_use_analyzer::UseAnalysisPass;
use crate::errors::SemanticError;
use crate::semantics::{AnonArrayType, AnonStructType, Symbol, SymbolInterface, Type};
use fpp_ast::{
    Binop, Expr, FloatKind, Ident, Node, StructExprMember, TypeName, Visitable, Visitor,
};
use fpp_core::Spanned;
use std::ops::{ControlFlow, Deref};
use std::sync::Arc;

impl<'ast> CheckExprTypes<'ast> {
    /// Type a constant use, given the symbol that it refers to
    pub(super) fn constant_use_symbol(
        &self,
        a: &mut Analysis,
        node: &Expr,
        symbol: Symbol,
    ) -> ControlFlow<()> {
        match &symbol {
            // Constant symbol: visit the constant definition
            // to ensure it has a type
            Symbol::Constant(def) => {
                def.visit(a, self)?;
            }
            // Enum symbol: if this is in scope, then we are in
            // the enum definition, so it already has a type
            Symbol::EnumConstant(_) => {}
            // Template constant argument symbol
            Symbol::TemplateConstantArg { param_def, value } => {
                if !a.type_map.contains_key(&value.node_id) {
                    self.template_constant_arg(a, &symbol, param_def, value)?;
                }
            }
            // Invalid use of a symbol in an expression
            _ => {
                Analysis::invalid_symbol(&symbol, node.node_id, "not a constant symbol").emit();
                return ControlFlow::Break(());
            }
        }

        if let Some(t) = a.type_map.get(&symbol.node()).cloned() {
            a.assign_type(node.node_id, t);
        }
        ControlFlow::Continue(())
    }

    pub(super) fn expr_array_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        elts: &'ast [Expr],
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        // An element with no type failed to type check
        if elts.iter().any(|e| !a.type_map.contains_key(&e.node_id)) {
            a.skip("the type of an array element");
            return ControlFlow::Continue(());
        }
        let empty_list_error = SemanticError::EmptyArray { loc: node.span() };
        let ids: Vec<fpp_core::Node> = elts.iter().map(|e| e.node_id).collect();
        match a.common_type_of_nodes(&ids, empty_list_error) {
            Ok(t) => {
                a.assign_type(
                    node.node_id,
                    Arc::new(Type::AnonArray(AnonArrayType {
                        size: Some(elts.len()),
                        elt_type: t,
                    })),
                );
                ControlFlow::Continue(())
            }
            Err(err) => {
                err.emit();
                ControlFlow::Break(())
            }
        }
    }

    pub(super) fn expr_vector_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        elts: &'ast [Expr],
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        // An element with no type failed to type check
        if elts.iter().any(|e| !a.type_map.contains_key(&e.node_id)) {
            a.skip("the type of a vector element");
            return ControlFlow::Continue(());
        }
        match a.vector_expr_type(elts) {
            Ok(t) => {
                a.assign_type(node.node_id, Arc::new(Type::AnonVector(t)));
                ControlFlow::Continue(())
            }
            Err(err) => {
                err.emit();
                ControlFlow::Break(())
            }
        }
    }

    pub(super) fn expr_array_subscript_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e1: &'ast Expr,
        e2: &'ast Expr,
    ) -> ControlFlow<()> {
        // Visit e1 and check that it is an array before visiting e2
        e1.visit(a, self)?;
        let Some(t1) = a.type_map.get(&e1.node_id) else {
            a.skip("the type of an operand");
            return ControlFlow::Continue(());
        };
        let t1 = Type::underlying_type(t1);
        let elt_type = match (t1.as_anon_array(), t1.as_anon_vector()) {
            (Some(anon_array), _) => Ok(anon_array.elt_type.clone()),
            (_, Some(anon_vector)) => {
                (anon_vector.elt_type.clone()).ok_or_else(|| format!("{t1} has no element type"))
            }
            _ => Err(format!("{t1} is not an array type")),
        };
        let elt_type = match elt_type {
            Ok(elt_type) => elt_type,
            Err(msg) => {
                SemanticError::InvalidType {
                    loc: e1.span(),
                    msg,
                    notes: vec![],
                }
                .emit();
                return ControlFlow::Break(());
            }
        };

        e2.visit(a, self)?;
        if !a.type_map.contains_key(&e2.node_id) {
            a.skip("the type of an operand");
            return ControlFlow::Continue(());
        }
        if Self::emit_error(Self::convert_node_to_numeric(a, e2)).is_some() {
            a.assign_type(node.node_id, elt_type);
        }
        ControlFlow::Continue(())
    }

    pub(super) fn expr_binop_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e1: &'ast Expr,
        op: &Binop,
        e2: &'ast Expr,
    ) -> ControlFlow<()> {
        let loc = node.span();
        self.super_visit(a, Node::Expr(node))?;
        // An operand with no type failed to type check
        if !a.type_map.contains_key(&e1.node_id) || !a.type_map.contains_key(&e2.node_id) {
            a.skip("the type of an operand");
            return ControlFlow::Continue(());
        }
        let t = match op {
            Binop::LShift | Binop::RShift => {
                // Shift operation is special, for this we independently check
                // for both operands to be integer
                let ok1 = Self::emit_error(Self::check_integer_or_enum_type(a, e1));
                let ok2 = Self::emit_error(Self::check_integer_or_enum_type(a, e2));
                match (ok1, ok2) {
                    (Some(()), Some(())) => Some(Arc::new(Type::Integer)),
                    _ => None,
                }
            }
            _ => {
                let t = match a.common_type_of_node_pair(e1.node_id, e2.node_id, loc) {
                    Ok(t) => t,
                    Err(err) => {
                        err.emit();
                        return ControlFlow::Break(());
                    }
                };
                // The reference checks that the common type converts to a
                // numeric type, or for addition to a string type, and gives
                // the expression the common type itself: `E.A + E.B` has
                // the type `E` (`CheckExprTypes.exprBinopNode`)
                Self::emit_error(match op {
                    Binop::Add => Self::convert_to_numeric_or_string(loc, &t),
                    _ => Self::convert_to_numeric(loc, &t),
                })
                .map(|_| t)
            }
        };
        if let Some(t) = t {
            a.assign_type(node.node_id, t);
        }
        ControlFlow::Continue(())
    }

    pub(super) fn expr_literal_bool_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
    ) -> ControlFlow<()> {
        a.assign_type(node.node_id, Arc::new(Type::Boolean));
        ControlFlow::Continue(())
    }

    pub(super) fn expr_literal_float_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
    ) -> ControlFlow<()> {
        a.assign_type(node.node_id, Arc::new(Type::Float(FloatKind::F64)));
        ControlFlow::Continue(())
    }

    pub(super) fn expr_literal_int_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
    ) -> ControlFlow<()> {
        a.assign_type(node.node_id, Arc::new(Type::Integer));
        ControlFlow::Continue(())
    }

    pub(super) fn expr_literal_string_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
    ) -> ControlFlow<()> {
        a.assign_type(node.node_id, Arc::new(Type::String(None)));
        ControlFlow::Continue(())
    }

    pub(super) fn expr_paren_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e: &'ast Expr,
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        if let Some(t) = a.type_map.get(&e.node_id).cloned() {
            a.assign_type(node.node_id, t);
        }
        ControlFlow::Continue(())
    }

    pub(super) fn expr_size_of_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        type_name: &'ast TypeName,
    ) -> ControlFlow<()> {
        if let Some(t) = a.type_map.get(&type_name.node_id)
            && !a.is_unknown_type(t)
        {
            let msg = format!("size of type {} is not known in the model", t);
            let result = a.check_displayable_type(type_name.node_id, type_name.span(), &msg);
            if Self::emit_error(result).is_none() {
                a.early();
                return ControlFlow::Continue(());
            }
        }
        self.super_visit(a, Node::Expr(node))?;
        a.assign_type(node.node_id, Arc::new(Type::Integer));
        ControlFlow::Continue(())
    }

    pub(super) fn expr_struct_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        members: &'ast [StructExprMember],
    ) -> ControlFlow<()> {
        fn get_name(member: &StructExprMember) -> &str {
            &member.name.data
        }
        let no_duplicates = Self::emit_error(Analysis::check_for_duplicate_struct_member(
            get_name, members,
        ));
        self.super_visit(a, Node::Expr(node))?;
        if no_duplicates.is_none() {
            a.early();
            return ControlFlow::Continue(());
        }
        let mut struct_members = Vec::with_capacity(members.len());
        for member in members {
            match a.type_map.get(&member.value.node_id) {
                Some(t) => struct_members.push((member.name.data.clone(), t.clone())),
                // A member with no type failed to type check
                None => {
                    a.skip("the type of a struct member");
                    return ControlFlow::Continue(());
                }
            }
        }
        a.assign_type(
            node.node_id,
            Arc::new(Type::AnonStruct(AnonStructType {
                members: struct_members,
            })),
        );
        ControlFlow::Continue(())
    }

    pub(super) fn expr_unop_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e: &'ast Expr,
    ) -> ControlFlow<()> {
        let loc = node.span();
        self.super_visit(a, Node::Expr(node))?;
        if let Some(t1) = a.type_map.get(&e.node_id)
            && let Some(t) = Self::emit_error(Self::convert_to_numeric(loc, t1))
        {
            a.assign_type(node.node_id, t);
        }
        ControlFlow::Continue(())
    }

    pub(super) fn expr_dot_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e: &'ast Expr,
        id: &'ast Ident,
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;

        // Type for this entire dot expression is already resolved
        // This means it's actually a _use_ of some sort of symbol (constant/enum constant)
        // We can just use the type that was already resolved
        if a.type_map.contains_key(&node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }

        // A dot expression that is a use is a constant use, which
        // constant_use has typed; one with no type is a use of a constant
        // whose definition failed to type check
        if a.use_def_map.contains_key(&node.node_id) {
            a.skip("the type of a constant that is used");
            return ControlFlow::Continue(());
        }

        // The type was not resolved, this is some sort of member selection
        // Look at the left-hand side of the dot expression to determine the type
        let Some(e_type) = a.type_map.get(&e.node_id) else {
            a.skip("the type of the expression of a member selection");
            return ControlFlow::Continue(());
        };
        let result = match Type::underlying_type(e_type).deref() {
            Type::Struct(struct_type) => match struct_type.anon_struct.get_member(&id.data) {
                Some(t) => Ok(t.clone()),
                None => Err(SemanticError::InvalidStructMember {
                    member_name: id.data.clone(),
                    loc: id.span(),
                    struct_type_name: struct_type.node.name.data.clone(),
                    def_loc: struct_type.node.span(),
                }),
            },
            Type::AnonStruct(anon_struct) => match anon_struct.get_member(&id.data) {
                Some(t) => Ok(t.clone()),
                None => {
                    let def_loc = a.use_def_map.get(&e.node_id).map(|s| s.node().span());
                    let error = SemanticError::InvalidAnonStructMember {
                        member_name: id.data.clone(),
                        loc: id.span(),
                        def_loc,
                    };
                    // The reference reads the location of the definition
                    // with `a.useDefMap(e.e.id)`, which has no entry when
                    // the struct value is not a use of a constant
                    Err(match def_loc {
                        Some(_) => error,
                        None => error.reference_exception(format!(
                            "java.util.NoSuchElementException: key not found: {}",
                            fpp_ast::scala_hash::reference_id(e.node_id)
                        )),
                    })
                }
            },
            t => Err(SemanticError::InvalidTypeForMemberSelection {
                member_name: id.data.clone(),
                loc: id.span(),
                type_name: t.to_string(),
            }),
        };
        match result {
            Ok(t) => {
                a.assign_type(node.node_id, t);
                ControlFlow::Continue(())
            }
            // `CheckUses` reported a member of an enumerated constant
            Err(_) if matches!(a.use_def_map.get(&e.node_id), Some(Symbol::EnumConstant(_))) => {
                ControlFlow::Break(())
            }
            Err(err) => {
                err.emit();
                ControlFlow::Break(())
            }
        }
    }
}
