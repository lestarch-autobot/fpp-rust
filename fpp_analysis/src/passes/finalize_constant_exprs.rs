use crate::Analysis;
use crate::analyzers::analyzer::Analyzer;
use crate::analyzers::basic_use_analyzer::{UseAnalysisPass, visit_template_arg};
use crate::analyzers::use_analyzer::UseAnalyzer;
use crate::errors::SemanticError;
use crate::semantics::{
    AnonArrayType, AnonArrayValue, AnonStructType, AnonStructValue, ArrayValue, IntegerValue,
    PrimitiveIntegerValue, QualifiedName, StructValue, Symbol, SymbolInterface, Type, Value,
};
use fpp_ast::{DefConstant, Expr, ExprKind, Node, Visitable, Visitor};
use fpp_core::Spanned;
use num_traits::{Signed, ToPrimitive};
use std::cell::{Cell, RefCell};
use std::collections::HashSet;
use std::ops::{ControlFlow, Deref};
use std::sync::Arc;

/// Finalize constant expressions.
///
/// Recompute the types and values of constant expressions, using the finalized
/// type definitions. Doing this fills in any missing anonymous array sizes and
/// updates any type or value that depends on a finalized type definition.
pub struct FinalizeConstantExprs<'ast> {
    super_: UseAnalyzer<'ast, Self>,
    /// The constant definitions that are finalized. Every use of a constant
    /// visits its definition; without this set a chain of constants that
    /// each use the previous one takes quadratic time.
    finalized_constants: RefCell<HashSet<fpp_core::Node>>,
    /// Set while visiting an alias type definition. The size expression of
    /// `string size e` there is not checked for its type (see
    /// `CheckExprTypes::visit_def_alias_type`), so its parts have a type only
    /// where this pass assigns one, and the reference throws where it reads
    /// the type of a part that has none.
    in_alias: Cell<bool>,
}

impl<'ast> Default for FinalizeConstantExprs<'ast> {
    fn default() -> Self {
        Self::new()
    }
}

impl<'ast> FinalizeConstantExprs<'ast> {
    pub fn new() -> FinalizeConstantExprs<'ast> {
        Self {
            super_: UseAnalyzer::new(),
            finalized_constants: RefCell::default(),
            in_alias: Cell::new(false),
        }
    }

    /// `a.typeMap(node.id)` of the reference for a part of the size
    /// expression of an alias type that has no type: the exception that
    /// `Map.apply` throws
    fn check_alias_type(&self, a: &Analysis, node: &Expr) -> ControlFlow<()> {
        if !self.in_alias.get() || a.type_map.contains_key(&node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }
        SemanticError::InvalidType {
            loc: node.span(),
            msg: "expression has no type".to_string(),
            notes: vec![],
        }
        .reference_exception(format!(
            "java.util.NoSuchElementException: key not found: {}",
            fpp_ast::scala_hash::reference_id(node.node_id)
        ))
        .emit();
        ControlFlow::Break(())
    }

    /// Recompute the type and value of an array expression
    fn expr_array_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        elts: &'ast [Expr],
    ) -> ControlFlow<()> {
        let empty_list_error = SemanticError::EmptyArray { loc: node.span() };
        let ids: Vec<fpp_core::Node> = elts.iter().map(|e| e.node_id).collect();
        let elt_type = match a.common_type_of_nodes(&ids, empty_list_error) {
            Ok(ty) => ty,
            Err(err) => {
                err.emit();
                return ControlFlow::Break(());
            }
        };

        // An array element type whose size is unknown means the elements are
        // arrays of sizes that do not agree
        if let Type::AnonArray(AnonArrayType { size: None, .. }) = elt_type.deref() {
            let type_names: Vec<String> = elts
                .iter()
                .filter_map(|e| a.type_map.get(&e.node_id))
                .map(|ty| ty.to_string())
                .collect();
            SemanticError::TypeMismatch {
                loc: node.span(),
                msg: format!(
                    "cannot compute common type of array value with elements: {}",
                    type_names.join(", ")
                ),
                reason: None,
            }
            .emit();
            return ControlFlow::Break(());
        }

        let mut values = Vec::with_capacity(elts.len());
        let mut shared = crate::semantics::SharedConversions::default();
        for elt in elts {
            let Some(v) = a.value_map.get(&elt.node_id) else {
                a.skip("the value of an array element");
                return ControlFlow::Continue(());
            };
            match shared.convert(v, &elt_type).map_or_else(
                || Analysis::convert_value_to_type(elt.span(), v, &elt_type),
                Ok,
            ) {
                Ok(v) => values.push(v),
                Err(err) => {
                    err.emit();
                    return ControlFlow::Break(());
                }
            }
        }

        a.assign_type(
            node.node_id,
            Arc::new(Type::AnonArray(AnonArrayType {
                size: Some(elts.len()),
                elt_type,
            })),
        );
        a.assign_value(node.node_id, Value::AnonArray(AnonArrayValue::new(values)));
        ControlFlow::Continue(())
    }

    /// Recompute the type and value of an array subscript expression
    fn expr_array_subscript_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e1: &'ast Expr,
        e2: &'ast Expr,
    ) -> ControlFlow<()> {
        let anon_array = match a.value_map.get(&e1.node_id) {
            Some(Value::AnonArray(anon_array))
            | Some(Value::Array(ArrayValue { anon_array, .. })) => anon_array.clone(),
            _ => {
                a.skip("the value of a subscripted array");
                return ControlFlow::Continue(());
            }
        };

        // `EvalConstantExprs` has reported an index that is not an integer
        let index = match a.value_map.get(&e2.node_id) {
            Some(Value::PrimitiveInteger(PrimitiveIntegerValue { value, .. }))
            | Some(Value::Integer(IntegerValue(value))) => value,
            _ => {
                a.skip("the value of an array index");
                return ControlFlow::Continue(());
            }
        };

        // Check if the index is in bounds
        // For a scalar value promoted to an array, the size is not known until
        // the array type is finalized, so this is the first place where the upper
        // bound can be checked
        if index.is_negative() {
            SemanticError::InvalidIntValue {
                loc: e2.span(),
                v: Some(index.clone()),
                msg: "value may not be negative".to_string(),
            }
            .emit();
            return ControlFlow::Break(());
        }
        let Some(element) = index.to_usize().and_then(|index| anon_array.get(index)) else {
            SemanticError::InvalidIntValue {
                loc: e2.span(),
                v: Some(index.clone()),
                msg: format!(
                    "index value is not in the range [0, {}]",
                    anon_array.len().saturating_sub(1)
                ),
            }
            .emit();
            return ControlFlow::Break(());
        };
        let element = element.clone();

        self.check_alias_type(a, e1)?;
        // Update the element type, in case the type of the array was finalized
        let elt_type = match a.type_map.get(&e1.node_id).map(Type::underlying_type) {
            Some(ty) => match ty.deref() {
                Type::AnonArray(anon) => Some(anon.elt_type.clone()),
                Type::Array(arr) => Some(arr.anon_array.elt_type.clone()),
                _ => None,
            },
            None => None,
        };
        if let Some(elt_type) = elt_type {
            a.assign_type(node.node_id, elt_type);
        }
        a.assign_value(node.node_id, element);
        ControlFlow::Continue(())
    }

    /// Recompute the type and value of a struct member selection
    fn expr_dot_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e: &'ast Expr,
        id: &str,
    ) -> ControlFlow<()> {
        // If this node is a use of a symbol, then visiting it has already updated
        // its type and value. Otherwise it selects a member of a struct value, so
        // update the type and value of the selection.
        if a.use_def_map.contains_key(&node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }
        self.check_alias_type(a, e)?;
        let member_ty = a
            .type_map
            .get(&e.node_id)
            .map(Type::underlying_type)
            .and_then(|ty| ty.as_anon_struct().and_then(|s| s.get_member(id)).cloned());
        let member_value = match a.value_map.get(&e.node_id) {
            Some(Value::Struct(StructValue { anon_struct, .. }))
            | Some(Value::AnonStruct(anon_struct)) => anon_struct.members.get(id).cloned(),
            _ => None,
        };
        match member_ty {
            Some(ty) => a.assign_type(node.node_id, ty),
            // `tOpt.getOrElse(a.typeMap(node.id))`
            None => self.check_alias_type(a, node)?,
        }
        if let Some(v) = member_value {
            a.assign_value(node.node_id, v);
        }
        ControlFlow::Continue(())
    }

    /// Recompute the type and value of a struct expression
    fn expr_struct_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        members: &'ast [fpp_ast::StructExprMember],
    ) -> ControlFlow<()> {
        let mut type_members = Vec::with_capacity(members.len());
        let mut value_members = indexmap::IndexMap::new();
        for member in members {
            self.check_alias_type(a, &member.value)?;
        }
        for member in members {
            if let Some(ty) = a.type_map.get(&member.value.node_id) {
                type_members.push((member.name.data.clone(), ty.clone()));
            }
            if let Some(v) = a.value_map.get(&member.value.node_id).cloned() {
                value_members.insert(member.name.data.clone(), v);
            }
        }
        a.assign_type(
            node.node_id,
            Arc::new(Type::AnonStruct(AnonStructType {
                members: type_members,
            })),
        );
        a.assign_value(
            node.node_id,
            Value::AnonStruct(AnonStructValue::from(value_members)),
        );
        ControlFlow::Continue(())
    }

    /// Recompute the type and value of a use of a constant symbol
    fn constant_use_node(&self, a: &mut Analysis, node: fpp_core::Node) -> ControlFlow<()> {
        let Some(symbol) = a.use_def_map.get(&node).cloned() else {
            a.skip("the definition of a use");
            return ControlFlow::Continue(());
        };
        match &symbol {
            // Constant symbol: visit the constant definition to recompute its
            // type and value
            Symbol::Constant(def) => {
                def.visit(a, self)?;
            }
            // Enum symbol: if this is in scope, then we are in the enum
            // definition, so it already has a type and value
            Symbol::EnumConstant(_) => {}
            Symbol::TemplateConstantArg { param_def, value } => {
                self.template_constant_arg(a, &symbol, param_def, value)?;
            }
            // Invalid use of a symbol in an expression
            _ => {
                Analysis::invalid_symbol(&symbol, node, "not a constant symbol").emit();
                return ControlFlow::Break(());
            }
        }

        let id = symbol.node();
        if let Some(ty) = a.type_map.get(&id).cloned() {
            a.assign_type(node, ty);
        }
        if let Some(v) = a.value_map.get(&id).cloned() {
            a.assign_value(node, v);
        }
        ControlFlow::Continue(())
    }
}

impl<'ast> Visitor<'ast> for FinalizeConstantExprs<'ast> {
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

    fn super_visit(&self, a: &mut Analysis, node: Node<'ast>) -> ControlFlow<Self::Break> {
        self.super_.visit(self, a, node)
    }

    fn visit_expr(&self, a: &mut Analysis, node: &'ast Expr) -> ControlFlow<Self::Break> {
        // An expression with no value failed to type check or to evaluate, and
        // that error is already reported
        if !a.value_map.contains_key(&node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }
        self.super_visit(a, Node::Expr(node))?;
        match &node.kind {
            ExprKind::Array(elts) => self.expr_array_node(a, node, elts),
            ExprKind::ArraySubscript { e1, e2 } => self.expr_array_subscript_node(a, node, e1, e2),
            ExprKind::Dot { e, id } => self.expr_dot_node(a, node, e, &id.data),
            ExprKind::Struct(members) => self.expr_struct_node(a, node, members),
            // An identifier use was updated by constant_use during super_visit,
            // and every other kind of expression keeps the type and value it had
            // before the type definitions were finalized
            _ => ControlFlow::Continue(()),
        }
    }

    fn visit_def_alias_type(
        &self,
        a: &mut Analysis,
        node: &'ast fpp_ast::DefAliasType,
    ) -> ControlFlow<Self::Break> {
        let in_alias = self.in_alias.replace(true);
        let result = self.super_visit(a, Node::DefAliasType(node));
        self.in_alias.set(in_alias);
        result
    }

    fn visit_def_constant(
        &self,
        a: &mut Analysis,
        node: &'ast DefConstant,
    ) -> ControlFlow<Self::Break> {
        if !self.finalized_constants.borrow_mut().insert(node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }
        // The expression of a constant is checked for its type, also where
        // the size of an alias type uses the constant
        let in_alias = self.in_alias.replace(false);
        let result = self.super_visit(a, Node::DefConstant(node));
        self.in_alias.set(in_alias);
        result?;
        if let Some(ty) = a.type_map.get(&node.value.node_id).cloned() {
            a.assign_type(node.node_id, ty);
        }
        if let Some(v) = a.value_map.get(&node.value.node_id).cloned() {
            a.assign_value(node.node_id, v);
        }
        ControlFlow::Continue(())
    }
}

impl<'ast> UseAnalysisPass<'ast> for FinalizeConstantExprs<'ast> {
    fn constant_use(
        &self,
        a: &mut Analysis,
        node: &Expr,
        _: QualifiedName,
    ) -> ControlFlow<Self::Break> {
        self.constant_use_node(a, node.node_id)
    }

    fn template_constant_arg(
        &self,
        a: &mut Analysis,
        arg: &Symbol,
        param_def: &std::sync::Arc<fpp_ast::TemplateParamConstant>,
        value: &std::sync::Arc<fpp_ast::Expr>,
    ) -> ControlFlow<Self::Break> {
        let param_def = param_def.clone();
        let value = value.clone();
        let loc = value.span();

        visit_template_arg(self, a, arg)?;

        let Some(ty) = a.type_map.get(&param_def.type_name.node_id).cloned() else {
            a.skip("the type of a template parameter");
            return ControlFlow::Continue(());
        };
        let Some(v) = a.value_map.get(&value.node_id).cloned() else {
            a.skip("the value of a template argument");
            return ControlFlow::Continue(());
        };
        match v.convert(&ty) {
            Some(new_value) => {
                a.assign_type(value.node_id, ty);
                a.assign_value(value.node_id, new_value);
                ControlFlow::Continue(())
            }
            None => {
                SemanticError::TypeMismatch {
                    loc,
                    msg: format!("cannot convert value {} to type {}", v, ty),
                    reason: None,
                }
                .emit();
                // The bound parameter has no usable value, so every use of it
                // would report a further error
                ControlFlow::Break(())
            }
        }
    }

    fn template_type_arg(&self, a: &mut Analysis, arg: &Symbol) -> ControlFlow<Self::Break> {
        visit_template_arg(self, a, arg)
    }
}
