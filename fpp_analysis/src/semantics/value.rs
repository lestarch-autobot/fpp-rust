use super::AnonArrayValue;
use crate::semantics::{
    AbsType, AnonArrayType, AnonStructType, ArrayType, EnumType, StructType, Type,
};
use fpp_ast::FloatKind;
use indexmap::IndexMap;
use num_bigint::BigInt;
use num_traits::Zero;
use numeric::{float_to_int, int_to_double, int_to_float, shift_left, shift_right, truncate_int};
use std::collections::HashSet;
use std::ops::Deref;
use std::sync::Arc;

mod display;
mod numeric;
mod text;
pub use text::Text;

/// An FPP value
#[derive(Debug, Clone)]
pub enum Value {
    PrimitiveInteger(PrimitiveIntegerValue),
    AbsType(AbsTypeValue),
    Integer(IntegerValue),
    Float(FloatValue),
    Boolean(BooleanValue),
    String(StringValue),
    EnumConstant(EnumConstantValue),
    AnonArray(AnonArrayValue),
    Array(ArrayValue),
    AnonStruct(AnonStructValue),
    Struct(StructValue),
}

impl Value {
    /// Add two values
    pub fn add(&self, other: &Value) -> MathResult {
        self.binop(
            Binop {
                int_op: |v1, v2| numeric::in_java_range(v1 + v2),
                double_op: |v1, v2| Ok(v1 + v2),
                string_op_opt: Some(Text::concat),
            },
            other,
        )
    }

    /// Check whether a value is zero for purposes of division. A float is zero
    /// when it is nearer zero than [`FloatValue::EPSILON`].
    pub fn is_zero(&self) -> bool {
        fpp_core::stack::grow(|| match self {
            Value::PrimitiveInteger(PrimitiveIntegerValue { value, .. })
            | Value::Integer(IntegerValue(value)) => value.is_zero(),
            Value::Float(FloatValue { value, .. }) => value.abs() < FloatValue::EPSILON,
            Value::EnumConstant(EnumConstantValue { value: (_, v), .. }) => v.is_zero(),
            _ => false,
        })
    }

    /// Convert this value to a distinct type
    fn convert_to_distinct_type(&self, t: &Arc<Type>) -> Option<Value> {
        fpp_core::stack::grow(|| {
            let ty = Type::underlying_type(t);

            match &self {
                Value::PrimitiveInteger(PrimitiveIntegerValue { value: from, .. })
                | Value::Integer(IntegerValue(from)) => match ty.deref() {
                    Type::PrimitiveInt(to_kind) => {
                        Some(Value::PrimitiveInteger(PrimitiveIntegerValue {
                            value: from.clone(),
                            kind: *to_kind,
                        }))
                    }
                    Type::Float(to_kind) => Some(Value::Float(FloatValue {
                        value: int_to_double(from),
                        kind: *to_kind,
                    })),
                    Type::Integer => Some(Value::Integer(IntegerValue(from.clone()))),
                    _ => None,
                },

                Value::Float(from) => match ty.deref() {
                    Type::PrimitiveInt(to_kind) => {
                        Some(Value::PrimitiveInteger(PrimitiveIntegerValue {
                            value: float_to_int(from.value),
                            kind: *to_kind,
                        }))
                    }
                    Type::Float(to_kind) => Some(Value::Float(FloatValue {
                        value: from.value,
                        kind: *to_kind,
                    })),
                    Type::Integer => Some(Value::Integer(IntegerValue(float_to_int(from.value)))),
                    _ => None,
                },

                Value::Boolean(BooleanValue(_)) => match ty.deref() {
                    Type::Boolean => Some(self.clone()),
                    _ => None,
                },

                Value::String(StringValue(_)) => match ty.deref() {
                    Type::String(_) => Some(self.clone()),
                    _ => None,
                },

                // A value whose type is a named definition converts to itself when
                // the type converted to is the same definition
                Value::Array(ArrayValue { ty: from_ty, .. })
                    if ty.def_node_id() == Some(from_ty.node.node_id) =>
                {
                    Some(self.clone())
                }
                Value::Struct(StructValue { ty: from_ty, .. })
                    if ty.def_node_id() == Some(from_ty.node.node_id) =>
                {
                    Some(self.clone())
                }
                Value::EnumConstant(EnumConstantValue { ty: from_ty, .. })
                    if ty.def_node_id() == Some(from_ty.node.node_id) =>
                {
                    Some(self.clone())
                }
                Value::AbsType(AbsTypeValue { ty: from_ty })
                    if ty.def_node_id() == Some(from_ty.node.node_id) =>
                {
                    Some(self.clone())
                }

                // An enum constant converts through its representation type
                Value::EnumConstant(value) => value.convert_to_rep_type().convert(t),

                // An array value converts as its anonymous array value
                Value::AnonArray(anon_array) | Value::Array(ArrayValue { anon_array, .. }) => {
                    match ty.deref() {
                        Type::AnonArray(anon_array_type) => anon_array
                            .convert_to_anon_array(anon_array_type)
                            .map(Value::AnonArray),
                        Type::Array(array_type) => {
                            anon_array.convert_to_array(array_type).map(Value::Array)
                        }
                        _ => None,
                    }
                }

                // A struct value converts as its anonymous struct value
                Value::AnonStruct(anon_struct) | Value::Struct(StructValue { anon_struct, .. }) => {
                    match ty.deref() {
                        Type::AnonStruct(anon_struct_type) => anon_struct
                            .convert_to_anon_struct(anon_struct_type)
                            .map(Value::AnonStruct),
                        Type::Struct(struct_type) => anon_struct
                            .convert_to_struct(struct_type)
                            .map(Value::Struct),
                        _ => None,
                    }
                }

                _ => None,
            }
        })
    }

    /// Convert this value to a type
    pub fn convert(&self, ty_a: &Arc<Type>) -> Option<Value> {
        // As in the reference, a value that has the type already is not
        // rebuilt; nested aggregates then share what they contain
        if self.has_type(&Type::underlying_type(ty_a), &mut HashSet::new()) {
            return Some(self.clone());
        }
        fpp_core::stack::grow(|| {
            self.convert_to_distinct_type(ty_a).or_else(|| match self {
                // `Value.Boolean.convertToDistinctType` and
                // `Value.EnumConstant.convertToDistinctType` (through the value
                // of the representation type) promote to the underlying type
                Value::Boolean(_) | Value::EnumConstant(_) => {
                    self.promote_to_aggregate(&Type::underlying_type(ty_a))
                }
                _ => self.promote_to_aggregate(ty_a),
            })
        })
    }

    /// Whether this is an anonymous array or struct value of exactly the
    /// type `ty`. `seen` holds the shared values found to have a type: a
    /// value that is used twice at every level is looked at once, not 2^n
    /// times.
    fn is_aggregate_of_type(
        &self,
        ty: &Arc<Type>,
        seen: &mut HashSet<(usize, usize, usize)>,
    ) -> bool {
        match (self, ty.deref()) {
            (Value::AnonArray(array), Type::AnonArray(array_type)) => {
                array.scalar.is_none()
                    && array.repeated_element().is_none()
                    && !array.is_empty()
                    && array_type.size == Some(array.len())
                    && array.iter().all(|e| e.has_type(&array_type.elt_type, seen))
            }
            (Value::AnonStruct(anon_struct), Type::AnonStruct(struct_type)) => {
                anon_struct.members.len() == struct_type.members.len()
                    && anon_struct
                        .members
                        .iter()
                        .zip(&struct_type.members)
                        .all(|((name, v), (type_name, t))| name == type_name && v.has_type(t, seen))
            }
            _ => false,
        }
    }

    /// Whether this value has exactly the type `ty`, for the values where
    /// that is told without building the type
    fn has_type(&self, ty: &Arc<Type>, seen: &mut HashSet<(usize, usize, usize)>) -> bool {
        match (self, ty.deref()) {
            (Value::PrimitiveInteger(v), Type::PrimitiveInt(kind)) => v.kind == *kind,
            (Value::Integer(_), Type::Integer) => true,
            (Value::Float(v), Type::Float(kind)) => v.kind == *kind,
            (Value::Boolean(_), Type::Boolean) => true,
            _ => {
                let key = self
                    .storage_key()
                    .map(|(storage, def)| (storage, def, Arc::as_ptr(ty) as usize));
                if key.is_some_and(|key| seen.contains(&key) || shared::typed::known(key)) {
                    return true;
                }
                let has_type = fpp_core::stack::grow(|| self.is_aggregate_of_type(ty, seen));
                if let (true, Some(key)) = (has_type, key) {
                    seen.insert(key);
                    shared::typed::learn(key, self, ty);
                }
                has_type
            }
        }
    }

    /// Divide one value by another
    pub fn div(&self, other: &Value) -> MathResult {
        // The divisor is tested for zero before the operator is applied, so a
        // float divisor within `EPSILON` of zero is a division by zero even
        // though the raw `f64` division would succeed
        if other.is_zero() {
            return Err(MathError::DivByZero);
        }
        self.binop(
            Binop {
                int_op: |v1, v2| Ok(v1 / v2),
                double_op: |v1, v2| Ok(v1 / v2),
                string_op_opt: None,
            },
            other,
        )
    }

    /// Generic binary operation
    fn binop(&self, op: Binop, other: &Value) -> MathResult {
        match self {
            Value::PrimitiveInteger(PrimitiveIntegerValue {
                value: left,
                kind: kind_left,
            }) => match other {
                Value::PrimitiveInteger(PrimitiveIntegerValue {
                    value: right,
                    kind: kind_right,
                }) => {
                    let result = (op.int_op)(left, right)?;
                    if kind_left == kind_right {
                        Ok(Value::PrimitiveInteger(PrimitiveIntegerValue {
                            value: result,
                            kind: *kind_left,
                        }))
                    } else {
                        Ok(Value::Integer(IntegerValue(result)))
                    }
                }
                Value::Integer(IntegerValue(right)) => {
                    Ok(Value::Integer(IntegerValue((op.int_op)(left, right)?)))
                }
                Value::Float(FloatValue { value: right, .. }) => Ok(Value::Float(FloatValue {
                    value: single_precision((op.double_op)(&f64::from(int_to_float(left)), right)?),
                    kind: FloatKind::F64,
                })),
                Value::EnumConstant(enum_constant) => {
                    self.binop(op, &enum_constant.convert_to_rep_type())
                }
                _ => Err(MathError::InvalidInputs),
            },

            Value::Integer(IntegerValue(left)) => match other {
                Value::PrimitiveInteger(PrimitiveIntegerValue { value: right, .. })
                | Value::Integer(IntegerValue(right)) => {
                    Ok(Value::Integer(IntegerValue((op.int_op)(left, right)?)))
                }
                Value::Float(FloatValue { value: right, .. }) => Ok(Value::Float(FloatValue {
                    value: single_precision((op.double_op)(&f64::from(int_to_float(left)), right)?),
                    kind: FloatKind::F64,
                })),
                Value::EnumConstant(enum_constant) => {
                    self.binop(op, &enum_constant.convert_to_rep_type())
                }
                _ => Err(MathError::InvalidInputs),
            },

            Value::Float(FloatValue {
                value: left,
                kind: kind_left,
            }) => match other {
                // A float and an integral value give an F64
                Value::PrimitiveInteger(PrimitiveIntegerValue { value: right, .. }) => {
                    Ok(Value::Float(FloatValue {
                        value: single_precision((op.double_op)(left, &int_to_double(right))?),
                        kind: FloatKind::F64,
                    }))
                }
                Value::Integer(IntegerValue(right)) => Ok(Value::Float(FloatValue {
                    value: (op.double_op)(left, &int_to_double(right))?,
                    kind: FloatKind::F64,
                })),
                Value::Float(FloatValue {
                    value: right,
                    kind: kind_right,
                }) => Ok(Value::Float(FloatValue {
                    value: (op.double_op)(left, right)?,
                    kind: if kind_left == kind_right {
                        *kind_left
                    } else {
                        FloatKind::F64
                    },
                })),
                Value::EnumConstant(enum_constant) => {
                    self.binop(op, &enum_constant.convert_to_rep_type())
                }
                _ => Err(MathError::InvalidInputs),
            },

            Value::String(StringValue(left)) => match (other, op.string_op_opt) {
                (Value::String(StringValue(right)), Some(string_op)) => {
                    Ok(Value::String(StringValue(string_op(left, right)?)))
                }
                _ => Err(MathError::InvalidInputs),
            },

            Value::EnumConstant(value) => value.convert_to_rep_type().binop(op, other),

            _ => Err(MathError::InvalidInputs),
        }
    }

    /// Shift-only binary operation
    ///
    /// The left operand determines the result: a `PrimitiveInteger` keeps its
    /// kind when the shift amount is a `PrimitiveInteger` but degrades to
    /// `Integer` when the amount is an `Integer`; an `Integer` always stays an
    /// `Integer`; an enum constant, as either operand, shifts as its
    /// representation type. Any other value is not shiftable.
    fn int_shift_op(&self, op: IntShiftOp, other: &Value) -> MathResult {
        match self {
            Value::PrimitiveInteger(PrimitiveIntegerValue { value, kind }) => match other {
                Value::PrimitiveInteger(PrimitiveIntegerValue { value: amount, .. }) => {
                    Ok(Value::PrimitiveInteger(PrimitiveIntegerValue {
                        value: op(value, amount)?,
                        kind: *kind,
                    }))
                }
                Value::Integer(IntegerValue(amount)) => {
                    Ok(Value::Integer(IntegerValue(op(value, amount)?)))
                }
                Value::EnumConstant(enum_constant) => {
                    self.int_shift_op(op, &enum_constant.convert_to_rep_type())
                }
                _ => Err(MathError::InvalidInputs),
            },
            Value::Integer(IntegerValue(value)) => match other {
                Value::PrimitiveInteger(PrimitiveIntegerValue { value: amount, .. })
                | Value::Integer(IntegerValue(amount)) => {
                    Ok(Value::Integer(IntegerValue(op(value, amount)?)))
                }
                Value::EnumConstant(enum_constant) => {
                    self.int_shift_op(op, &enum_constant.convert_to_rep_type())
                }
                _ => Err(MathError::InvalidInputs),
            },
            Value::EnumConstant(v) => v.convert_to_rep_type().int_shift_op(op, other),
            _ => Err(MathError::InvalidInputs),
        }
    }

    /// Get the type of the value
    pub fn get_type(&self) -> Arc<Type> {
        fpp_core::stack::grow(|| {
            match self {
                Value::PrimitiveInteger(PrimitiveIntegerValue { kind, .. }) => {
                    Arc::new(Type::PrimitiveInt(*kind))
                }
                Value::Integer(_) => Arc::new(Type::Integer),
                Value::Float(FloatValue { kind, .. }) => Arc::new(Type::Float(*kind)),
                Value::Boolean(_) => Arc::new(Type::Boolean),
                Value::String(_) => Arc::new(Type::String(None)),
                Value::EnumConstant(v) => Arc::new(Type::Enum(v.ty.clone())),
                Value::AbsType(AbsTypeValue { ty }) => Arc::new(Type::Abs(ty.clone())),
                Value::Array(ArrayValue { ty, .. }) => Arc::new(Type::Array(ty.clone())),
                Value::Struct(StructValue { ty, .. }) => Arc::new(Type::Struct(ty.clone())),
                Value::AnonArray(anon_array) => {
                    match (&anon_array.scalar, anon_array.get(0)) {
                        // A scalar value promoted to an array whose size is not yet
                        // known
                        (Some(scalar), _) => Arc::new(Type::AnonArray(AnonArrayType {
                            size: None,
                            elt_type: scalar.get_type(),
                        })),
                        (None, Some(elt)) => Arc::new(Type::AnonArray(AnonArrayType {
                            size: Some(anon_array.len()),
                            elt_type: elt.get_type(),
                        })),
                        // An empty array value has no element type
                        // This case cannot arise when analyzing a model: an array
                        // expression may not be empty, and an array size may not be
                        // zero
                        (None, None) => Arc::new(Type::AnonArray(AnonArrayType {
                            size: Some(0),
                            elt_type: Arc::new(Type::Integer),
                        })),
                    }
                }
                Value::AnonStruct(AnonStructValue { members }) => {
                    let member_types = members
                        .iter()
                        .map(|(name, v)| (name.clone(), v.get_type()))
                        .collect();
                    Arc::new(Type::AnonStruct(AnonStructType {
                        members: member_types,
                    }))
                }
            }
        })
    }

    /// Multiply two values
    pub fn mul(&self, other: &Value) -> MathResult {
        self.binop(
            Binop {
                int_op: numeric::multiply,
                double_op: |v1, v2| Ok(v1 * v2),
                string_op_opt: None,
            },
            other,
        )
    }

    /// Left shift an integer value
    pub fn shl(&self, other: &Value) -> MathResult {
        self.int_shift_op(shift_left, other)
    }

    /// Right shift an integer value
    pub fn shr(&self, other: &Value) -> MathResult {
        self.int_shift_op(shift_right, other)
    }

    /// Negate a value
    ///
    /// Reports [`MathError::InvalidInputs`] for values that cannot be negated
    /// (strings, booleans, aggregates). Enums negate through their integer
    /// representation type.
    pub fn negate(&self) -> MathResult {
        match self {
            Value::PrimitiveInteger(PrimitiveIntegerValue { value, kind }) => {
                Ok(Value::PrimitiveInteger(PrimitiveIntegerValue {
                    value: -value,
                    kind: *kind,
                }))
            }
            Value::Integer(IntegerValue(value)) => Ok(Value::Integer(IntegerValue(-value))),
            Value::Float(FloatValue { value, kind }) => Ok(Value::Float(FloatValue {
                value: -value,
                kind: *kind,
            })),
            Value::EnumConstant(v) => v.convert_to_rep_type().negate(),
            _ => Err(MathError::InvalidInputs),
        }
    }

    /// Promote this value to an array, anonymous array, struct, or anonymous
    /// struct
    ///
    /// As in the reference (`Value.promoteToAggregate`), `t` is matched as it
    /// is: a number or a string does not promote to an alias of an array or
    /// struct type, because the reference passes the alias type here and not
    /// its underlying type. A boolean and an enumerated constant do (see
    /// [`Value::convert`]).
    fn promote_to_aggregate(&self, t: &Arc<Type>) -> Option<Value> {
        fpp_core::stack::grow(|| {
            let promote_to_anon_array = |anon_array: &AnonArrayType| {
                if self.get_type().is_promotable_to_array() {
                    let elt = self.convert(&anon_array.elt_type)?;
                    Some(anon_array_of_element(elt, anon_array.size))
                } else {
                    None
                }
            };
            let promote_to_array = |array: &Arc<ArrayType>| {
                Some(ArrayValue {
                    anon_array: promote_to_anon_array(&array.anon_array)?,
                    ty: array.clone(),
                })
            };
            let promote_to_anon_struct = |anon_struct: &AnonStructType| {
                if self.get_type().is_promotable_to_struct() {
                    let mut members = IndexMap::new();
                    for (name, member_type) in &anon_struct.members {
                        members.insert(name.clone(), self.convert(member_type)?);
                    }
                    Some(AnonStructValue::from(members))
                } else {
                    None
                }
            };
            let promote_to_struct = |struct_type: &Arc<StructType>| {
                Some(StructValue {
                    anon_struct: promote_to_anon_struct(&struct_type.anon_struct)?,
                    ty: struct_type.clone(),
                })
            };
            match t.deref() {
                Type::AnonArray(anon_array) => {
                    promote_to_anon_array(anon_array).map(Value::AnonArray)
                }
                Type::Array(array) => promote_to_array(array).map(Value::Array),
                Type::AnonStruct(anon_struct) => {
                    promote_to_anon_struct(anon_struct).map(Value::AnonStruct)
                }
                Type::Struct(struct_type) => promote_to_struct(struct_type).map(Value::Struct),
                _ => None,
            }
        })
    }

    /// Subtract one value from another
    pub fn sub(&self, other: &Value) -> MathResult {
        self.binop(
            Binop {
                int_op: |v1, v2| numeric::in_java_range(v1 - v2),
                double_op: |v1, v2| Ok(v1 - v2),
                string_op_opt: None,
            },
            other,
        )
    }

    /// Truncate the value based on the width of its type
    ///
    /// Primitive integers wrap modulo their bit width, `F32` truncates to
    /// single precision, and aggregates truncate elementwise. Other values are
    /// unchanged.
    pub fn truncate(&self) -> Value {
        fpp_core::stack::grow(|| match self {
            Value::PrimitiveInteger(PrimitiveIntegerValue { value, kind }) => {
                Value::PrimitiveInteger(PrimitiveIntegerValue {
                    value: truncate_int(value, *kind),
                    kind: *kind,
                })
            }
            Value::Float(FloatValue { value, kind }) => Value::Float(FloatValue {
                value: match kind {
                    FloatKind::F32 => *value as f32 as f64,
                    FloatKind::F64 => *value,
                },
                kind: *kind,
            }),
            Value::AnonArray(anon_array) => Value::AnonArray(anon_array.truncate()),
            Value::Array(ArrayValue { anon_array, ty }) => Value::Array(ArrayValue {
                anon_array: anon_array.truncate(),
                ty: ty.clone(),
            }),
            Value::AnonStruct(anon_struct) => Value::AnonStruct(anon_struct.truncate()),
            Value::Struct(StructValue { anon_struct, ty }) => Value::Struct(StructValue {
                anon_struct: anon_struct.truncate(),
                ty: ty.clone(),
            }),
            _ => self.clone(),
        })
    }

    // Rust helpers

    /// Extract an integer value for use as a shift operand or shift amount.
    /// Returns `None` for non-integer values.
    pub fn as_shift_int(&self) -> Option<&BigInt> {
        match self {
            Value::Integer(IntegerValue(v)) => Some(v),
            Value::PrimitiveInteger(PrimitiveIntegerValue { value, .. }) => Some(value),
            Value::EnumConstant(EnumConstantValue { value: (_, v), .. }) => Some(v),
            _ => None,
        }
    }
}

/// A double rounded to single precision.
///
/// The reference rounds through `Float` when an integer is the left operand of
/// a floating-point number (the operand and the result) and when a
/// floating-point number is the left operand of a primitive integer (the
/// result), although the value it builds is an `F64`. So `1 + 0.1` is
/// `1.100000023841858`, while `0.1 + 1` is `1.1`.
fn single_precision(value: f64) -> f64 {
    f64::from(value as f32)
}

/// Why an operation on values has no result
#[derive(Debug)]
pub enum MathError {
    /// The operation does not apply to the values
    InvalidInputs,
    /// The divisor is zero
    DivByZero,
    /// The string that an addition computes is longer than a string of the
    /// Java runtime can be
    StringOverflow,
    /// The integer that the operation computes is larger than a `BigInteger`
    /// of the Java runtime can be
    IntegerOverflow,
}

/// The result of an operation on values
pub type MathResult = Result<Value, MathError>;

/// Primitive integer values
#[derive(Debug, Clone)]
pub struct PrimitiveIntegerValue {
    pub value: BigInt,
    pub kind: fpp_ast::IntegerKind,
}

/// Integer values, of arbitrary precision
#[derive(Debug, Clone)]
pub struct IntegerValue(pub BigInt);

/// Floating-point values
#[derive(Debug, Clone)]
pub struct FloatValue {
    pub value: f64,
    pub kind: FloatKind,
}

impl FloatValue {
    /// Epsilon for nearness to zero
    pub const EPSILON: f64 = 0.0000001;
}

/// Boolean values
#[derive(Debug, Clone)]
pub struct BooleanValue(pub bool);

/// String values
#[derive(Debug, Clone)]
pub struct StringValue(pub Text);

/// Array values
#[derive(Debug, Clone)]
pub struct ArrayValue {
    pub anon_array: AnonArrayValue,
    pub ty: Arc<ArrayType>,
}

/// Enum constant values
#[derive(Debug, Clone)]
pub struct EnumConstantValue {
    pub value: (String, BigInt),
    pub ty: Arc<EnumType>,
}

impl EnumConstantValue {
    /// The constant named `member_name` with value `value` of an enum type
    pub fn new(member_name: String, value: BigInt, ty: Arc<EnumType>) -> EnumConstantValue {
        EnumConstantValue {
            value: (member_name, value),
            ty,
        }
    }

    /// Convert the enum to the representation type
    pub fn convert_to_rep_type(&self) -> Value {
        Value::PrimitiveInteger(PrimitiveIntegerValue {
            value: self.value.1.clone(),
            kind: self.ty.rep_type,
        })
    }
}

/// Anonymous struct values
#[derive(Debug, Clone)]
pub struct AnonStructValue {
    /// The members, in insertion order
    ///
    /// Shared, as the values of the reference are: the default value of a
    /// struct type holds the default values of its member types, so a chain
    /// of struct types that each have two members of the previous one is a
    /// graph of as many maps as there are types, and not a tree of 2^n.
    pub members: Arc<IndexMap<String, Value>>,
}

impl From<IndexMap<String, Value>> for AnonStructValue {
    fn from(members: IndexMap<String, Value>) -> AnonStructValue {
        AnonStructValue {
            members: Arc::new(members),
        }
    }
}

impl AnonStructValue {
    /// Convert this value to an anonymous struct type
    pub(crate) fn convert_to_anon_struct(
        &self,
        anon_struct_type: &AnonStructType,
    ) -> Option<AnonStructValue> {
        let mut members = IndexMap::new();
        let mut shared = shared::SharedConversions::default();
        for (m, t) in &anon_struct_type.members {
            // If this value has member m, then convert its value to the
            // member type. Otherwise use the default value at the member type.
            let v = match self.members.get(m) {
                Some(v) => shared.convert(v, t)?,
                None => t.default_value()?,
            };
            members.insert(m.clone(), v);
        }
        Some(AnonStructValue::from(members))
    }

    /// Convert this value to a struct type
    pub(crate) fn convert_to_struct(&self, struct_type: &Arc<StructType>) -> Option<StructValue> {
        Some(StructValue {
            anon_struct: self.convert_to_anon_struct(&struct_type.anon_struct)?,
            ty: struct_type.clone(),
        })
    }

    /// Truncates each member
    fn truncate(&self) -> AnonStructValue {
        AnonStructValue::from(
            self.members
                .iter()
                .map(|(m, v)| (m.clone(), v.truncate()))
                .collect::<IndexMap<_, _>>(),
        )
    }
}

/// Struct values
#[derive(Debug, Clone)]
pub struct StructValue {
    pub anon_struct: AnonStructValue,
    pub ty: Arc<StructType>,
}

/// An abstract type
#[derive(Debug, Clone)]
pub struct AbsTypeValue {
    pub ty: Arc<AbsType>,
}

/// The anonymous array value of `size` copies of a single element. If the array
/// size is not known, the element is recorded as the array's scalar instead.
pub(super) fn anon_array_of_element(elt: Value, size: Option<usize>) -> AnonArrayValue {
    match size {
        Some(size) => AnonArrayValue::repeated(elt, size),
        None => AnonArrayValue::promoted(elt),
    }
}

/// Binary operations
#[derive(Clone, Copy)]
struct Binop {
    /// The integer operation
    int_op: Op<BigInt>,
    /// The double-precision floating point operation
    double_op: Op<f64>,
    /// The optional string operation
    string_op_opt: Option<StringOp>,
}

/// An operation on two strings
type StringOp = fn(&Text, &Text) -> Result<Text, MathError>;

/// A binary operation
type Op<T> = fn(&T, &T) -> Result<T, MathError>;

/// A shift operation
type IntShiftOp = fn(&BigInt, &BigInt) -> Result<BigInt, MathError>;

pub(crate) mod shared;
pub(crate) use shared::SharedConversions;
pub use shared::TypedValues;
#[cfg(test)]
mod tests;
