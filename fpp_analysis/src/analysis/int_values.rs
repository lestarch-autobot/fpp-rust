//! The integer values of AST nodes, with the range checks of the reference.

use crate::analysis::Analysis;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{ImpliedUse, ImpliedUseKind, IntegerValue, Type, Value};
use fpp_ast::Expr;
use fpp_core::{Span, Spanned};
use num_bigint::BigInt;
use num_traits::{Signed, ToPrimitive};
use std::sync::Arc;

impl Analysis {
    /// Gets the integer value of an AST node, if it has one. An alias of
    /// [`Analysis::get_big_int_value`].
    pub fn get_int_value(&self, node: fpp_core::Node) -> Option<BigInt> {
        self.get_big_int_value(node)
    }

    /// Gets the integer value of an AST node, if it has one
    pub fn get_big_int_value(&self, node: fpp_core::Node) -> Option<BigInt> {
        match self
            .value_map
            .get(&node)
            .and_then(|v| v.convert(&Arc::new(Type::Integer)))
        {
            Some(Value::Integer(IntegerValue(v))) => Some(v),
            _ => None,
        }
    }

    /// The value of the subscript `index` of `array`. That of a vector is
    /// converted to an integer (spec, Array Subscript Expressions); that of an
    /// array is not, for the reference fails on one that is no integer.
    pub(crate) fn index_value(&self, array: &Expr, index: &Expr) -> Option<Value> {
        let value = self.value_map.get(&index.node_id)?;
        match self.value_map.get(&array.node_id) {
            Some(Value::Vector(_) | Value::AnonVector(_)) => {
                (value.convert(&Type::Integer.into())).or_else(|| Some(value.clone()))
            }
            _ => Some(value.clone()),
        }
    }

    /// Gets the implied uses for an AST node
    pub fn get_implied_uses(&self, kind: ImpliedUseKind, id: fpp_core::Node) -> Vec<ImpliedUse> {
        match self.implied_use_map.get(&id) {
            // The implied uses of a kind are a Scala `Set`, filled in the
            // order of `uses` (ConstructImpliedUseMap.scala)
            Some(uses) => fpp_scala::collections::collection_order(
                uses.get(kind).to_vec(),
                ImpliedUse::scala_hash,
            ),
            None => Vec::new(),
        }
    }

    /// Gets the integer value of an AST node. A node with no value has the
    /// value 0; a value that has no integer part (an infinity or NaN) is an
    /// error.
    pub fn get_big_int_value_checked(
        &self,
        node: fpp_core::Node,
        loc: Span,
    ) -> SemanticResult<BigInt> {
        let Some(v) = self.value_map.get(&node) else {
            return Ok(BigInt::ZERO);
        };
        match Analysis::convert_value_to_type(loc, v, &Arc::new(Type::Integer))? {
            Value::Integer(IntegerValue(v)) => Ok(v),
            _ => Ok(BigInt::ZERO),
        }
    }

    /// Gets an int value from an AST node: an integer in the range of an
    /// `i32`. A node with no value has the value 0.
    pub fn get_int_value_checked(&self, node: fpp_core::Node, loc: Span) -> SemanticResult<i128> {
        let v = self.get_big_int_value_checked(node, loc)?;
        match v.to_i32() {
            Some(v) => Ok(v.into()),
            None => Err(SemanticError::InvalidIntValue {
                loc,
                v: Some(v),
                msg: "value out of range".to_string(),
            }),
        }
    }

    /// Gets a nonnegative integer value from an AST node
    pub fn get_nonnegative_big_int_value(
        &self,
        node: fpp_core::Node,
        loc: Span,
    ) -> SemanticResult<BigInt> {
        let v = self.get_big_int_value_checked(node, loc)?;
        if v.is_negative() {
            Err(SemanticError::InvalidIntValue {
                loc,
                v: Some(v),
                msg: "value may not be negative".to_string(),
            })
        } else {
            Ok(v)
        }
    }

    /// Gets a nonnegative int value from an AST node
    pub fn get_nonnegative_int_value(
        &self,
        node: fpp_core::Node,
        loc: Span,
    ) -> SemanticResult<i128> {
        let v = self.get_int_value_checked(node, loc)?;
        if v >= 0 {
            Ok(v)
        } else {
            Err(SemanticError::InvalidIntValue {
                loc,
                v: Some(v.into()),
                msg: "value may not be negative".to_string(),
            })
        }
    }

    /// Gets an optional integer value from an AST node
    pub fn get_big_int_value_opt(&self, expr: &Option<Expr>) -> SemanticResult<Option<BigInt>> {
        match expr {
            Some(e) if self.value_map.contains_key(&e.node_id) => {
                Ok(Some(self.get_big_int_value_checked(e.node_id, e.span())?))
            }
            _ => Ok(None),
        }
    }

    /// Gets an optional nonnegative integer value from an AST node
    pub fn get_nonnegative_big_int_value_opt(
        &self,
        expr: &Option<Expr>,
    ) -> SemanticResult<Option<BigInt>> {
        match expr {
            Some(e) => Ok(Some(
                self.get_nonnegative_big_int_value(e.node_id, e.span())?,
            )),
            None => Ok(None),
        }
    }

    /// Gets an optional nonnegative int value from an AST node
    pub fn get_nonnegative_int_value_opt(
        &self,
        expr: &Option<Expr>,
    ) -> SemanticResult<Option<i128>> {
        match expr {
            Some(e) => Ok(Some(self.get_nonnegative_int_value(e.node_id, e.span())?)),
            None => Ok(None),
        }
    }

    /// Gets an optional array size
    ///
    /// The size is 1 when the expression is absent. The size of a present
    /// expression is checked as [`Analysis::get_array_size`] checks it.
    pub fn get_array_size_opt(&self, expr: &Option<Expr>) -> SemanticResult<i128> {
        match expr {
            Some(e) => self.get_array_size(e.node_id, e.span()),
            None => Ok(1),
        }
    }

    /// Gets an array size from an AST node: an int value (in the i32 range)
    /// that is at least 1. A node with no value has size 1.
    pub fn get_array_size(
        &self,
        node: fpp_core::Node,
        loc: fpp_core::Span,
    ) -> SemanticResult<i128> {
        if !self.value_map.contains_key(&node) {
            return Ok(1);
        }
        let v = self.get_int_value_checked(node, loc)?;
        if v >= 1 {
            Ok(v)
        } else {
            Err(SemanticError::InvalidArraySize { loc, size: v })
        }
    }
}
