use crate::semantics::{
    AbsTypeValue, AnonArrayValue, AnonStructValue, ArrayValue, BooleanValue, EnumConstantValue,
    FloatValue, Format, IntegerValue, PrimitiveIntegerValue, StringValue, StructValue, Symbol,
    SymbolInterface, TypeVisitor, Value, VectorValue,
};
use fpp_ast::{FloatKind, IntegerKind};
use indexmap::IndexMap;
use num_bigint::BigInt;
use rustc_hash::FxHashMap as HashMap;
use std::fmt::{Debug, Display, Formatter};
use std::ops::Deref;
use std::sync::Arc;

mod convert;
pub use convert::*;
mod range;
pub use range::{RangeBound, RangeType, integer_limits};
mod serialized_size;
pub use serialized_size::*;

/// An FPP Type
/// The size of a string type `string size e`.
///
/// Two sizes are equal if their integers are.
#[derive(Debug, Clone)]
pub struct StringSize {
    /// The size as an integer: the value of `e` converted to `Integer`
    pub size: i128,
    /// The value of `e` before the conversion. Generated code shows this
    /// value, e.g. the enumerated constant `E::A` or `2.5`, as the reference
    /// does.
    pub value: Arc<Value>,
}

impl StringSize {
    /// The size of `string size <size>` for an integer literal.
    pub fn from_integer(size: i128) -> StringSize {
        StringSize {
            size,
            value: Arc::new(Value::Integer(IntegerValue(BigInt::from(size)))),
        }
    }
}

impl PartialEq for StringSize {
    fn eq(&self, other: &StringSize) -> bool {
        self.size == other.size
    }
}

#[derive(Debug, Clone)]
pub enum Type {
    /// Primitive integer types
    PrimitiveInt(IntegerKind),
    /// Floating-point types
    Float(FloatKind),
    /// The type of a string, with its size. The size is the value of the size
    /// expression of a `string size e` type name, which `FinalizeTypeDefs`
    /// evaluates into the type; before that, and for a string with no size, it
    /// is `None`.
    String(Option<StringSize>),
    /// The Boolean type
    Boolean,
    /// The type of arbitrary-width integers
    Integer,
    /// An abstract type
    Abs(Arc<AbsType>),
    /// An alias type
    Alias(AliasType),
    /// A named array type
    Array(Arc<ArrayType>),
    /// An anonymous array type
    AnonArray(AnonArrayType),
    /// An enum type
    Enum(Arc<EnumType>),
    /// A named struct type
    Struct(Arc<StructType>),
    /// An anonymous struct type
    AnonStruct(AnonStructType),
    /// A range type
    Range(Arc<RangeType>),
    /// A named vector type
    Vector(Arc<VectorType>),
    /// An anonymous vector type
    AnonVector(AnonVectorType),
}

impl Type {
    /// Get the default value
    pub fn default_value(self: &Arc<Type>) -> Option<Value> {
        fpp_core::stack::grow(|| {
            match self.deref() {
                Type::PrimitiveInt(kind) => Some(Value::PrimitiveInteger(PrimitiveIntegerValue {
                    value: BigInt::ZERO,
                    kind: *kind,
                })),
                Type::Float(kind) => Some(Value::Float(FloatValue {
                    value: 0.0,
                    kind: *kind,
                })),
                Type::String(_) => Some(Value::String(StringValue(Default::default()))),
                Type::Boolean => Some(Value::Boolean(BooleanValue(false))),
                Type::Integer => Some(Value::Integer(IntegerValue(BigInt::ZERO))),
                Type::Alias(ty) => ty.alias_type.default_value(),
                // An abstract type always has a default value: the opaque value of
                // the type itself.
                Type::Abs(ty) => Some(Value::AbsType(AbsTypeValue { ty: ty.clone() })),
                Type::Array(array) => array.default.clone().map(Value::Array),
                // `size` copies of the element default, sharing one element: the
                // element default is built once and the array holds `size`
                // references to it, so a nested array default costs the SUM of the
                // nested sizes rather than their PRODUCT. That matters because a
                // legal array size is `1..=i32::MAX`
                // (`FinalizeTypeDefs::visit_def_array` rejects anything outside the
                // `i32` range with "value out of range" and anything `<= 0`) and
                // array element types nest, so
                //
                //     array Inner = [n] U8
                //     array Outer = [n] Inner
                //
                // holds 2n references rather than n^2 values.
                Type::AnonArray(arr) => Some(Value::AnonArray(AnonArrayValue::repeated(
                    arr.elt_type.default_value()?,
                    arr.size?,
                ))),
                Type::Enum(ty) => ty.default.clone().map(Value::EnumConstant),
                Type::Range(ty) => ty.default_value(),
                Type::Struct(def) => Some(Value::Struct(def.default.clone()?)),
                Type::Vector(vector) => vector.default.clone().map(Value::Vector),
                // No definition has this type, so nothing asks for its default
                Type::AnonVector(_) => None,
                Type::AnonStruct(struct_) => {
                    let mut members = vec![];
                    for (name, ty) in &struct_.members {
                        members.push((name.clone(), ty.default_value()?))
                    }

                    Some(Value::AnonStruct(AnonStructValue::from(
                        IndexMap::from_iter(members),
                    )))
                }
            }
        })
    }

    /// Get the array size
    pub fn array_size(&self) -> Option<usize> {
        match self {
            Type::AnonArray(arr) => arr.size,
            Type::Array(arr) => arr.anon_array.size,
            _ => None,
        }
    }

    /// Get the definition node identifier, if any
    pub fn def_node_id(&self) -> Option<fpp_core::Node> {
        match self {
            Type::Abs(ty) => Some(ty.node.node_id),
            Type::Alias(ty) => Some(ty.node.node_id),
            Type::Array(ty) => Some(ty.node.node_id),
            Type::Enum(ty) => Some(ty.node.node_id),
            Type::Struct(ty) => Some(ty.node.node_id),
            Type::Vector(ty) => Some(ty.node.node_id),
            _ => None,
        }
    }

    /// Get the definition symbol, if any
    ///
    /// The definition is held behind an `Arc`, so this is a reference-count bump
    /// and no AST is copied; callers may use the result as a map key in a loop.
    pub fn def_symbol(&self) -> Option<Symbol> {
        match self {
            Type::Abs(ty) => Some(Symbol::AbsType(ty.node.clone())),
            Type::Alias(ty) => Some(Symbol::AliasType(ty.node.clone())),
            Type::Array(ty) => Some(Symbol::ArrayType(ty.node.clone())),
            Type::Enum(ty) => Some(Symbol::EnumType(ty.node.clone())),
            Type::Struct(ty) => Some(Symbol::StructType(ty.node.clone())),
            Type::Vector(ty) => Some(Symbol::VectorType(ty.node.clone())),
            _ => None,
        }
    }

    /// Get the underlying type
    pub fn underlying_type(ty: &Arc<Type>) -> Arc<Type> {
        // A chain of aliases is as long as the model makes it
        let mut ty = ty;
        while let Type::Alias(alias) = ty.deref() {
            ty = &alias.alias_type;
        }
        ty.clone()
    }

    /// Does this type have numeric members?
    ///
    /// A type has numeric members if its underlying type does (spec, Types
    /// with Numeric Members), so this predicate looks through an alias type.
    pub fn has_numeric_members(&self) -> bool {
        fpp_core::stack::grow(|| match self {
            Type::Alias(ty) => ty.alias_type.has_numeric_members(),
            Type::Array(ty) => ty.anon_array.elt_type.has_numeric_members(),
            Type::AnonArray(ty) => ty.elt_type.has_numeric_members(),
            Type::Vector(ty) => ty.elt_type().has_numeric_members(),
            Type::AnonVector(ty) => {
                (ty.elt_type.as_ref()).is_none_or(|elt_type| elt_type.has_numeric_members())
            }
            Type::Struct(ty) => ty
                .anon_struct
                .members
                .iter()
                .all(|(_, member)| member.has_numeric_members()),
            Type::AnonStruct(ty) => ty
                .members
                .iter()
                .all(|(_, member)| member.has_numeric_members()),
            _ => self.is_numeric(),
        })
    }

    /// Is this type convertible to a numeric type?
    pub fn is_convertible_to_numeric(&self) -> bool {
        match self {
            Type::Enum(_) | Type::Range(_) => true,
            Type::Alias(ty) => Type::underlying_type(&ty.alias_type).is_convertible_to_numeric(),
            _ => self.is_numeric(),
        }
    }

    /// Is this type promotable to an array type?
    pub fn is_promotable_to_array(&self) -> bool {
        match self {
            Type::String(_) => true,
            Type::Boolean => true,
            Type::Enum(_) | Type::Range(_) => true,
            _ => self.is_numeric(),
        }
    }

    /// Is this type displayable?
    pub fn is_displayable(&self) -> bool {
        self.is_displayable_but_for(&mut std::collections::HashSet::new())
    }

    /// Whether this type is displayable, where the struct types in `seen`
    /// are known to be, or to have ended the answer already. The members of
    /// a struct type share the types of their definitions, so a chain of n
    /// struct types with two members each is a tree of 2^n types and a
    /// graph of n.
    fn is_displayable_but_for(
        &self,
        seen: &mut std::collections::HashSet<*const StructType>,
    ) -> bool {
        fpp_core::stack::grow(|| {
            match self {
                Type::PrimitiveInt(_) => true,
                Type::Float(_) => true,
                Type::String(_) => true,
                Type::Boolean => true,
                Type::Integer => false,
                Type::Abs(_) => false,
                Type::Alias(alias) => alias.alias_type.is_displayable_but_for(seen),
                // A named array is displayable iff its element type is; anonymous
                // aggregates (AnonArray/AnonStruct) inherit the base `false`.
                Type::Array(arr) => arr.anon_array.elt_type.is_displayable_but_for(seen),
                Type::AnonArray(_) => false,
                Type::Vector(ty) => ty.elt_type().is_displayable_but_for(seen),
                Type::AnonVector(_) => false,
                Type::Enum(_) => true,
                Type::Struct(ty) => {
                    !seen.insert(Arc::as_ptr(ty))
                        || ty
                            .anon_struct
                            .members
                            .iter()
                            .all(|(_, member)| member.is_displayable_but_for(seen))
                }
                Type::AnonStruct(_) => false,
                Type::Range(_) => true,
            }
        })
    }

    /// Is this type a float type?
    pub fn is_float(&self) -> bool {
        matches!(self, Type::Float(_))
    }

    /// Is this type an int type?
    pub fn is_int(&self) -> bool {
        matches!(self, Type::PrimitiveInt(_) | Type::Integer)
    }

    /// Is this type a primitive type?
    pub fn is_primitive(&self) -> bool {
        matches!(self, Type::PrimitiveInt(_) | Type::Float(_) | Type::Boolean)
    }

    /// Is this type a canonical (non-aliased) type?
    pub fn is_canonical(&self) -> bool {
        !matches!(self, Type::Alias(_))
    }

    /// Is this type promotable to a struct type?
    pub fn is_promotable_to_struct(&self) -> bool {
        self.is_promotable_to_array()
    }

    /// Is this type numeric?
    pub fn is_numeric(&self) -> bool {
        self.is_int() || self.is_float()
    }

    /// Is this type convertible to type t?
    pub fn is_convertible_to(self: &Arc<Type>, t: &Arc<Type>) -> bool {
        Type::convert(self, t).is_ok()
    }

    // Rust helpers

    /// Whether a size is valid for a string type: a nonnegative value that fits
    /// in an `i32`
    pub fn is_valid_string_size(size: i128) -> bool {
        size >= 0 && size <= i32::MAX as i128
    }

    /// The anonymous array structure of an array type, named or not
    pub fn as_anon_array(&self) -> Option<&AnonArrayType> {
        match self {
            Type::Array(ty) => Some(&ty.anon_array),
            Type::AnonArray(ty) => Some(ty),
            _ => None,
        }
    }

    /// The anonymous vector structure of a vector type, named or not
    pub fn as_anon_vector(&self) -> Option<&AnonVectorType> {
        match self {
            Type::Vector(ty) => Some(&ty.anon_vector),
            Type::AnonVector(ty) => Some(ty),
            _ => None,
        }
    }

    /// The anonymous struct structure of a struct type, named or not
    pub fn as_anon_struct(&self) -> Option<&AnonStructType> {
        match self {
            Type::Struct(ty) => Some(&ty.anon_struct),
            Type::AnonStruct(ty) => Some(ty),
            _ => None,
        }
    }

    /// The serialized size, in bytes, of a type whose size does not depend on
    /// framework definitions or on finalization: a primitive type, or an alias
    /// or enum of one. `None` for any other type; [`Type::serialized_size`]
    /// computes the size of every type that has one.
    pub fn primitive_serialized_size(&self) -> Option<i128> {
        fpp_core::stack::grow(|| match self {
            Type::Alias(alias) => alias.alias_type.primitive_serialized_size(),
            Type::Boolean => Some(1),
            Type::Float(FloatKind::F32) => Some(4),
            Type::Float(FloatKind::F64) => Some(8),
            Type::PrimitiveInt(kind) => Some(match kind {
                IntegerKind::I8 | IntegerKind::U8 => 1,
                IntegerKind::I16 | IntegerKind::U16 => 2,
                IntegerKind::I32 | IntegerKind::U32 => 4,
                IntegerKind::I64 | IntegerKind::U64 => 8,
            }),
            Type::Enum(ty) => Type::PrimitiveInt(ty.rep_type).primitive_serialized_size(),
            Type::Range(ty) => ty.base_type.primitive_serialized_size(),
            _ => None,
        })
    }

    /// Computes the serialized size of a type, as the `SerializedSize` type
    /// visitor does
    pub fn serialized_size(&self, a: &crate::Analysis) -> Result<BigInt, SerializedSizeError> {
        SerializedSize::new().ty(a, self)
    }
}

impl Display for Type {
    /// A type is as deep as the model nests it, so each level gets more stack
    /// where little is left ([`fpp_core::stack::grow`])
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        fpp_core::stack::grow(|| self.fmt_level(f))
    }
}

impl Type {
    /// One level of [`Display`]
    fn fmt_level(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        match self {
            Type::PrimitiveInt(kind) => Debug::fmt(kind, f),
            Type::Float(kind) => Debug::fmt(kind, f),
            Type::String(_) => f.write_str("string"),
            Type::Boolean => f.write_str("bool"),
            Type::Integer => f.write_str("Integer"),
            Type::Abs(ty) => f.write_str(&ty.node.name.data),
            Type::Alias(ty) => f.write_str(&ty.node.name.data),
            Type::Array(arr) => write!(f, "array {}", arr.node.name.data),
            Type::AnonArray(anon_arr) => match anon_arr.size {
                Some(n) => write!(f, "[{}] {}", n, anon_arr.elt_type),
                None => write!(f, "array of {}", anon_arr.elt_type),
            },
            Type::Enum(ty) => write!(f, "enum {}", ty.node.name.data),
            Type::Range(ty) => Display::fmt(ty, f),
            Type::Vector(ty) => write!(f, "vector {}", ty.node.name.data),
            Type::AnonVector(ty) => match &ty.elt_type {
                Some(elt_type) => write!(f, "<> {elt_type}"),
                None => f.write_str("< >"),
            },
            Type::Struct(ty) => write!(f, "struct {}", ty.node.name.data),
            Type::AnonStruct(anon_struct) => match anon_struct.members.len() {
                0 => f.write_str("{ }"),
                _ => {
                    f.write_str("{ ")?;
                    // The members are a Scala `Map` from names to types,
                    // written in its iteration order (Type.scala,
                    // `AnonStruct.toString`)
                    let members = fpp_scala::collections::collection_order(
                        anon_struct.members.iter().collect(),
                        |(name, _)| fpp_scala::hash::string_hash(name),
                    );
                    for (i, (name, member_ty)) in members.into_iter().enumerate() {
                        if i > 0 {
                            f.write_str(", ")?;
                        }
                        write!(f, "{}: {}", name, member_ty)?;
                    }
                    f.write_str(" }")
                }
            },
        }
    }
}

/// Primitive types
pub trait Primitive {
    /// The width of the type, in bits
    fn bit_width(&self) -> u32;
}

/// Primitive integer types, given by their kinds
pub trait PrimitiveInt: Primitive {
    /// The signedness of the type
    fn signedness(&self) -> Signedness;
}

/// The signedness of a primitive integer type
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Signedness {
    Signed,
    Unsigned,
}

impl PrimitiveInt for IntegerKind {
    fn signedness(&self) -> Signedness {
        match self {
            IntegerKind::I8 | IntegerKind::I16 | IntegerKind::I32 | IntegerKind::I64 => {
                Signedness::Signed
            }
            IntegerKind::U8 | IntegerKind::U16 | IntegerKind::U32 | IntegerKind::U64 => {
                Signedness::Unsigned
            }
        }
    }
}

impl Primitive for IntegerKind {
    fn bit_width(&self) -> u32 {
        match self {
            IntegerKind::I8 => 8,
            IntegerKind::U8 => 8,
            IntegerKind::I16 => 16,
            IntegerKind::U16 => 16,
            IntegerKind::I32 => 32,
            IntegerKind::U32 => 32,
            IntegerKind::I64 => 64,
            IntegerKind::U64 => 64,
        }
    }
}

impl Primitive for FloatKind {
    fn bit_width(&self) -> u32 {
        match self {
            FloatKind::F32 => 32,
            FloatKind::F64 => 64,
        }
    }
}

/// An abstract type
#[derive(Debug, Clone)]
pub struct AbsType {
    /// The AST node giving the definition
    pub node: Arc<fpp_ast::DefAbsType>,
}

/// An alias type
#[derive(Debug, Clone)]
pub struct AliasType {
    /// The AST node giving the definition
    pub node: Arc<fpp_ast::DefAliasType>,
    /// Type that this typedef points to
    pub alias_type: Arc<Type>,
}

/// A named array type
#[derive(Debug, Clone)]
pub struct ArrayType {
    /// The AST node giving the definition
    pub node: Arc<fpp_ast::DefArray>,
    /// The structurally equivalent anonymous array
    pub anon_array: AnonArrayType,
    /// The specified default value, if any
    pub default: Option<ArrayValue>,
    /// The specified format, if any
    pub format: Option<Format>,
}

impl ArrayType {
    /// Check whether two array sizes match
    pub fn sizes_match(size1: Option<usize>, size2: Option<usize>) -> bool {
        match (size1, size2) {
            (Some(n1), Some(n2)) => n1 == n2,
            _ => true,
        }
    }

    /// Compute a common array size
    pub fn common_size(size1: Option<usize>, size2: Option<usize>) -> Option<usize> {
        match (size1, size2) {
            (Some(n1), Some(n2)) if n1 == n2 => Some(n1),
            _ => None,
        }
    }
}

/// A named vector type
#[derive(Debug, Clone)]
pub struct VectorType {
    /// The AST node giving the definition
    pub node: Arc<fpp_ast::DefVector>,
    /// The element type
    pub elt_type: Arc<Type>,
    /// The structurally equivalent anonymous vector type
    pub anon_vector: AnonVectorType,
    /// The maximum size, once the definition is finalized
    pub max_size: Option<usize>,
    /// The type that represents the length, if the definition gives one. If
    /// it is `None`, the type is the framework type `FwSizeStoreType`.
    pub length_rep_type: Option<Arc<Type>>,
    /// The default value
    pub default: Option<VectorValue>,
    /// The specified format, if any
    pub format: Option<Format>,
}

impl VectorType {
    /// The element type
    pub fn elt_type(&self) -> &Arc<Type> {
        &self.elt_type
    }

    /// The type that represents the length: the one of the definition, or the
    /// framework type `FwSizeStoreType`. `None` if the model does not define
    /// the framework type.
    pub fn length_type(&self, a: &crate::Analysis) -> Option<Arc<Type>> {
        self.length_rep_type.clone().or_else(|| {
            let symbol = a.framework_definitions.type_map.get("FwSizeStoreType")?;
            a.type_map.get(&symbol.node()).cloned()
        })
    }
}

/// An enum type
#[derive(Debug, Clone)]
pub struct EnumType {
    /// The AST node giving the definition
    pub node: Arc<fpp_ast::DefEnum>,
    /// The representation type
    pub rep_type: IntegerKind,
    /// The default value
    pub default: Option<EnumConstantValue>,
}

/// A named struct type
#[derive(Debug, Clone)]
pub struct StructType {
    /// The AST node giving the definition
    pub node: Arc<fpp_ast::DefStruct>,
    /// The structurally equivalent anonymous struct type
    pub anon_struct: AnonStructType,
    /// The default value
    pub default: Option<StructValue>,
    /// The member sizes
    pub sizes: HashMap<String, u32>,
    /// The member formats
    pub formats: HashMap<String, Format>,
}

/// A member of a struct type: its name and its type
pub(crate) type StructMember = (String, Arc<Type>);

/// The members of a struct type, in order
pub(crate) type StructMembers = Vec<StructMember>;

impl StructType {
    /// Resolve a member map, generating a new member map
    pub(crate) fn resolve_members(
        resolver: impl Fn(&StructMember) -> Option<StructMember>,
        members: &[StructMember],
    ) -> Option<StructMembers> {
        members.iter().map(resolver).collect()
    }
}

/// An anonymous array type
#[derive(Debug, Clone)]
pub struct AnonArrayType {
    /// The array size
    pub size: Option<usize>,
    /// The element type
    pub elt_type: Arc<Type>,
}

/// An anonymous vector type
#[derive(Debug, Clone)]
pub struct AnonVectorType {
    /// The element type. The empty anonymous vector type `< >` has none.
    pub elt_type: Option<Arc<Type>>,
}

/// An anonymous struct type
#[derive(Debug, Clone)]
pub struct AnonStructType {
    /// The members
    pub members: Vec<(String, Arc<Type>)>,
}

impl AnonStructType {
    /// The type of the member named `name`, if there is one
    pub fn get_member(&self, name: &str) -> Option<&Arc<Type>> {
        self.members
            .iter()
            .find_map(|(k, v)| if k == name { Some(v) } else { None })
    }

    /// Whether there is a member named `name`
    pub fn has_member(&self, name: &str) -> bool {
        self.get_member(name).is_some()
    }
}
