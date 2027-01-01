use crate::Analysis;
use crate::analyzers::analyzer::Analyzer;
use crate::analyzers::basic_use_analyzer::{UseAnalysisPass, visit_template_arg};
use crate::analyzers::use_analyzer::UseAnalyzer;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{AnonStructType, QualifiedName, Symbol, Type};
use fpp_ast::{
    DefArray, DefConstant, DefEnum, DefEnumConstant, DefStruct, DefVector, EventThrottle, Expr,
    ExprKind, IntegerKind, Node, SpecCommand, SpecContainer, SpecEvent, SpecGeneralPortInstance,
    SpecInit, SpecInternalPort, SpecParam, SpecRecord, SpecSpecialPortInstance,
    SpecStateMachineInstance, SpecTlmChannel, SpecTlmPacket, StructTypeMember, TypeName,
    TypeNameKind, Visitor,
};
use fpp_core::{Span, Spanned};
use rustc_hash::FxHashSet as HashSet;
use std::cell::RefCell;
use std::ops::{ControlFlow, Deref};
use std::sync::Arc;

mod exprs;

/// Compute and check expression types, except for array sizes
/// and default values
pub struct CheckExprTypes<'ast> {
    super_: UseAnalyzer<'ast, Self>,
    /// The constant definitions and template constant arguments visited so
    /// far. One whose value fails to type check gets no type, so the type map
    /// does not record that it was visited.
    visited: RefCell<HashSet<fpp_core::Node>>,
}

impl<'ast> Default for CheckExprTypes<'ast> {
    fn default() -> Self {
        Self::new()
    }
}

impl<'ast> CheckExprTypes<'ast> {
    pub fn new() -> CheckExprTypes<'ast> {
        Self {
            super_: UseAnalyzer::new(),
            visited: RefCell::default(),
        }
    }
}

impl<'ast> UseAnalysisPass<'ast> for CheckExprTypes<'ast> {
    fn constant_use(
        &self,
        a: &mut Analysis,
        node: &Expr,
        _: QualifiedName,
    ) -> ControlFlow<Self::Break> {
        let symbol = match a.use_def_map.get(&node.node_id) {
            None => return ControlFlow::Break(()),
            Some(symbol) => symbol.clone(),
        };
        self.constant_use_symbol(a, node, symbol)
    }

    fn implied_constant_use(
        &self,
        a: &mut Analysis,
        node: &Expr,
        _: QualifiedName,
    ) -> ControlFlow<Self::Break> {
        // An implied use that does not resolve has no use-def entry
        match a.use_def_map.get(&node.node_id).cloned() {
            Some(symbol) => self.constant_use_symbol(a, node, symbol),
            None => ControlFlow::Continue(()),
        }
    }

    /// The type of a bound constant parameter is the type declared in the
    /// parameter, so the argument must be convertible to it.
    fn template_constant_arg(
        &self,
        a: &mut Analysis,
        arg: &Symbol,
        param_def: &std::sync::Arc<fpp_ast::TemplateParamConstant>,
        value: &std::sync::Arc<fpp_ast::Expr>,
    ) -> ControlFlow<Self::Break> {
        let param_def = param_def.clone();
        let value = value.clone();
        if !self.visited.borrow_mut().insert(value.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }

        // Visit the literal value
        visit_template_arg(self, a, arg)?;
        if a.placeholders.contains(&value.node_id) {
            if let Some(ty) = a.type_map.get(&param_def.type_name.node_id).cloned() {
                a.assign_type(value.node_id, ty);
            }
            return ControlFlow::Continue(());
        }

        // Make sure the value can be converted into the type in the template
        let (Some(value_ty), Some(param_ty)) = (
            a.type_map.get(&value.node_id),
            a.type_map.get(&param_def.type_name.node_id),
        ) else {
            a.skip("the type of a template argument or of its parameter");
            return ControlFlow::Continue(());
        };
        match Analysis::convert_types(value.span(), value_ty, param_ty) {
            Ok(ty) => {
                a.assign_type(value.node_id, ty);
                ControlFlow::Continue(())
            }
            Err(err) => {
                err.emit();
                ControlFlow::Break(())
            }
        }
    }

    fn template_type_arg(&self, a: &mut Analysis, arg: &Symbol) -> ControlFlow<Self::Break> {
        visit_template_arg(self, a, arg)
    }

    fn template_interface_arg(&self, a: &mut Analysis, arg: &Symbol) -> ControlFlow<Self::Break> {
        visit_template_arg(self, a, arg)
    }
}

impl<'ast> Visitor<'ast> for CheckExprTypes<'ast> {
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

    fn visit_trans_units(
        &self,
        a: &mut Self::State,
        i: impl Iterator<Item = &'ast fpp_ast::TransUnit>,
    ) -> ControlFlow<Self::Break> {
        let mut i = i;
        let result = i.try_for_each(|tu| self.visit_trans_unit(a, tu));
        crate::errors::types_are_checked();
        result
    }

    fn visit_def_array(
        &self,
        a: &mut Self::State,
        node: &'ast DefArray,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::DefArray(node))?;
        Self::emit_error(Self::convert_node_to_numeric(a, &node.size));
        Self::emit_error(Self::convert_default(a, &node.default, node.node_id));

        ControlFlow::Continue(())
    }

    fn visit_def_vector(
        &self,
        a: &mut Self::State,
        node: &'ast DefVector,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::DefVector(node))?;
        Self::emit_error(Self::convert_node_to_numeric(a, &node.size));
        Self::emit_error(Self::convert_default(a, &node.default, node.node_id));

        ControlFlow::Continue(())
    }

    fn visit_def_constant(
        &self,
        a: &mut Self::State,
        node: &'ast DefConstant,
    ) -> ControlFlow<Self::Break> {
        if a.type_map.contains_key(&node.node_id) || !self.visited.borrow_mut().insert(node.node_id)
        {
            a.early();
            return ControlFlow::Continue(());
        }

        self.super_visit(a, Node::DefConstant(node))?;
        if let Some(t) = a.type_map.get(&node.value.node_id).cloned() {
            a.assign_type(node.node_id, t);
        }

        ControlFlow::Continue(())
    }

    fn visit_def_enum(&self, a: &mut Self::State, node: &'ast DefEnum) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::DefEnum(node))?;
        Self::emit_error(Self::convert_default(a, &node.default, node.node_id));

        ControlFlow::Continue(())
    }

    fn visit_def_enum_constant(
        &self,
        a: &mut Self::State,
        node: &'ast DefEnumConstant,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::DefEnumConstant(node))?;

        // Just check that the type of the value expression is convertible to numeric
        // The enum type of the enum constant node is already in the type map
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.value));

        ControlFlow::Continue(())
    }

    fn visit_def_struct(
        &self,
        a: &mut Self::State,
        node: &'ast DefStruct,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::DefStruct(node))?;
        Self::emit_error(Self::convert_default(a, &node.default, node.node_id));

        ControlFlow::Continue(())
    }

    fn visit_expr(&self, a: &mut Self::State, node: &'ast Expr) -> ControlFlow<Self::Break> {
        match &node.kind {
            ExprKind::Array(elts) => self.expr_array_node(a, node, elts),
            ExprKind::ArraySubscript { e1, e2 } => self.expr_array_subscript_node(a, node, e1, e2),
            ExprKind::Binop { left, op, right } => self.expr_binop_node(a, node, left, op, right),
            ExprKind::Dot { e, id } => self.expr_dot_node(a, node, e, id),
            // An identifier is a constant use, typed by constant_use
            ExprKind::Ident { .. } => self.super_visit(a, Node::Expr(node)),
            ExprKind::LiteralBool(_) => self.expr_literal_bool_node(a, node),
            ExprKind::LiteralFloat(_) => self.expr_literal_float_node(a, node),
            ExprKind::LiteralInt(_) => self.expr_literal_int_node(a, node),
            ExprKind::LiteralString(_) => self.expr_literal_string_node(a, node),
            ExprKind::Paren(e) => self.expr_paren_node(a, node, e),
            ExprKind::SizeOf(type_name) => self.expr_size_of_node(a, node, type_name),
            ExprKind::Struct(members) => self.expr_struct_node(a, node, members),
            ExprKind::Unop { e, .. } => self.expr_unop_node(a, node, e),
            ExprKind::Vector(elts) => self.expr_vector_node(a, node, elts),
        }
    }

    fn visit_spec_command(
        &self,
        a: &mut Self::State,
        node: &'ast SpecCommand,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecCommand(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.opcode));
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.priority));

        ControlFlow::Continue(())
    }

    fn visit_spec_container(
        &self,
        a: &mut Self::State,
        node: &'ast SpecContainer,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecContainer(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.id));
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.default_priority));

        ControlFlow::Continue(())
    }

    fn visit_spec_event(
        &self,
        a: &mut Self::State,
        node: &'ast SpecEvent,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecEvent(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.id));
        if let Some(throttle) = &node.throttle {
            Self::check_throttle(a, throttle);
        }

        ControlFlow::Continue(())
    }

    fn visit_spec_init(
        &self,
        a: &mut Self::State,
        node: &'ast SpecInit,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecInit(node))?;
        Self::emit_error(Self::convert_node_to_numeric(a, &node.phase));

        ControlFlow::Continue(())
    }

    fn visit_spec_internal_port(
        &self,
        a: &mut Self::State,
        node: &'ast SpecInternalPort,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecInternalPort(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.priority));

        ControlFlow::Continue(())
    }

    fn visit_spec_param(
        &self,
        a: &mut Self::State,
        node: &'ast SpecParam,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecParam(node))?;
        Self::emit_error(Self::convert_default(
            a,
            &node.default,
            node.type_name.node_id,
        ));
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.id));
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.set_opcode));
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.save_opcode));

        ControlFlow::Continue(())
    }

    fn visit_spec_general_port_instance(
        &self,
        a: &mut Self::State,
        node: &'ast SpecGeneralPortInstance,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecGeneralPortInstance(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.size));
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.priority));

        ControlFlow::Continue(())
    }

    fn visit_spec_special_port_instance(
        &self,
        a: &mut Self::State,
        node: &'ast SpecSpecialPortInstance,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecSpecialPortInstance(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.priority));

        ControlFlow::Continue(())
    }

    fn visit_spec_record(
        &self,
        a: &mut Self::State,
        node: &'ast SpecRecord,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecRecord(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.id));

        ControlFlow::Continue(())
    }

    fn visit_spec_state_machine_instance(
        &self,
        a: &mut Self::State,
        node: &'ast SpecStateMachineInstance,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecStateMachineInstance(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.priority));

        ControlFlow::Continue(())
    }

    fn visit_spec_tlm_channel(
        &self,
        a: &mut Self::State,
        node: &'ast SpecTlmChannel,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecTlmChannel(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.id));
        for limit in node.low.iter().chain(&node.high) {
            Self::emit_error(Self::check_limit_expr(
                a,
                &limit.value,
                node.type_name.node_id,
            ));
        }

        ControlFlow::Continue(())
    }

    fn visit_spec_tlm_packet(
        &self,
        a: &mut Self::State,
        node: &'ast SpecTlmPacket,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::SpecTlmPacket(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.id));
        Self::emit_error(Self::convert_node_to_numeric(a, &node.group));

        ControlFlow::Continue(())
    }

    fn visit_struct_type_member(
        &self,
        a: &mut Self::State,
        node: &'ast StructTypeMember,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::StructTypeMember(node))?;
        Self::emit_error(Self::convert_node_to_numeric_opt(a, &node.size));

        ControlFlow::Continue(())
    }

    fn visit_type_name(
        &self,
        a: &mut Self::State,
        node: &'ast TypeName,
    ) -> ControlFlow<Self::Break> {
        self.super_visit(a, Node::TypeName(node))?;
        if let TypeNameKind::String(size) = &node.kind {
            Self::emit_error(Self::convert_node_to_numeric_opt(a, size));
        }
        if let TypeNameKind::Range {
            type_name,
            lower,
            upper,
            ..
        } = &node.kind
        {
            Self::emit_error(Self::check_range(a, type_name, [lower, upper]));
        }

        ControlFlow::Continue(())
    }
}

impl<'ast> CheckExprTypes<'ast> {
    /// Check the base type of a range type and the types of its bounds
    fn check_range(a: &Analysis, base: &TypeName, bounds: [&Option<Expr>; 2]) -> SemanticResult {
        let Some(base_type) = a.type_map.get(&base.node_id) else {
            return Ok(());
        };
        if a.is_unknown_type(base_type) {
            return Ok(());
        }
        // In particular, the base type may not be a range type
        if !matches!(
            Type::underlying_type(base_type).deref(),
            Type::PrimitiveInt(_) | Type::Float(_)
        ) {
            return Err(SemanticError::InvalidType {
                loc: base.span(),
                msg: format!("{base_type} is not a primitive numeric type"),
                notes: vec![],
            });
        }
        for bound in bounds.into_iter().flatten() {
            if let Some(t) = a.type_map.get(&bound.node_id) {
                Analysis::convert_types(bound.span(), t, base_type)?;
            }
        }
        Ok(())
    }

    /// Check that the type of a default value may be converted to the type
    /// of the node that it is the default for
    fn convert_default(
        a: &Analysis,
        default: &Option<Expr>,
        node: fpp_core::Node,
    ) -> SemanticResult {
        match default {
            Some(default_node) => {
                match (a.type_map.get(&default_node.node_id), a.type_map.get(&node)) {
                    (Some(default_type), Some(t)) => {
                        let loc = default_node.span();
                        match Analysis::convert_types(loc, default_type, t) {
                            // (the size may be an argument of the template)
                            Err(SemanticError::TypeMismatch {
                                reason: Some(reason),
                                ..
                            }) if !a.trial_expansions.is_empty() && reason.is_of_a_size() => Ok(()),
                            result => result.map(|_| ()),
                        }
                    }
                    // A default with no type failed to type check
                    _ => Ok(()),
                }
            }
            None => Ok(()),
        }
    }

    /// Check the interval of an event throttle
    fn check_throttle_interval(a: &Analysis, every: &Expr) -> SemanticResult {
        match a.type_map.get(&every.node_id) {
            Some(t) => {
                let loc = every.span();
                let interval_type = Arc::new(Type::AnonStruct(AnonStructType {
                    members: vec![
                        (
                            "seconds".to_string(),
                            Arc::new(Type::PrimitiveInt(IntegerKind::U32)),
                        ),
                        (
                            "useconds".to_string(),
                            Arc::new(Type::PrimitiveInt(IntegerKind::U32)),
                        ),
                    ],
                }));
                Analysis::convert_types(loc, t, &interval_type).map(|_| ())
            }
            None => Ok(()),
        }
    }

    /// Check an event throttle
    ///
    /// The count and the interval are separate expressions, so each one is
    /// checked even when the other fails.
    fn check_throttle(a: &Analysis, throttle: &EventThrottle) {
        Self::emit_error(Self::convert_node_to_numeric(a, &throttle.count));
        if let Some(every) = &throttle.every {
            Self::emit_error(Self::check_throttle_interval(a, every));
        }
    }

    /// Check a telemetry limit expression against the channel type
    fn check_limit_expr(
        a: &Analysis,
        e: &Expr,
        channel_type_node: fpp_core::Node,
    ) -> SemanticResult {
        Self::convert_node_to_numeric(a, e)?;
        match (
            a.type_map.get(&e.node_id),
            a.type_map.get(&channel_type_node),
        ) {
            (Some(limit_type), Some(channel_type)) => {
                let loc = e.span();
                Analysis::convert_types(loc, limit_type, channel_type).map(|_| ())
            }
            _ => Ok(()),
        }
    }

    /// Check that the type of a node may be converted to a numeric type. A node
    /// with no type failed to type check, and that error is already reported.
    fn convert_node_to_numeric(a: &Analysis, node: &Expr) -> SemanticResult {
        match a.type_map.get(&node.node_id) {
            Some(t) => Self::convert_to_numeric(node.span(), t).map(|_| ()),
            None => Ok(()),
        }
    }

    fn convert_node_to_numeric_opt(a: &Analysis, node_opt: &Option<Expr>) -> SemanticResult {
        match node_opt {
            Some(node) => Self::convert_node_to_numeric(a, node),
            None => Ok(()),
        }
    }

    /// The numeric type that a type converts to: the type itself if it is a
    /// floating-point type, otherwise Integer if the type may be converted to Integer
    fn convert_to_numeric(loc: Span, t: &Arc<Type>) -> SemanticResult<Arc<Type>> {
        if Type::underlying_type(t).is_float() {
            Ok(t.clone())
        } else if Type::convert(t, &Arc::new(Type::Integer)).is_ok() {
            Ok(Arc::new(Type::Integer))
        } else {
            Err(SemanticError::InvalidType {
                loc,
                msg: format!("cannot convert {} to a numeric type", t),
                notes: vec![],
            })
        }
    }

    fn convert_to_numeric_or_string(loc: Span, t: &Arc<Type>) -> SemanticResult<Arc<Type>> {
        match (t.deref(), Self::convert_to_numeric(loc, t)) {
            (_, Ok(t1)) => Ok(t1),
            (Type::String(_), _) => Ok(t.clone()),
            _ => Err(SemanticError::InvalidType {
                loc,
                msg: format!("cannot convert {} to a numeric or string type", t),
                notes: vec![],
            }),
        }
    }

    /// For shifting operations make sure value is integer or enum
    fn check_integer_or_enum_type(a: &Analysis, node: &Expr) -> SemanticResult {
        match a.type_map.get(&node.node_id) {
            Some(t) if !(t.is_int() || matches!(t.deref(), Type::Enum(_))) => {
                Err(SemanticError::InvalidType {
                    loc: node.span(),
                    msg: format!("{} is not an integer or enum type", t),
                    notes: vec![],
                })
            }
            _ => Ok(()),
        }
    }

    /// Report the error of a failed check. The analysis goes on with the
    /// remaining checks.
    fn emit_error<T>(result: SemanticResult<T>) -> Option<T> {
        match result {
            Ok(t) => Some(t),
            Err(err) => {
                err.emit();
                None
            }
        }
    }
}
