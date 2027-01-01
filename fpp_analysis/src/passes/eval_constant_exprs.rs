use crate::Analysis;
use crate::analyzers::analyzer::Analyzer;
use crate::analyzers::basic_use_analyzer::{UseAnalysisPass, visit_template_arg};
use crate::analyzers::use_analyzer::UseAnalyzer;
use crate::errors::{SemanticError, SemanticResult};
use crate::passes::FinalizeTypeDefs;
use crate::semantics::{
    AliasType, AnonArrayValue, AnonStructValue, AnonVectorValue, ArrayType, ArrayValue,
    BooleanValue, EnumConstantValue, EnumType, FloatValue, IntegerValue, ModuleDefs,
    PrimitiveIntegerValue, QualifiedName, SerializedSize, SerializedSizeError, StringSize,
    StringValue, StructType, StructValue, Symbol, SymbolInterface, Type, TypeVisitor, Value,
    VectorType,
};
use fpp_ast::{
    Binop, DefConstant, DefEnum, DefEnumConstant, Expr, ExprKind, Ident, Node, StructExprMember,
    TransUnit, TypeName, TypeNameKind, Visitable, Visitor,
};
use fpp_core::{Span, Spanned};
use num_bigint::BigInt;
use num_traits::{Signed, ToPrimitive};
use rustc_hash::FxHashMap as HashMap;
use std::ops::{ControlFlow, Deref};
use std::sync::Arc;

/// Compute the values of constants symbols and expressions
pub struct EvalConstantExprs<'ast> {
    super_: UseAnalyzer<'ast, Self>,
    /// The module definitions, to print a module symbol as the reference does
    modules: ModuleDefs<'ast>,
}

impl<'ast> Default for EvalConstantExprs<'ast> {
    fn default() -> Self {
        Self::new()
    }
}

impl<'ast> EvalConstantExprs<'ast> {
    pub fn new() -> EvalConstantExprs<'ast> {
        Self {
            super_: UseAnalyzer::new(),
            modules: ModuleDefs::default(),
        }
    }

    /// The pass with the module definitions of the translation units it
    /// visits
    pub fn with_modules(mut self, modules: ModuleDefs<'ast>) -> Self {
        self.modules = modules;
        self
    }
}

impl<'ast> UseAnalysisPass<'ast> for EvalConstantExprs<'ast> {
    fn constant_use(
        &self,
        a: &mut Analysis,
        node: &Expr,
        _: QualifiedName,
    ) -> ControlFlow<Self::Break> {
        self.constant_use_node(a, node.node_id)
    }

    /// The value of a bound constant parameter is the value of the argument
    /// bound to it, converted to the type declared in the parameter.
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

        // Compute the value of the argument
        visit_template_arg(self, a, arg)?;

        // The type of the parameter may name an array or struct whose size or
        // default value is not known until it is finalized
        if let Some(ty) = a.type_map.get(&param_def.type_name.node_id).cloned() {
            FinalizeType(self).finalize_if_needed(a, &ty)?;
        }
        let ty = FinalizeTypeDefs::new().type_name_node(a, &param_def.type_name)?;

        if a.placeholders.contains(&value.node_id) {
            if let Some(v) = crate::unexpanded_templates::placeholder_value(&ty) {
                a.assign_type(value.node_id, ty);
                a.assign_value(value.node_id, v);
            }
            return ControlFlow::Continue(());
        }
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

impl<'ast> Visitor<'ast> for EvalConstantExprs<'ast> {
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
        i: impl Iterator<Item = &'ast TransUnit>,
    ) -> ControlFlow<Self::Break> {
        // The visited symbol set records the type definitions that this pass
        // finalizes on demand, so the pass starts with an empty set
        a.visited_symbol_set.clear();
        for tu in i {
            self.visit_trans_unit(a, tu)?;
        }
        ControlFlow::Continue(())
    }

    fn visit_def_constant(
        &self,
        a: &mut Self::State,
        node: &'ast DefConstant,
    ) -> ControlFlow<Self::Break> {
        if a.value_map.contains_key(&node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }

        self.super_visit(a, Node::DefConstant(node))?;
        if let Some(v) = a.value_map.get(&node.value.node_id).cloned() {
            a.assign_value(node.node_id, v);
        }

        ControlFlow::Continue(())
    }

    fn visit_def_enum(&self, a: &mut Self::State, node: &'ast DefEnum) -> ControlFlow<Self::Break> {
        fn check_for_duplicate_value(
            a: &Analysis,
            constants: &[DefEnumConstant],
        ) -> SemanticResult {
            let mut values: HashMap<&BigInt, Span> = HashMap::default();
            for constant in constants {
                // A constant with no value failed to evaluate
                if let Some(Value::EnumConstant(EnumConstantValue { value, .. })) =
                    a.value_map.get(&constant.node_id)
                    && let Some(prev_loc) = values.insert(&value.1, constant.span())
                {
                    return Err(SemanticError::DuplicateEnumValue {
                        value: value.1.to_string(),
                        loc: constant.span(),
                        prev_loc,
                    });
                }
            }
            Ok(())
        }

        self.super_visit(a, Node::DefEnum(node))?;
        match check_for_duplicate_value(a, &node.constants) {
            Ok(()) => ControlFlow::Continue(()),
            Err(err) => {
                err.emit();
                ControlFlow::Break(())
            }
        }
    }

    fn visit_def_enum_constant(
        &self,
        a: &mut Self::State,
        node: &'ast DefEnumConstant,
    ) -> ControlFlow<Self::Break> {
        if a.value_map.contains_key(&node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }
        // An implied enum constant with no value belongs to an enum whose
        // constants are invalid, and that error is already reported
        let Some(e) = &node.value else {
            a.skip("the value of an implied enum constant");
            return ControlFlow::Continue(());
        };

        self.super_visit(a, Node::DefEnumConstant(node))?;
        let enum_type = match a.type_map.get(&node.node_id).map(|t| t.deref()) {
            Some(Type::Enum(enum_type)) => enum_type.clone(),
            _ => {
                a.skip("the enum type of an enum constant");
                return ControlFlow::Continue(());
            }
        };
        let rep_type = Arc::new(Type::PrimitiveInt(enum_type.rep_type));
        // A value that is not a number has an error that is already reported
        let Some(v) = a
            .value_map
            .get(&e.node_id)
            .filter(|v| Type::convert(&v.get_type(), &rep_type).is_ok())
        else {
            a.skip("the integer value of an enum constant");
            return ControlFlow::Continue(());
        };
        let int_value = match Analysis::convert_value_to_type(e.span(), v, &rep_type) {
            Ok(v) => v.as_integer().unwrap_or_default(),
            Err(err) => {
                err.emit();
                return ControlFlow::Break(());
            }
        };
        let enum_value = EnumConstantValue::new(node.name.data.clone(), int_value, enum_type);
        a.assign_value(node.node_id, Value::EnumConstant(enum_value));
        ControlFlow::Continue(())
    }

    fn visit_expr(&self, a: &mut Self::State, node: &'ast Expr) -> ControlFlow<Self::Break> {
        // If we've already visited the expression, don't analyze it again
        if a.value_map.contains_key(&node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }
        // An expression with no type failed to type check, and that error is
        // already reported, so it has no value
        if !a.type_map.contains_key(&node.node_id) {
            a.early();
            return ControlFlow::Continue(());
        }

        match &node.kind {
            ExprKind::Array(elts) => self.expr_array_node(a, node, elts),
            ExprKind::ArraySubscript { e1, e2 } => self.expr_array_subscript_node(a, node, e1, e2),
            ExprKind::Binop { left, op, right } => self.expr_binop_node(a, node, left, op, right),
            ExprKind::Dot { e, id } => self.expr_dot_node(a, node, e, id),
            // An identifier is a constant use, evaluated by constant_use
            ExprKind::Ident { .. } => self.super_visit(a, Node::Expr(node)),
            ExprKind::LiteralBool(b) => self.expr_literal_bool_node(a, node, *b),
            ExprKind::LiteralFloat(value) => self.expr_literal_float_node(a, node, value),
            ExprKind::LiteralInt(value) => self.expr_literal_int_node(a, node, value),
            ExprKind::LiteralString(value) => self.expr_literal_string_node(a, node, value),
            ExprKind::Paren(e) => self.expr_paren_node(a, node, e),
            ExprKind::SizeOf(type_name) => self.expr_size_of_node(a, node, type_name),
            ExprKind::Struct(members) => self.expr_struct_node(a, node, members),
            ExprKind::Unop { e, .. } => self.expr_unop_node(a, node, e),
            ExprKind::Vector(elts) => self.expr_vector_node(a, node, elts),
        }
    }
}

impl<'ast> EvalConstantExprs<'ast> {
    /// The body of a constant use: evaluate the definition that the use
    /// refers to, then copy its value to the use node
    fn constant_use_node(&self, a: &mut Analysis, node: fpp_core::Node) -> ControlFlow<()> {
        let symbol = match a.use_def_map.get(&node) {
            Some(sym @ Symbol::EnumConstant(def)) => {
                let sym = sym.clone();
                def.clone().visit(a, self)?;
                sym
            }
            Some(sym @ Symbol::Constant(def)) => {
                let sym = sym.clone();
                def.clone().visit(a, self)?;
                sym
            }
            // Template constant argument symbol: evaluate the bound argument to
            // ensure that it has a value
            Some(sym @ Symbol::TemplateConstantArg { param_def, value }) => {
                let (sym, param_def, value) = (sym.clone(), param_def.clone(), value.clone());
                if !a.value_map.contains_key(&value.node_id) {
                    self.template_constant_arg(a, &sym, &param_def, &value)?;
                }
                sym
            }
            // A use that is not checked for its type (the size of an alias
            // of a string type) may name any symbol of the value name group.
            // `EvalConstantExprs.constantUse` of the reference throws.
            Some(symbol) => {
                Analysis::invalid_symbol(symbol, node, "not a constant symbol")
                    .reference_internal_error(format_args!(
                        "invalid constant use symbol {} (fpp.compiler.analysis.Symbol${})",
                        symbol.scala_string(&self.modules),
                        symbol.scala_class()
                    ))
                    .emit();
                return ControlFlow::Break(());
            }
            None => {
                a.skip("the definition of a constant use");
                return ControlFlow::Continue(());
            }
        };

        if let Some(v) = a.value_map.get(&symbol.node()).cloned() {
            a.assign_value(node, v);
        }

        ControlFlow::Continue(())
    }

    fn expr_array_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        elts: &'ast [Expr],
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        // An array expression in the size of an alias of a string type has
        // no type (see `CheckExprTypes`); `a.typeMap(node.id)` of the
        // reference has no entry for it
        let Some(array_type) = a.type_map.get(&node.node_id) else {
            SemanticError::InvalidType {
                loc: node.span(),
                msg: "array expression has no type".to_string(),
                notes: vec![],
            }
            .reference_exception(format!(
                "java.util.NoSuchElementException: key not found: {}",
                fpp_ast::scala_hash::reference_id(node.node_id)
            ))
            .emit();
            return ControlFlow::Break(());
        };
        let elt_type = match Type::underlying_type(array_type).deref() {
            Type::AnonArray(anon_array) => anon_array.elt_type.clone(),
            // A named array type here means the array expression is
            // the argument bound to a constant template parameter,
            // whose type is the one declared in the parameter, possibly
            // through an alias type
            Type::Array(array) => array.anon_array.elt_type.clone(),
            _ => panic!("element type of array expression should be AnonArray or Array"),
        };
        let mut values = Vec::with_capacity(elts.len());
        let mut shared = crate::semantics::SharedConversions::default();
        for elt in elts {
            // An element with no value failed to evaluate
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
        a.assign_value(node.node_id, Value::AnonArray(AnonArrayValue::new(values)));
        ControlFlow::Continue(())
    }

    fn expr_vector_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        elts: &'ast [Expr],
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        let elt_type = a
            .type_map
            .get(&node.node_id)
            .and_then(|t| Type::underlying_type(t).as_anon_vector()?.elt_type.clone());
        let mut values = Vec::with_capacity(elts.len());
        let mut shared = crate::semantics::SharedConversions::default();
        for elt in elts {
            // An element with no value failed to evaluate
            let (Some(v), Some(elt_type)) = (a.value_map.get(&elt.node_id), &elt_type) else {
                a.skip("the value of a vector element");
                return ControlFlow::Continue(());
            };
            match shared.convert(v, elt_type).map_or_else(
                || Analysis::convert_value_to_type(elt.span(), v, elt_type),
                Ok,
            ) {
                Ok(v) => values.push(v),
                Err(err) => {
                    err.emit();
                    return ControlFlow::Break(());
                }
            }
        }
        let vector = AnonVectorValue::new(values, elt_type);
        a.assign_value(node.node_id, Value::AnonVector(vector));
        ControlFlow::Continue(())
    }

    fn expr_array_subscript_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e1: &'ast Expr,
        e2: &'ast Expr,
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;

        let anon_array = match a.value_map.get(&e1.node_id) {
            Some(Value::AnonArray(anon_array))
            | Some(Value::Array(ArrayValue { anon_array, .. })) => anon_array,
            Some(Value::AnonVector(vector)) => &vector.elements,
            Some(Value::Vector(vector)) => &vector.elements,
            // An expression that is not checked for its type (the size of
            // an alias of a string type) may subscript any value. The
            // reference throws (`exprArraySubscriptNode`).
            Some(v) => {
                SemanticError::InvalidType {
                    loc: e1.span(),
                    msg: format!("{} is not an array type", v.get_type()),
                    notes: vec![],
                }
                .reference_internal_error("expected array value")
                .emit();
                return ControlFlow::Break(());
            }
            None => {
                a.skip("the value of a subscripted array");
                return ControlFlow::Continue(());
            }
        };

        // The type of the index is convertible to Integer (spec, Array
        // Subscript Expressions), so its value may be a float. The reference
        // fails with an internal error then; here it is an error at the index.
        let index = match &a.index_value(e1, e2) {
            Some(Value::PrimitiveInteger(PrimitiveIntegerValue { value, .. }))
            | Some(Value::Integer(IntegerValue(value))) => &value.clone(),
            // A float that has no integer value, and a vector: the reference
            // has none
            Some(Value::Float(FloatValue { value, .. }))
                if !value.is_finite()
                    && matches!(
                        a.value_map.get(&e1.node_id),
                        Some(Value::Vector(_) | Value::AnonVector(_))
                    ) =>
            {
                SemanticError::InvalidIntValue {
                    loc: e2.span(),
                    v: None,
                    msg: "value is not finite".to_string(),
                }
                .emit();
                return ControlFlow::Break(());
            }
            Some(_) => {
                SemanticError::InvalidType {
                    loc: e2.span(),
                    msg: "type of index should be an integer type".to_string(),
                    notes: vec![],
                }
                .reference_internal_error("type of index should be an integer type")
                .emit();
                return ControlFlow::Break(());
            }
            None => {
                a.skip("the value of an array index");
                return ControlFlow::Continue(());
            }
        };

        // Check if the index is in bounds
        // If the size of the array is not yet known, then we can check only the
        // lower bound here
        let v = match (&anon_array.scalar, index.to_usize()) {
            _ if index.is_negative() => {
                SemanticError::InvalidIntValue {
                    loc: e2.span(),
                    v: Some(index.clone()),
                    msg: "value may not be negative".to_string(),
                }
                .emit();
                return ControlFlow::Break(());
            }
            (Some(scalar), _) => scalar.deref().clone(),
            (None, Some(index)) if index < anon_array.len() => anon_array
                .get(index)
                .expect("the index is in bounds")
                .clone(),
            // In the trial of a template the value of a parameter is not known,
            // and a vector that stands in for it has no elements
            (None, _)
                if !a.trial_expansions.is_empty()
                    && matches!(
                        a.value_map.get(&e1.node_id),
                        Some(Value::Vector(_) | Value::AnonVector(_))
                    ) =>
            {
                a.skip("the element of a vector that is not known");
                return ControlFlow::Continue(());
            }
            (None, _) => {
                Analysis::index_out_of_bounds(e2, index, anon_array.len()).emit();
                return ControlFlow::Break(());
            }
        };
        a.assign_value(node.node_id, v);
        ControlFlow::Continue(())
    }

    fn expr_binop_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e1: &'ast Expr,
        op: &Binop,
        e2: &'ast Expr,
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        // An operand with no value failed to evaluate
        if !a.value_map.contains_key(&e1.node_id) || !a.value_map.contains_key(&e2.node_id) {
            a.skip("the value of an operand");
            return ControlFlow::Continue(());
        }
        let (id1, id2) = (e1.node_id, e2.node_id);
        // Each operand must have a value of the type of the expression
        if let Some(t) = a.type_map.get(&node.node_id) {
            let check =
                |e: &Expr| Analysis::convert_value_to_type(e.span(), &a.value_map[&e.node_id], t);
            if let Err(err) = check(e1).and_then(|_| check(e2)) {
                err.emit();
                return ControlFlow::Break(());
            }
        }
        let v = match op {
            Binop::Add => a.add(id1, id2),
            Binop::Div => a.div(id1, id2),
            Binop::Mul => a.mul(id1, id2),
            Binop::Sub => a.sub(id1, id2),
            Binop::LShift => a.lshift(id1, id2),
            Binop::RShift => a.rshift(id1, id2),
        };
        Self::assign_value_result(a, node, v)
    }

    fn expr_literal_bool_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        b: bool,
    ) -> ControlFlow<()> {
        let v = Value::Boolean(BooleanValue(b));
        a.assign_value(node.node_id, v);
        ControlFlow::Continue(())
    }

    fn expr_literal_float_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        value: &str,
    ) -> ControlFlow<()> {
        // The lexer reports a malformed literal: it has no value
        let Ok(value) = value.parse() else {
            return ControlFlow::Break(());
        };
        let v = Value::Float(FloatValue {
            value,
            kind: fpp_ast::FloatKind::F64,
        });
        a.assign_value(node.node_id, v);
        ControlFlow::Continue(())
    }

    fn expr_literal_int_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        value: &str,
    ) -> ControlFlow<()> {
        let (digits, radix) = match value.strip_prefix("0x").or(value.strip_prefix("0X")) {
            Some(hex) => (hex, 16),
            None => (value, 10),
        };
        // The lexer reports a malformed literal: it has no value
        let Some(int_value) = BigInt::parse_bytes(digits.as_bytes(), radix) else {
            return ControlFlow::Break(());
        };
        a.assign_value(node.node_id, Value::Integer(IntegerValue(int_value)));
        ControlFlow::Continue(())
    }

    fn expr_literal_string_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        value: &str,
    ) -> ControlFlow<()> {
        let v = Value::String(StringValue(value.into()));
        a.assign_value(node.node_id, v);
        ControlFlow::Continue(())
    }

    fn expr_paren_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e: &'ast Expr,
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        if let Some(v) = a.value_map.get(&e.node_id).cloned() {
            a.assign_value(node.node_id, v);
        }
        ControlFlow::Continue(())
    }

    fn expr_size_of_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        type_name: &'ast TypeName,
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        let Some(t) = a.type_map.get(&type_name.node_id).cloned() else {
            a.skip("the type of the operand of sizeof");
            return ControlFlow::Continue(());
        };
        // Finalize the type so we can compute the size
        FinalizeType(self).finalize_if_needed(a, &t)?;
        // The type of a string type name does not hold the size; the type
        // name gives it. The reference adds the value of the size expression
        // to the size of the length (`Type.SerializedSize.string`) and does
        // not check that it is a valid string size, which
        // `FinalizeTypeDefs` checks only for the type names of definitions
        // and specifiers: `sizeof(string size -1)` is the size of the length
        // minus one.
        if let (Type::String(_), TypeNameKind::String(Some(size))) = (t.deref(), &type_name.kind)
            && let Some(v) = a.value_map.get(&size.node_id)
        {
            // In the size of an alias type the expression is not checked
            // for its type, and `Analysis.getBigIntValue` throws
            let size_v =
                match Analysis::convert_value_to_type(size.span(), v, &Arc::new(Type::Integer)) {
                    Ok(Value::Integer(IntegerValue(size_v))) => size_v,
                    Ok(_) => {
                        a.skip("the integer value of a string size");
                        return ControlFlow::Continue(());
                    }
                    Err(err) => {
                        err.emit();
                        return ControlFlow::Break(());
                    }
                };
            let empty = Type::String(Some(StringSize {
                size: 0,
                value: Arc::new(Value::Integer(IntegerValue(0.into()))),
            }));
            if let Ok(length_size) = SerializedSize::new().ty(a, &empty) {
                let v = length_size + size_v;
                a.assign_value(node.node_id, Value::Integer(IntegerValue(v)));
            }
            a.early();
            return ControlFlow::Continue(());
        }
        // Get the finalized type
        let t_fin = match t.deref() {
            Type::String(_) => FinalizeTypeDefs::new().finalized_type(a, type_name)?,
            _ => FinalizeType::get_finalized_type(a, &t),
        };
        // Use the finalized type to compute the size
        match SerializedSize::new().ty(a, &t_fin) {
            Ok(size) => {
                a.assign_value(node.node_id, Value::Integer(IntegerValue(size)));
            }
            // The size is unknown here; a type whose size is never
            // knowable is reported by `CheckExprTypes`
            Err(SerializedSizeError::Unavailable) => {}
        }
        ControlFlow::Continue(())
    }

    fn expr_struct_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        members: &'ast [StructExprMember],
    ) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        let mut member_values = indexmap::IndexMap::new();
        for member in members {
            match a.value_map.get(&member.value.node_id) {
                Some(v) => {
                    member_values.insert(member.name.data.clone(), v.clone());
                }
                // A member with no value failed to evaluate
                None => {
                    a.skip("the value of a struct member");
                    return ControlFlow::Continue(());
                }
            }
        }
        let v = Value::AnonStruct(AnonStructValue::from(member_values));
        a.assign_value(node.node_id, v);
        ControlFlow::Continue(())
    }

    fn expr_unop_node(&self, a: &mut Analysis, node: &'ast Expr, e: &'ast Expr) -> ControlFlow<()> {
        self.super_visit(a, Node::Expr(node))?;
        if !a.value_map.contains_key(&e.node_id) {
            a.skip("the value of an operand");
            return ControlFlow::Continue(());
        }
        let v = a.neg(e.node_id);
        Self::assign_value_result(a, node, v)
    }

    fn expr_dot_node(
        &self,
        a: &mut Analysis,
        node: &'ast Expr,
        e: &'ast Expr,
        id: &'ast Ident,
    ) -> ControlFlow<()> {
        // Ensure that the parent selector has a type
        self.super_visit(a, Node::Expr(node))?;

        // Get the value of the selected member
        if a.value_map.contains_key(&node.node_id) {
            // If the entire dot expression was already resolved by
            // a constant_use, the value will already be in this map
            a.early();
            return ControlFlow::Continue(());
        }
        // The value is not already resolved, this is some sort of
        // member selection.
        let member_value = match a.value_map.get(&e.node_id) {
            None => {
                a.skip("the value of a struct whose member is selected");
                return ControlFlow::Continue(());
            }
            Some(Value::AnonStruct(anon_struct))
            | Some(Value::Struct(StructValue { anon_struct, .. })) => {
                match anon_struct.members.get(&id.data) {
                    Some(v) => v.clone(),
                    // A selection that is not checked for its type (in the
                    // size of an alias of a string type) may name a member
                    // that the struct value does not have: `members(e.id.data)`
                    // of the reference throws
                    None => {
                        SemanticError::InvalidTypeForMemberSelection {
                            member_name: id.data.clone(),
                            loc: id.span(),
                            type_name: a.value_map[&e.node_id].get_type().to_string(),
                        }
                        .reference_exception(format!(
                            "java.util.NoSuchElementException: key not found: {}",
                            id.data
                        ))
                        .emit();
                        return ControlFlow::Break(());
                    }
                }
            }
            Some(v) => {
                SemanticError::InvalidTypeForMemberSelection {
                    member_name: id.data.clone(),
                    loc: id.span(),
                    type_name: v.get_type().to_string(),
                }
                .emit();
                return ControlFlow::Break(());
            }
        };
        a.assign_value(node.node_id, member_value);
        ControlFlow::Continue(())
    }

    /// Record the value of an expression, or report the error that computing
    /// it raised
    fn assign_value_result(
        a: &mut Analysis,
        node: &'ast Expr,
        v: SemanticResult<Value>,
    ) -> ControlFlow<()> {
        match v {
            Ok(v) => {
                a.assign_value(node.node_id, v);
                ControlFlow::Continue(())
            }
            Err(err) => {
                err.emit();
                ControlFlow::Break(())
            }
        }
    }
}

// Visit nodes and member types, and finalize type defs
// The FinalizeTypeDefs methods update the visited symbol set
struct FinalizeType<'p, 'ast>(&'p EvalConstantExprs<'ast>);

impl<'p, 'ast> TypeVisitor for FinalizeType<'p, 'ast> {
    type In<'a> = &'a mut Analysis;

    type Out = ControlFlow<()>;

    fn default(&self, _: &mut Analysis, _: &Type) -> ControlFlow<()> {
        ControlFlow::Continue(())
    }

    fn alias_type(&self, a: &mut Analysis, t: &AliasType) -> ControlFlow<()> {
        let node = t.node.clone();
        self.0.visit_def_alias_type(a, &node)?;
        self.finalize_if_needed(a, &t.alias_type)?;
        FinalizeTypeDefs::new().visit_def_alias_type(a, &node)
    }

    fn array(&self, a: &mut Analysis, t: &Arc<ArrayType>) -> ControlFlow<()> {
        let node = t.node.clone();
        self.0.visit_def_array(a, &node)?;
        self.finalize_if_needed(a, &t.anon_array.elt_type)?;
        FinalizeTypeDefs::new().visit_def_array(a, &node)
    }

    fn vector(&self, a: &mut Analysis, t: &Arc<VectorType>) -> ControlFlow<()> {
        let node = t.node.clone();
        self.0.visit_def_vector(a, &node)?;
        if let Some(length_type) = t.length_type(a) {
            self.finalize_if_needed(a, &length_type)?;
        }
        self.finalize_if_needed(a, t.elt_type())?;
        FinalizeTypeDefs::new().visit_def_vector(a, &node)
    }

    fn enumeration(&self, a: &mut Analysis, t: &Arc<EnumType>) -> ControlFlow<()> {
        let node = t.node.clone();
        self.0.visit_def_enum(a, &node)?;
        FinalizeTypeDefs::new().visit_def_enum(a, &node)
    }

    fn struct_(&self, a: &mut Analysis, t: &Arc<StructType>) -> ControlFlow<()> {
        let node = t.node.clone();
        self.0.visit_def_struct(a, &node)?;
        // The reference iterates over `anonStruct.members`, a
        // `Map[Name, Type]` (EvalConstantExprs.scala, FinalizeType.struct)
        let members = fpp_scala::collections::collection_order(
            t.anon_struct.members.iter().collect(),
            |(name, _)| fpp_scala::hash::string_hash(name),
        );
        for (_, t1) in members {
            self.finalize_if_needed(a, t1)?;
        }
        FinalizeTypeDefs::new().visit_def_struct(a, &node)
    }
}

impl<'p, 'ast> FinalizeType<'p, 'ast> {
    // Query whether a type is finalized
    // A type is finalized if (1) it has a definition symbol S
    // and S is in the visited symbol set; or (2)
    // it has no definition symbol
    fn type_is_finalized(a: &Analysis, t: &Type) -> bool {
        match t.def_symbol() {
            Some(sym) => a.visited_symbol_set.contains(&sym),
            None => true,
        }
    }

    // Finalize a type if not already finalized
    fn finalize_if_needed(&self, a: &mut Analysis, t: &Type) -> ControlFlow<()> {
        if !Self::type_is_finalized(a, t) {
            self.ty(a, t)
        } else {
            ControlFlow::Continue(())
        }
    }

    // Get the finalized type for a type
    // For a type with a definition, the finalized type
    // is mapped to the definition in the type map
    // Otherwise the type is the finalized type
    fn get_finalized_type(a: &Analysis, t: &Arc<Type>) -> Arc<Type> {
        match t.def_node_id() {
            Some(id) => a.type_map.get(&id).cloned().unwrap_or_else(|| t.clone()),
            None => t.clone(),
        }
    }
}
