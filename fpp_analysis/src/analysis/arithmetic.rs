//! The common types and the arithmetic of expression nodes.

use crate::analysis::Analysis;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{MathError, MathResult, Type, Value};
use fpp_core::{Span, Spanned};
use num_bigint::BigInt;
use num_traits::Signed;
use std::sync::Arc;

impl Analysis {
    /// Compute the common type for a list of node Ids
    pub(crate) fn common_type_of_nodes(
        &self,
        nodes: &[fpp_core::Node],
        empty_list_error: SemanticError,
    ) -> SemanticResult<Arc<Type>> {
        let Some((first_node_id, rest)) = nodes.split_first() else {
            return Err(empty_list_error);
        };
        let mut prev_node_id = *first_node_id;
        let mut prev_type = self.type_map[first_node_id].clone();
        for node_id in rest {
            let current_type = &self.type_map[node_id];
            let loc = prev_node_id.span();
            prev_type = Analysis::common_type(&prev_type, current_type, loc)?;
            prev_node_id = *node_id;
        }
        Ok(prev_type)
    }

    /// The type of a vector expression with the elements `elts`, each of which
    /// has a type
    pub(crate) fn vector_expr_type(
        &self,
        elts: &[fpp_ast::Expr],
    ) -> SemanticResult<crate::semantics::AnonVectorType> {
        let elt_type = match elts.first() {
            None => None,
            Some(first) => {
                let ids: Vec<fpp_core::Node> = elts.iter().map(|e| e.node_id).collect();
                let no_elements = SemanticError::EmptyArray { loc: first.span() };
                Some(self.common_type_of_nodes(&ids, no_elements)?)
            }
        };
        Ok(crate::semantics::AnonVectorType { elt_type })
    }

    /// The index of a subscript expression whose index is not in a list of
    /// `len` elements
    pub(crate) fn index_out_of_bounds(
        e2: &fpp_ast::Expr,
        index: &num_bigint::BigInt,
        len: usize,
    ) -> SemanticError {
        SemanticError::InvalidIntValue {
            loc: e2.span(),
            v: Some(index.clone()),
            msg: match len {
                0 => "index value is out of range: there are no elements".to_string(),
                _ => format!("index value is not in the range [0, {}]", len - 1),
            },
        }
    }

    /// Compute the common type for two node Ids
    pub(crate) fn common_type_of_node_pair(
        &self,
        id1: fpp_core::Node,
        id2: fpp_core::Node,
        error_loc: Span,
    ) -> SemanticResult<Arc<Type>> {
        let t1 = &self.type_map[&id1];
        let t2 = &self.type_map[&id2];
        Analysis::common_type(t1, t2, error_loc)
    }

    /// Add two nodes
    pub(crate) fn add(&self, id1: fpp_core::Node, id2: fpp_core::Node) -> SemanticResult<Value> {
        let v1 = &self.value_map[&id1];
        let v2 = &self.value_map[&id2];
        Analysis::arithmetic_result(v1.add(v2), "addition failed", id1)
    }

    /// Subtract one node from another
    pub(crate) fn sub(&self, id1: fpp_core::Node, id2: fpp_core::Node) -> SemanticResult<Value> {
        let v1 = &self.value_map[&id1];
        let v2 = &self.value_map[&id2];
        Analysis::arithmetic_result(v1.sub(v2), "subtraction failed", id1)
    }

    /// Multiply two nodes
    pub(crate) fn mul(&self, id1: fpp_core::Node, id2: fpp_core::Node) -> SemanticResult<Value> {
        let v1 = &self.value_map[&id1];
        let v2 = &self.value_map[&id2];
        Analysis::arithmetic_result(v1.mul(v2), "multiplication failed", id1)
    }

    /// Divide one node by another
    pub(crate) fn div(&self, id1: fpp_core::Node, id2: fpp_core::Node) -> SemanticResult<Value> {
        let v1 = &self.value_map[&id1];
        let v2 = &self.value_map[&id2];
        if v2.is_zero() {
            let loc = id2.span();
            Err(SemanticError::DivisionByZero { loc })
        } else {
            Analysis::arithmetic_result(v1.div(v2), "division failed", id1)
        }
    }

    /// Left shift an integer value
    pub(crate) fn lshift(&self, id1: fpp_core::Node, id2: fpp_core::Node) -> SemanticResult<Value> {
        self.shift(id1, id2, Value::shl, "left shift")
    }

    /// Right shift an integer value
    pub(crate) fn rshift(&self, id1: fpp_core::Node, id2: fpp_core::Node) -> SemanticResult<Value> {
        self.shift(id1, id2, Value::shr, "right shift")
    }

    /// Helper method to shift v1 by v2, checking that v2 is a valid shift amount
    ///
    /// A shift operand of an integer type may hold a floating-point value:
    /// negating a value of an alias of a floating-point type has type Integer.
    /// Such an operand is an error, as an operand of a floating-point type is.
    fn shift(
        &self,
        id1: fpp_core::Node,
        id2: fpp_core::Node,
        op: fn(&Value, &Value) -> MathResult,
        op_name: &str,
    ) -> SemanticResult<Value> {
        let v1 = &self.value_map[&id1];
        let v2 = &self.value_map[&id2];
        let not_an_integer = |id: fpp_core::Node, v: &Value| SemanticError::InvalidType {
            loc: id.span(),
            msg: format!("{} is not an integer or enum type", v.get_type()),
            notes: vec![],
        };

        let Some(shift_amount) = v2.as_integer() else {
            return Err(
                not_an_integer(id2, v2).reference_internal_error(format_args!(
                    "{op_name}: shift amount is not an integer"
                )),
            );
        };

        if shift_amount.is_negative() || shift_amount > BigInt::from(255) {
            let loc = id2.span();
            Err(SemanticError::InvalidShiftAmount { loc })
        } else {
            match op(v1, v2) {
                Ok(v) => Ok(v),
                Err(_) => Err(not_an_integer(id1, v1)
                    .reference_internal_error(format_args!("{op_name} failed"))),
            }
        }
    }

    /// Negate a value
    pub(crate) fn neg(&self, id: fpp_core::Node) -> SemanticResult<Value> {
        let v = &self.value_map[&id];
        Analysis::arithmetic_result(v.negate(), "negation failed", id)
    }

    /// The value computed by an arithmetic operation on the operand `id`.
    /// The operands of an operation that type checks are numbers, or strings
    /// for addition. The size expression of an alias of a string type is
    /// evaluated without a type check, as in the reference, which ends with
    /// the internal error `failure` when the operation has no result.
    fn arithmetic_result(
        result: MathResult,
        failure: &str,
        id: fpp_core::Node,
    ) -> SemanticResult<Value> {
        result.map_err(|e| {
            if matches!(e, MathError::StringOverflow) {
                return SemanticError::InvalidType {
                    loc: id.span(),
                    msg: "string length out of range".to_string(),
                    notes: vec![],
                }
                .reference_exception(
                    "java.lang.OutOfMemoryError: Overflow: String length out of range",
                );
            }
            if matches!(e, MathError::IntegerOverflow) {
                return SemanticError::InvalidType {
                    loc: id.span(),
                    msg: "integer out of range".to_string(),
                    notes: vec![],
                }
                .reference_exception(
                    "java.lang.ArithmeticException: BigInteger would overflow supported range",
                );
            }
            SemanticError::InvalidType {
                loc: id.span(),
                msg: failure.to_string(),
                notes: vec![],
            }
            .reference_internal_error(failure)
        })
    }
}
