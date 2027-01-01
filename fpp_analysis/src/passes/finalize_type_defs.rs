use crate::Analysis;
use crate::analyzers::analyzer::Analyzer;
use crate::analyzers::type_expression_analyzer::TypeExpressionAnalyzer;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{
    AliasType, AnonArrayType, AnonArrayValue, AnonStructType, AnonVectorType, ArrayType,
    ArrayValue, Format, StructType, StructValue, Symbol, Type, Value, VectorType, VectorValue,
};
use crate::semantics::{Primitive, PrimitiveInt, Signedness};
use crate::semantics::{RangeBound, RangeType, StringSize, SymbolInterface};
use fpp_ast::{
    AstNode, DefAliasType, DefArray, DefEnum, DefModuleTemplate, DefStruct, DefVector, Expr,
    LitString, Node, RangeBoundKind, TemplateParam, TypeName, TypeNameKind, Visitor,
};
use fpp_core::Spanned;
use num_traits::ToPrimitive;
use rustc_hash::FxHashMap as HashMap;
use std::cell::RefCell;
use std::ops::{ControlFlow, Deref};
use std::sync::Arc;

/// Finalize type definitions. Update the types of uses (type names) that
/// refer to the definitions.
///
/// The visited symbol set holds the definitions finalized in the current
/// translation unit. As in the reference, a definition is finalized again
/// in each translation unit that defines or uses it, and each time its
/// default value takes the type of the time before: the Scala hash of a
/// type, and so the order of the hash collections that hold it
/// (`fpp_scala`), depends on how often it was finalized. The errors of a
/// definition are reported the first time only.
pub struct FinalizeTypeDefs<'ast> {
    super_: TypeExpressionAnalyzer<'ast, Self>,
    /// The types that [`Self::finalized_def`] computed for definitions that
    /// it left unvisited, by definition node, since the visited symbol set
    /// was last emptied.
    ///
    /// The reference computes such a type again at every use. The result is
    /// the same each time: it depends on the type the definition had before
    /// and on the values of its expressions, which this pass does not change,
    /// and on the types of the definitions it uses, which are either computed
    /// the same way or, once visited, hold the type that the same computation
    /// gave. Computing it once keeps a chain of n definitions that each use
    /// the next (`struct S0 { x: S1 }` ...) at n types instead of n^2 / 2.
    finalized: RefCell<HashMap<fpp_core::Node, Option<Arc<Type>>>>,
}

impl<'ast> Default for FinalizeTypeDefs<'ast> {
    fn default() -> Self {
        Self::new()
    }
}

impl<'ast> FinalizeTypeDefs<'ast> {
    pub fn new() -> FinalizeTypeDefs<'ast> {
        Self {
            super_: TypeExpressionAnalyzer::new(),
            finalized: RefCell::default(),
        }
    }
}

impl<'ast> Visitor<'ast> for FinalizeTypeDefs<'ast> {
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

    /// Expressions are not visited: a type name inside an expression (the
    /// operand of a `sizeof`) is not a use that this pass finalizes.
    fn visit_expr(&self, _: &mut Self::State, _: &'ast Expr) -> ControlFlow<Self::Break> {
        ControlFlow::Continue(())
    }

    /// The reference empties the visited symbol set for each translation
    /// unit (FinalizeTypeDefs.scala, `transUnit`): a definition is finalized
    /// again in each file that defines or uses it
    fn visit_trans_unit(
        &self,
        a: &mut Self::State,
        node: &'ast fpp_ast::TransUnit,
    ) -> ControlFlow<Self::Break> {
        a.visited_symbol_set.clear();
        self.finalized.borrow_mut().clear();
        fpp_ast::Walkable::walk(node, a, self)
    }

    fn visit_type_name(&self, a: &mut Self::State, node: &'ast TypeName) -> ControlFlow<()> {
        self.type_name_node(a, node)?;
        ControlFlow::Continue(())
    }

    fn visit_def_alias_type(
        &self,
        a: &mut Self::State,
        node: &'ast DefAliasType,
    ) -> ControlFlow<Self::Break> {
        self.visit_if_needed(a, node, |a| {
            let def = a.interned_def(node);
            // Visit the referenced type
            let referenced_type = self.type_name_node(a, &node.type_name)?;
            // Update A in the type map
            a.assign_type(
                node.node_id,
                Arc::new(Type::Alias(AliasType {
                    node: def,
                    alias_type: referenced_type,
                })),
            );
            ControlFlow::Continue(())
        })
    }

    fn visit_def_array(
        &self,
        a: &mut Self::State,
        node: &'ast DefArray,
    ) -> ControlFlow<Self::Break> {
        self.visit_if_needed(a, node, |a| {
            let def = a.interned_def(node);
            // The type of this node before it is finalized
            let def_ty = a.type_map.get(&node.node_id).cloned();
            // Visit the element type of A, to update its members
            let elt_type = self.type_name_node(a, &node.elt_type)?;
            // Update the size and element type in A
            if !a.value_map.contains_key(&node.size.node_id) {
                a.skip("the size of an array type");
                return ControlFlow::Continue(());
            }
            let size = match a.get_array_size(node.size.node_id, node.size.span()) {
                Ok(size) => size,
                Err(err) => {
                    err.emit();
                    return ControlFlow::Break(());
                }
            };
            let anon_array = AnonArrayType {
                size: Some(size as usize),
                elt_type: elt_type.clone(),
            };
            // The reference copies the type with the new element type: a
            // type finalized before keeps its default value, whose type is
            // the type as it was then
            let previous = match def_ty.as_deref() {
                Some(Type::Array(previous)) => Some(previous.clone()),
                _ => None,
            };
            let finalized_before = previous.as_ref().is_some_and(|t| t.default.is_some());
            let mut array_type = ArrayType {
                node: def,
                anon_array,
                default: previous.as_ref().and_then(|t| t.default.clone()),
                format: previous.as_ref().and_then(|t| t.format.clone()),
            };
            // Compute the default value
            let array_type_arc = Arc::new(array_type.clone());
            let default = match &node.default {
                Some(default) => {
                    let ty = Arc::new(Type::Array(array_type_arc));
                    match Self::default_value(a, default, def_ty.as_ref(), &ty)? {
                        Some(Value::Array(v)) => Some(v),
                        _ => None,
                    }
                }
                None => {
                    match Arc::new(Type::AnonArray(array_type.anon_array.clone())).default_value() {
                        Some(Value::AnonArray(anon_array)) => Some(ArrayValue {
                            anon_array,
                            ty: array_type_arc,
                        }),
                        _ => None,
                    }
                }
            };
            // Compute the format, once: its errors are reported once
            let format = match finalized_before {
                true => array_type.format.take(),
                false => node
                    .format
                    .as_ref()
                    .and_then(|format| Self::format(format, &elt_type)),
            };
            // Update the default value and format in A
            array_type.default = default;
            array_type.format = format;
            // Update A in the type map
            a.assign_type(node.node_id, Arc::new(Type::Array(Arc::new(array_type))));
            ControlFlow::Continue(())
        })
    }

    fn visit_def_vector(
        &self,
        a: &mut Self::State,
        node: &'ast DefVector,
    ) -> ControlFlow<Self::Break> {
        self.visit_if_needed(a, node, |a| {
            let def = a.interned_def(node);
            // The type of this node before it is finalized
            let def_ty = a.type_map.get(&node.node_id).cloned();
            // Visit the element type and the length representation type, to
            // update their members
            let length_rep_type = match &node.length_rep_type {
                Some(type_name) => Some(self.type_name_node(a, type_name)?),
                None => None,
            };
            let elt_type = self.type_name_node(a, &node.elt_type)?;
            if !a.value_map.contains_key(&node.size.node_id) {
                a.skip("the maximum size of a vector type");
                return ControlFlow::Continue(());
            }
            let max_size = match a.get_array_size(node.size.node_id, node.size.span()) {
                Ok(size) => size as usize,
                Err(err) => {
                    err.emit();
                    return ControlFlow::Break(());
                }
            };
            // As for an array, a type finalized before keeps its format
            let previous = match def_ty.as_deref() {
                Some(Type::Vector(previous)) => Some(previous.clone()),
                _ => None,
            };
            let finalized_before = previous.as_ref().is_some_and(|t| t.default.is_some());
            let mut vector_type = VectorType {
                node: def,
                elt_type: elt_type.clone(),
                anon_vector: AnonVectorType {
                    elt_type: Some(elt_type.clone()),
                },
                max_size: Some(max_size),
                // An error of `CheckTypeUses` leaves the type out
                length_rep_type: length_rep_type.filter(|_| {
                    previous
                        .as_ref()
                        .is_none_or(|t| t.length_rep_type.is_some())
                }),
                default: None,
                format: None,
            };
            Self::check_length_type(a, node, &vector_type)?;
            // Compute the default value: with none specified, it has no elements
            let vector_type_arc = Arc::new(vector_type.clone());
            let default = match &node.default {
                Some(default) => {
                    let ty = Arc::new(Type::Vector(vector_type_arc));
                    match Self::default_value(a, default, def_ty.as_ref(), &ty)? {
                        Some(Value::Vector(v)) => Some(v),
                        _ => None,
                    }
                }
                None => Some(VectorValue {
                    elements: AnonArrayValue::new(vec![]),
                    ty: vector_type_arc,
                }),
            };
            // Compute the format, once: its errors are reported once
            vector_type.format = match finalized_before {
                true => previous.and_then(|t| t.format.clone()),
                false => (node.format.as_ref()).and_then(|format| Self::format(format, &elt_type)),
            };
            vector_type.default = default;
            a.assign_type(node.node_id, Arc::new(Type::Vector(Arc::new(vector_type))));
            ControlFlow::Continue(())
        })
    }

    fn visit_def_enum(&self, a: &mut Self::State, node: &'ast DefEnum) -> ControlFlow<Self::Break> {
        self.visit_if_needed(a, node, |a| {
            // `CheckTypeUses` always enters an enum type for the definition node.
            let mut enum_type = match a
                .type_map
                .get(&node.node_id)
                .expect("the type of the node is in the type map")
                .deref()
            {
                Type::Enum(ty) => ty.deref().clone(),
                _ => panic!("expected enum type"),
            };
            let default = match &node.default {
                Some(default) => a.value_map.get(&default.node_id).cloned(),
                None => match node.constants.first() {
                    None => None,
                    Some(first_constant) => a.value_map.get(&first_constant.node_id).cloned(),
                },
            };
            enum_type.default = match default {
                Some(Value::EnumConstant(v)) => Some(v),
                _ => None,
            };
            a.assign_type(node.node_id, Arc::new(Type::Enum(Arc::new(enum_type))));
            ControlFlow::Continue(())
        })
    }

    fn visit_def_struct(
        &self,
        a: &mut Self::State,
        node: &'ast DefStruct,
    ) -> ControlFlow<Self::Break> {
        self.visit_if_needed(a, node, |a| {
            let def = a.interned_def(node);
            // The type of this node before it is finalized
            let def_ty = a.type_map.get(&node.node_id).cloned();
            // Visit the anonymous struct type of S, to update its members
            let mut members = Vec::with_capacity(node.members.len());
            for member in &node.members {
                let member_type = self.type_name_node(a, &member.type_name)?;
                members.push((member.name.data.clone(), member_type));
            }
            // Update the anonymous struct type of S
            // As for an array, a type finalized before keeps its default
            // value, sizes and formats
            let previous = match def_ty.as_deref() {
                Some(Type::Struct(previous)) => Some(previous.clone()),
                _ => None,
            };
            let finalized_before = previous.as_ref().is_some_and(|t| t.default.is_some());
            let mut struct_type = StructType {
                node: def,
                anon_struct: AnonStructType { members },
                default: previous.as_ref().and_then(|t| t.default.clone()),
                sizes: previous
                    .as_ref()
                    .map(|t| t.sizes.clone())
                    .unwrap_or_default(),
                formats: previous
                    .as_ref()
                    .map(|t| t.formats.clone())
                    .unwrap_or_default(),
            };
            // Compute the default value
            let struct_type_arc = Arc::new(struct_type.clone());
            let default = match &node.default {
                Some(default) => {
                    let ty = Arc::new(Type::Struct(struct_type_arc));
                    match Self::default_value(a, default, def_ty.as_ref(), &ty)? {
                        Some(Value::Struct(v)) => Some(v),
                        _ => None,
                    }
                }
                None => match Arc::new(Type::AnonStruct(struct_type.anon_struct.clone()))
                    .default_value()
                {
                    Some(Value::AnonStruct(anon_struct)) => Some(StructValue {
                        anon_struct,
                        ty: struct_type_arc,
                    }),
                    _ => None,
                },
            };
            // Compute the sizes
            for member in &node.members {
                let Some(size) = &member.size else { continue };
                if !a.value_map.contains_key(&size.node_id) {
                    continue;
                }
                match a.get_array_size(size.node_id, size.span()) {
                    Ok(n) => {
                        struct_type.sizes.insert(member.name.data.clone(), n as u32);
                    }
                    Err(err) => {
                        err.emit();
                        return ControlFlow::Break(());
                    }
                }
            }
            // Compute the formats, once: their errors are reported once
            let members = match finalized_before {
                true => &[][..],
                false => &node.members[..],
            };
            for (member, (_, member_type)) in
                members.iter().zip(struct_type.anon_struct.members.iter())
            {
                if let Some(format) = member
                    .format
                    .as_ref()
                    .and_then(|format| Self::format(format, member_type))
                {
                    struct_type.formats.insert(member.name.data.clone(), format);
                }
            }
            // Update the default value, sizes, and formats in S
            struct_type.default = default;
            // Update S in the type map
            a.assign_type(node.node_id, Arc::new(Type::Struct(Arc::new(struct_type))));
            ControlFlow::Continue(())
        })
    }

    /// A module template is analyzed where it is expanded. At the definition,
    /// only the types of its constant parameters are visited.
    fn visit_def_module_template(
        &self,
        a: &mut Self::State,
        node: &'ast DefModuleTemplate,
    ) -> ControlFlow<Self::Break> {
        for param in &node.params {
            if let TemplateParam::Constant(param) = param {
                self.visit_type_name(a, &param.type_name)?;
            }
        }
        ControlFlow::Continue(())
    }
}

impl<'ast> FinalizeTypeDefs<'ast> {
    /// Runs `visitor` on a definition node and then adds the definition
    /// symbol to the visited symbol set
    fn visit_if_needed<N: AstNode>(
        &self,
        a: &mut Analysis,
        node: &N,
        visitor: impl FnOnce(&mut Analysis) -> ControlFlow<()>,
    ) -> ControlFlow<()> {
        let Some(symbol) = a.get_symbol(node) else {
            a.skip("the symbol of a definition");
            return ControlFlow::Continue(());
        };
        // The walk comes to each definition once, and a use that finalizes
        // one takes it out of the set again (`finalized_def`): there is no
        // earlier visit to find here
        visitor(a)?;
        a.visited_symbol_set.insert(symbol);
        ControlFlow::Continue(())
    }

    /// Computes the finalized type of a definition that a type refers to.
    ///
    /// The reference finalizes the definition and keeps the type only
    /// (FinalizeTypeDefs.scala, `TypeVisitor`: `for (a <- defArrayAnnotatedNode(a, t.node))
    /// yield a.typeMap(t.node._2.id)` drops the updated analysis). So the
    /// definition keeps the type it had, and is not marked as visited: it is
    /// finalized again at its next use, and at the definition itself.
    fn finalized_def<N: AstNode>(
        &self,
        a: &mut Analysis,
        def: &N,
        visit: impl FnOnce(&mut Analysis) -> ControlFlow<()>,
    ) -> ControlFlow<(), Option<Arc<Type>>> {
        let id = def.id();
        let symbol = match a.get_symbol(def) {
            Some(symbol) if !a.visited_symbol_set.contains(&symbol) => symbol,
            _ => return ControlFlow::Continue(a.type_map.get(&id).cloned()),
        };
        if let Some(finalized) = self.finalized.borrow().get(&id) {
            return ControlFlow::Continue(finalized.clone());
        }
        let before = a.type_map.get(&id).cloned();
        // As the member that the definition is: one whose error is
        // reported here is left out, and not finalized again
        a.member(id, visit)?;
        a.visited_symbol_set.remove(&symbol);
        let finalized = match before {
            Some(before) => a.type_map.insert(id, before),
            None => a.type_map.remove(&id),
        };
        self.finalized.borrow_mut().insert(id, finalized.clone());
        ControlFlow::Continue(finalized)
    }

    /// Finalizes the type named by a type name, and records and returns it
    pub(crate) fn type_name_node(
        &self,
        a: &mut Analysis,
        node: &'ast TypeName,
    ) -> ControlFlow<(), Arc<Type>> {
        let ty = self.finalized_type(a, node)?;
        a.assign_type(node.node_id, ty.clone());
        ControlFlow::Continue(ty)
    }

    /// Computes the finalized type named by a type name, without recording it
    /// as the type of the type name: the definition the name refers to is
    /// finalized, and the size of a `string size n` type is evaluated and
    /// checked. This is Scala's TypeVisitor applied to the type of the type
    /// name; the type of a `string size n` type name does not hold the size
    /// expression, so the type is reached through the type name.
    pub(crate) fn finalized_type(
        &self,
        a: &mut Analysis,
        node: &'ast TypeName,
    ) -> ControlFlow<(), Arc<Type>> {
        let finalized = match &node.kind {
            TypeNameKind::QualIdent(q) => match a.use_def_map.get(&q.id()).cloned() {
                Some(Symbol::AliasType(def)) => self.finalized_def(a, def.deref(), |a| {
                    self.visit_def_alias_type(a, def.deref())
                })?,
                Some(Symbol::ArrayType(def)) => {
                    self.finalized_def(a, def.deref(), |a| self.visit_def_array(a, def.deref()))?
                }
                Some(Symbol::VectorType(def)) => {
                    self.finalized_def(a, def.deref(), |a| self.visit_def_vector(a, def.deref()))?
                }
                Some(Symbol::EnumType(def)) => {
                    self.finalized_def(a, def.deref(), |a| self.visit_def_enum(a, def.deref()))?
                }
                Some(Symbol::StructType(def)) => {
                    self.finalized_def(a, def.deref(), |a| self.visit_def_struct(a, def.deref()))?
                }
                // A type parameter names the type its argument names
                Some(Symbol::TemplateTypeArg { value, .. }) => {
                    Some(self.finalized_type(a, value.deref())?)
                }
                // A state machine names its state enum (see
                // `CheckTypeUses`): the reference finalizes the type of
                // the name, whatever symbol the name refers to
                Some(_) => match a.type_map.get(&node.node_id).cloned().as_deref() {
                    Some(Type::Enum(ty)) => {
                        let def = ty.node.clone();
                        self.finalized_def(a, def.deref(), |a| self.visit_def_enum(a, def.deref()))?
                    }
                    _ => None,
                },
                None => None,
            },
            TypeNameKind::Range {
                type_name,
                lower_kind,
                lower,
                upper,
                upper_kind,
            } => {
                let base_type = self.finalized_type(a, type_name)?;
                Some(Self::range_type(
                    a,
                    &base_type,
                    (*lower_kind, lower),
                    (*upper_kind, upper),
                )?)
            }
            TypeNameKind::String(Some(size)) => match a.value_map.get(&size.node_id) {
                Some(v) => match Self::string_size(a, size, v) {
                    Ok(size) => Some(Arc::new(Type::String(Some(size)))),
                    Err(err) => {
                        err.emit();
                        return ControlFlow::Break(());
                    }
                },
                None => None,
            },
            _ => None,
        };

        // `CheckTypeUses` normally gives every type name it reaches an entry.
        // Fall back to the shared unknown type rather than assuming that: a
        // type name with no entry must degrade to an unknown type, not abort
        // the compiler (which would also take down `fpp_lsp_server`).
        let ty = match finalized.or_else(|| a.type_map.get(&node.node_id).cloned()) {
            Some(ty) => ty,
            None => a.unknown_type(node.span()),
        };
        ControlFlow::Continue(ty)
    }

    /// Computes the size of a string type from the value `v` of its size
    /// expression: a value of `FwSizeStoreType` that fits in an `i32`
    fn string_size(a: &Analysis, size: &Expr, v: &Value) -> SemanticResult<StringSize> {
        let store_type = a
            .framework_definitions
            .type_map
            .get("FwSizeStoreType")
            .and_then(|symbol| a.type_map.get(&symbol.node()))
            .map_or_else(|| Arc::new(Type::Integer), Type::underlying_type);
        let loc = size.span();
        let converted = Analysis::convert_value_to_type(loc, v, &store_type)?;
        let size_v = converted.as_integer().unwrap_or_default();
        match size_v.to_i128() {
            Some(n) if Type::is_valid_string_size(n) => Ok(StringSize {
                size: n,
                value: Arc::new(v.clone()),
            }),
            _ => Err(SemanticError::InvalidStringSize { loc, size: size_v }),
        }
    }

    /// Computes the values of the bounds of a range type, converted to the
    /// base type, and checks that the range has a value (spec, Type Names,
    /// Range Type Names)
    fn range_type(
        a: &mut Analysis,
        base_type: &Arc<Type>,
        lower: (RangeBoundKind, &Option<Expr>),
        upper: (RangeBoundKind, &Option<Expr>),
    ) -> ControlFlow<(), Arc<Type>> {
        // `CheckExprTypes` reported another base type
        let is_valid_base = matches!(
            Type::underlying_type(base_type).deref(),
            Type::PrimitiveInt(_) | Type::Float(_)
        );
        let bound = |(kind, e): (RangeBoundKind, &Option<Expr>)| -> SemanticResult<_> {
            let Some(e) = e else { return Ok(None) };
            let value = match a.value_map.get(&e.node_id) {
                Some(v) if is_valid_base && Type::convert(&v.get_type(), base_type).is_ok() => {
                    Some(Analysis::convert_value_to_type(e.span(), v, base_type)?)
                }
                _ => None,
            };
            Ok(Some(RangeBound {
                kind,
                node: Arc::new(e.clone()),
                value,
            }))
        };
        let range = bound(lower).and_then(|lower| {
            let range = RangeType {
                base_type: base_type.clone(),
                lower,
                upper: bound(upper)?,
            };
            // The default value of a range that has values is one of them
            let first = range.lower.as_ref().or(range.upper.as_ref());
            match first {
                Some(bound)
                    if is_valid_base
                        && !range
                            .default_value()
                            .is_some_and(|v| range.is_valid_value(&v)) =>
                {
                    Err(SemanticError::InvalidType {
                        loc: bound.node.span(),
                        msg: format!("range type {range} contains no values"),
                        notes: vec![],
                    })
                }
                _ => Ok(range),
            }
        });
        match range {
            Ok(range) => ControlFlow::Continue(Arc::new(Type::Range(Arc::new(range)))),
            Err(err) => {
                err.emit();
                ControlFlow::Break(())
            }
        }
    }

    /// Checks that the length representation type of a vector type has each
    /// length of a value. The specification does not ask for it; without it,
    /// the generated code would store another length (docs/DEVIATIONS.md).
    fn check_length_type(a: &Analysis, node: &DefVector, ty: &VectorType) -> ControlFlow<()> {
        let max_size = ty.max_size.unwrap_or_default();
        let length_type = ty.length_type(a).map(|t| Type::underlying_type(&t));
        let bits = match length_type.as_deref() {
            Some(Type::PrimitiveInt(kind)) => match kind.signedness() {
                Signedness::Signed => kind.bit_width() - 1,
                Signedness::Unsigned => kind.bit_width(),
            },
            _ => return ControlFlow::Continue(()),
        };
        if bits >= usize::BITS || max_size >> bits == 0 {
            return ControlFlow::Continue(());
        }
        SemanticError::InvalidType {
            loc: node.size.span(),
            msg: format!(
                "maximum size {max_size} does not fit in the length representation type {}",
                match &node.length_rep_type {
                    Some(_) => length_type.expect("the type is known").to_string(),
                    None => "FwSizeStoreType".to_string(),
                }
            ),
            notes: vec![],
        }
        .emit();
        ControlFlow::Break(())
    }

    /// Computes a default value for a definition of type `ty`. The value of the
    /// default expression is converted to the type, which now has its array
    /// sizes; a default whose expression type does not convert to `def_ty`,
    /// the type of the definition before it was finalized, is reported by
    /// `CheckExprTypes` and not checked again here.
    fn default_value(
        a: &Analysis,
        default: &Expr,
        def_ty: Option<&Arc<Type>>,
        ty: &Arc<Type>,
    ) -> ControlFlow<(), Option<Value>> {
        let Some(v) = a.value_map.get(&default.node_id) else {
            return ControlFlow::Continue(None);
        };
        let checked = match (a.type_map.get(&default.node_id), def_ty) {
            (Some(expr_ty), Some(def_ty)) => Type::convert(expr_ty, def_ty).is_ok(),
            _ => true,
        };
        if !checked {
            // `CheckExprTypes` reported that the types do not convert
            return ControlFlow::Continue(None);
        }
        if let Err(err) = Analysis::convert_types(default.span(), &v.get_type(), ty) {
            err.emit();
            return ControlFlow::Break(());
        }
        match Analysis::convert_value_to_type(default.span(), v, ty) {
            Ok(v) => ControlFlow::Continue(Some(v)),
            Err(err) => {
                err.emit();
                ControlFlow::Break(())
            }
        }
    }

    /// Computes a format for the values of a type, reporting an invalid format
    /// string
    fn format(node: &LitString, ty: &Arc<Type>) -> Option<Format> {
        match Analysis::compute_format(node, std::slice::from_ref(ty)) {
            Ok(format) => Some(format),
            Err(err) => {
                err.emit();
                None
            }
        }
    }
}
