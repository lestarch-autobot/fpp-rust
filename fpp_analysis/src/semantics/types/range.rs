//! Range types, as `Type.Range` of the reference (`Type.scala`).

use super::{PrimitiveInt, Signedness, Type};
use crate::semantics::{FloatValue, PrimitiveIntegerValue, Value};
use fpp_ast::{Expr, FloatKind, IntegerKind, RangeBoundKind};
use num_bigint::BigInt;
use num_traits::Signed;
use std::cmp::Ordering;
use std::fmt::{Display, Formatter};
use std::ops::Deref;
use std::sync::Arc;

/// A range type `base_type in [lower, upper]`
///
/// The values of the type are values of the base type.
#[derive(Debug, Clone)]
pub struct RangeType {
    /// The base type
    pub base_type: Arc<Type>,
    /// The lower bound; `None` for `--`
    pub lower: Option<RangeBound>,
    /// The upper bound; `None` for `--`
    pub upper: Option<RangeBound>,
}

/// A bound of a range type
#[derive(Debug, Clone)]
pub struct RangeBound {
    /// Whether the bound is a value of the range
    pub kind: RangeBoundKind,
    /// The expression of the bound
    pub node: Arc<Expr>,
    /// The value of the bound, converted to the base type.
    /// `FinalizeTypeDefs` computes it; before that it is not known, and a
    /// bound that is not known is no bound.
    pub value: Option<Value>,
}

impl RangeBound {
    /// Whether a value that compares to the bound as `order` is on the side
    /// `inside` of it
    fn admits(&self, order: Option<Ordering>, inside: Ordering) -> bool {
        order == Some(inside)
            || (order == Some(Ordering::Equal) && self.kind == RangeBoundKind::Inclusive)
    }

    fn integer(&self) -> Option<&BigInt> {
        match &self.value {
            Some(Value::PrimitiveInteger(PrimitiveIntegerValue { value, .. })) => Some(value),
            _ => None,
        }
    }

    fn float(&self) -> Option<f64> {
        match &self.value {
            Some(Value::Float(FloatValue { value, .. })) => Some(*value),
            _ => None,
        }
    }
}

/// The least and the greatest value of a primitive integer type
pub fn integer_limits(kind: IntegerKind) -> (BigInt, BigInt) {
    use super::Primitive;
    let bits = kind.bit_width();
    match kind.signedness() {
        Signedness::Signed => {
            let bound = BigInt::from(1) << (bits - 1);
            (-&bound, bound - 1)
        }
        Signedness::Unsigned => (BigInt::ZERO, (BigInt::from(1) << bits) - 1),
    }
}

/// The least value of the type `kind` above `value`
fn next_up(value: f64, kind: FloatKind) -> f64 {
    match kind {
        FloatKind::F32 => f64::from((value as f32).next_up()),
        FloatKind::F64 => value.next_up(),
    }
}

/// The greatest value of the type `kind` below `value`
fn next_down(value: f64, kind: FloatKind) -> f64 {
    match kind {
        FloatKind::F32 => f64::from((value as f32).next_down()),
        FloatKind::F64 => value.next_down(),
    }
}

impl RangeType {
    /// The default value: the value of the range that is closest to zero
    /// (spec, Types, Default Values). If the range is empty, the result is a
    /// value that is not in the range.
    pub fn default_value(&self) -> Option<Value> {
        match Type::underlying_type(&self.base_type).deref() {
            Type::PrimitiveInt(kind) => {
                let in_range = |n: &BigInt| self.has_integer(n);
                let (min, max) = integer_limits(*kind);
                let from_lower = |n: &BigInt| match in_range(n) || *n == max {
                    true => n.clone(),
                    false => n + 1,
                };
                let from_upper = |n: &BigInt| match in_range(n) || *n == min {
                    true => n.clone(),
                    false => n - 1,
                };
                let lower = self.lower.as_ref().and_then(RangeBound::integer);
                let upper = self.upper.as_ref().and_then(RangeBound::integer);
                let value = if in_range(&BigInt::ZERO) {
                    BigInt::ZERO
                } else {
                    match lower.filter(|n| !n.is_negative()) {
                        // A lower bound that is not negative is closer to zero
                        Some(n) => from_lower(n),
                        // Otherwise zero is above the range, which has an
                        // upper bound
                        None => from_upper(upper?),
                    }
                };
                Some(Value::PrimitiveInteger(PrimitiveIntegerValue {
                    value,
                    kind: *kind,
                }))
            }
            Type::Float(kind) => {
                let in_range = |d: f64| self.has_float(d);
                let from_lower = |d: f64| match in_range(d) || d.is_nan() || d == f64::INFINITY {
                    true => d,
                    false => next_up(d, *kind),
                };
                let from_upper = |d: f64| match in_range(d) || d.is_nan() || d == f64::NEG_INFINITY
                {
                    true => d,
                    false => next_down(d, *kind),
                };
                let lower = self.lower.as_ref().and_then(RangeBound::float);
                let upper = self.upper.as_ref().and_then(RangeBound::float);
                let value = if in_range(0.0) {
                    0.0
                } else {
                    match lower.filter(|d| d.is_nan() || *d >= 0.0) {
                        Some(d) => from_lower(d),
                        None => from_upper(upper?),
                    }
                };
                Some(Value::Float(FloatValue { value, kind: *kind }))
            }
            // The base type is a primitive numeric type
            _ => self.base_type.default_value(),
        }
    }

    /// Whether `v`, a value of the base type, is a value of the range
    pub fn is_valid_value(&self, v: &Value) -> bool {
        match (v, Type::underlying_type(&self.base_type).deref()) {
            (Value::PrimitiveInteger(v), Type::PrimitiveInt(kind)) => {
                v.kind == *kind && self.has_integer(&v.value)
            }
            (Value::Float(v), Type::Float(kind)) => v.kind == *kind && self.has_float(v.value),
            _ => false,
        }
    }

    fn has_integer(&self, n: &BigInt) -> bool {
        self.admits(|bound| bound.integer().map(|w| n.partial_cmp(w)))
    }

    /// The comparison is that of IEEE 754: `-0.0` equals `+0.0`, and NaN is
    /// in no range that has a bound
    fn has_float(&self, d: f64) -> bool {
        self.admits(|bound| bound.float().map(|w| d.partial_cmp(&w)))
    }

    /// Whether the value that `compare` compares with a bound, if the value
    /// of the bound is known, is between the bounds
    fn admits(&self, compare: impl Fn(&RangeBound) -> Option<Option<Ordering>>) -> bool {
        let admits = |bound: &Option<RangeBound>, inside| {
            bound
                .as_ref()
                .is_none_or(|bound| compare(bound).is_none_or(|order| bound.admits(order, inside)))
        };
        admits(&self.lower, Ordering::Greater) && admits(&self.upper, Ordering::Less)
    }
}

impl Display for RangeType {
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        fn value(bound: &RangeBound) -> String {
            bound
                .value
                .as_ref()
                .map_or("?".to_string(), |v| v.to_string())
        }
        write!(f, "{} in ", self.base_type)?;
        match &self.lower {
            Some(b) if b.kind == RangeBoundKind::Inclusive => write!(f, "[{}", value(b))?,
            Some(b) => write!(f, "({}", value(b))?,
            None => f.write_str("(--")?,
        }
        f.write_str(", ")?;
        match &self.upper {
            Some(b) if b.kind == RangeBoundKind::Inclusive => write!(f, "{}]", value(b)),
            Some(b) => write!(f, "{})", value(b)),
            None => f.write_str("--)"),
        }
    }
}
