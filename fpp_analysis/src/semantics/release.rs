//! Releasing types and values without recursion.
//!
//! A type or value is as deep as the model nests it
//! (`constant a = { x = { x = ... } }`), and as deep as a chain of
//! definitions is long (`type A1 = A0`, `struct S1 { x: S0 }`, ...). The
//! `Drop` that the compiler derives recurses once per level, on whatever
//! stack the last owner happens to run on: a thread of the Python
//! interpreter, a worker of the language server. So the parts that hold a
//! type or value ([`AliasType`], [`AnonArrayType`], [`AnonStructType`],
//! [`AnonArrayValue`], [`AnonStructValue`]) release what they hold in a loop.
//! Every level is taken apart before it is dropped, so no `Drop` here goes
//! deeper than a constant number of calls.

use super::anon_array_value::Elements;
use super::{
    AliasType, AnonArrayType, AnonArrayValue, AnonStructType, AnonStructValue, AnonVectorType,
    AnonVectorValue, ArrayType, ArrayValue, StructType, StructValue, Type, Value, VectorType,
    VectorValue,
};
use indexmap::IndexMap;
use std::sync::{Arc, LazyLock};

/// What stands in a type for the type that was taken out of it
static NO_TYPE: LazyLock<Arc<Type>> = LazyLock::new(|| Arc::new(Type::Boolean));

/// What stands in a struct value for the members that were taken out of it
static NO_MEMBERS: LazyLock<Arc<IndexMap<String, Value>>> =
    LazyLock::new(|| Arc::new(IndexMap::new()));

/// What stands in an array value for the elements that were taken out of it
static NO_ELEMENTS: LazyLock<Arc<Vec<Value>>> = LazyLock::new(|| Arc::new(Vec::new()));

/// Something that may hold types or values, and that is no longer used
enum Part {
    Type(Arc<Type>),
    Array(Arc<ArrayType>),
    Struct(Arc<StructType>),
    Vector(Arc<VectorType>),
    Value(Value),
    Shared(Arc<Value>),
    Members(Arc<IndexMap<String, Value>>),
    Elements(Arc<Vec<Value>>),
}

/// The parts that are still to release
#[derive(Default)]
struct Release(Vec<Part>);

impl Release {
    fn alias(&mut self, alias: &mut AliasType) {
        let ty = std::mem::replace(&mut alias.alias_type, NO_TYPE.clone());
        self.0.push(Part::Type(ty));
    }

    fn anon_array_type(&mut self, array: &mut AnonArrayType) {
        let ty = std::mem::replace(&mut array.elt_type, NO_TYPE.clone());
        self.0.push(Part::Type(ty));
    }

    fn anon_struct_type(&mut self, members: &mut AnonStructType) {
        let members = std::mem::take(&mut members.members);
        (self.0).extend(members.into_iter().map(|(_, ty)| Part::Type(ty)));
    }

    fn anon_array_value(&mut self, array: &mut AnonArrayValue) {
        self.0.extend(array.scalar.take().map(Part::Shared));
        let none = Elements::List(NO_ELEMENTS.clone());
        match std::mem::replace(&mut array.elements, none) {
            Elements::List(elements) => self.0.push(Part::Elements(elements)),
            Elements::Repeated { element, .. } => self.0.push(Part::Shared(element)),
        }
    }

    fn vector_type(&mut self, vector: &mut VectorType) {
        self.anon_vector_type(&mut vector.anon_vector);
        (self.0).extend(vector.length_rep_type.take().map(Part::Type));
        let default = vector.default.take();
        self.0.extend(default.map(Value::Vector).map(Part::Value));
    }

    fn anon_vector_type(&mut self, vector: &mut AnonVectorType) {
        self.0.extend(vector.elt_type.take().map(Part::Type));
    }

    fn anon_struct_value(&mut self, members: &mut AnonStructValue) {
        let members = std::mem::replace(&mut members.members, NO_MEMBERS.clone());
        self.0.push(Part::Members(members));
    }

    fn value(&mut self, value: Value) {
        match value {
            Value::AnonArray(mut array) => self.anon_array_value(&mut array),
            Value::Array(ArrayValue { mut anon_array, ty }) => {
                self.anon_array_value(&mut anon_array);
                self.0.push(Part::Array(ty));
            }
            Value::AnonStruct(mut members) => self.anon_struct_value(&mut members),
            Value::Struct(StructValue {
                mut anon_struct,
                ty,
            }) => {
                self.anon_struct_value(&mut anon_struct);
                self.0.push(Part::Struct(ty));
            }
            Value::AnonVector(AnonVectorValue {
                mut elements,
                elt_type,
            }) => {
                self.anon_array_value(&mut elements);
                self.0.extend(elt_type.map(Part::Type));
            }
            Value::Vector(VectorValue { mut elements, ty }) => {
                self.anon_array_value(&mut elements);
                self.0.push(Part::Vector(ty));
            }
            // These hold no type or value that holds another
            Value::PrimitiveInteger(_)
            | Value::AbsType(_)
            | Value::Integer(_)
            | Value::Float(_)
            | Value::Boolean(_)
            | Value::String(_)
            | Value::EnumConstant(_) => (),
        }
    }

    fn ty(&mut self, ty: Type) {
        match ty {
            Type::Alias(mut alias) => self.alias(&mut alias),
            Type::AnonArray(mut array) => self.anon_array_type(&mut array),
            Type::AnonStruct(mut members) => self.anon_struct_type(&mut members),
            Type::Array(array) => self.0.push(Part::Array(array)),
            Type::Struct(members) => self.0.push(Part::Struct(members)),
            Type::AnonVector(mut vector) => self.anon_vector_type(&mut vector),
            Type::Vector(vector) => self.0.push(Part::Vector(vector)),
            Type::PrimitiveInt(_)
            | Type::Float(_)
            | Type::String(_)
            | Type::Boolean
            | Type::Integer
            | Type::Abs(_)
            | Type::Enum(_)
            // The base type is a primitive type behind aliases, which are
            // released by their own `Drop`
            | Type::Range(_) => (),
        }
    }

    /// Takes apart every part that nothing else holds, level by level.
    /// `Arc::into_inner` gives the content to exactly one of the threads
    /// that let go of it at the same time, so no level is left to a
    /// recursive `Drop`.
    fn run(mut self) {
        while let Some(part) = self.0.pop() {
            match part {
                Part::Type(ty) => {
                    if let Some(ty) = Arc::into_inner(ty) {
                        self.ty(ty);
                    }
                }
                Part::Array(array) => {
                    if let Some(mut array) = Arc::into_inner(array) {
                        self.anon_array_type(&mut array.anon_array);
                        let default = array.default.take();
                        self.0.extend(default.map(Value::Array).map(Part::Value));
                    }
                }
                Part::Struct(members) => {
                    if let Some(mut members) = Arc::into_inner(members) {
                        self.anon_struct_type(&mut members.anon_struct);
                        let default = members.default.take();
                        self.0.extend(default.map(Value::Struct).map(Part::Value));
                    }
                }
                Part::Vector(vector) => {
                    if let Some(mut vector) = Arc::into_inner(vector) {
                        self.vector_type(&mut vector);
                    }
                }
                Part::Value(value) => self.value(value),
                Part::Shared(value) => {
                    if let Some(value) = Arc::into_inner(value) {
                        self.value(value);
                    }
                }
                Part::Members(members) => {
                    if let Some(members) = Arc::into_inner(members) {
                        (self.0).extend(members.into_iter().map(|(_, value)| Part::Value(value)));
                    }
                }
                Part::Elements(elements) => {
                    if let Some(elements) = Arc::into_inner(elements) {
                        self.0.extend(elements.into_iter().map(Part::Value));
                    }
                }
            }
        }
    }
}

impl Drop for AliasType {
    fn drop(&mut self) {
        // Only the last owner of the type has anything to take apart
        if Arc::strong_count(&self.alias_type) == 1 {
            let mut release = Release::default();
            release.alias(self);
            release.run();
        }
    }
}

impl Drop for AnonArrayType {
    fn drop(&mut self) {
        if Arc::strong_count(&self.elt_type) == 1 {
            let mut release = Release::default();
            release.anon_array_type(self);
            release.run();
        }
    }
}

impl Drop for AnonStructType {
    fn drop(&mut self) {
        if !self.members.is_empty() {
            let mut release = Release::default();
            release.anon_struct_type(self);
            release.run();
        }
    }
}

impl Drop for AnonArrayValue {
    fn drop(&mut self) {
        let last = match &self.elements {
            Elements::List(elements) => Arc::strong_count(elements) == 1 && !elements.is_empty(),
            Elements::Repeated { element, .. } => Arc::strong_count(element) == 1,
        };
        if last || self.scalar.is_some() {
            let mut release = Release::default();
            release.anon_array_value(self);
            release.run();
        }
    }
}

impl Drop for AnonStructValue {
    fn drop(&mut self) {
        if Arc::strong_count(&self.members) == 1 && !self.members.is_empty() {
            let mut release = Release::default();
            release.anon_struct_value(self);
            release.run();
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::semantics::IntegerValue;

    const LEVELS: usize = 1_000_000;

    /// Runs `drop` of what `make` builds on a stack of 64 KiB
    fn dropped_on_a_small_stack(make: fn() -> Value) {
        let value = make();
        std::thread::Builder::new()
            .stack_size(64 << 10)
            .spawn(move || drop(value))
            .unwrap()
            .join()
            .unwrap();
    }

    fn one() -> Value {
        Value::Integer(IntegerValue(1.into()))
    }

    #[test]
    fn a_deep_struct_value_is_released_in_a_loop() {
        dropped_on_a_small_stack(|| {
            (0..LEVELS).fold(one(), |inner, _| {
                let members = IndexMap::from([("x".to_string(), inner)]);
                Value::AnonStruct(AnonStructValue {
                    members: Arc::new(members),
                })
            })
        });
    }

    #[test]
    fn a_deep_array_value_is_released_in_a_loop() {
        dropped_on_a_small_stack(|| {
            (0..LEVELS).fold(one(), |inner, _| {
                Value::AnonArray(AnonArrayValue::new(vec![inner]))
            })
        });
    }

    #[test]
    fn a_deep_anonymous_type_is_released_in_a_loop() {
        let ty = (0..LEVELS).fold(Arc::new(Type::Integer), |inner, _| {
            Arc::new(Type::AnonStruct(AnonStructType {
                members: vec![("x".to_string(), inner)],
            }))
        });
        std::thread::Builder::new()
            .stack_size(64 << 10)
            .spawn(move || drop(ty))
            .unwrap()
            .join()
            .unwrap();
    }

    #[test]
    fn a_shared_value_outlives_one_of_its_owners() {
        let inner = Value::AnonArray(AnonArrayValue::new(vec![one(), one()]));
        let outer = Value::AnonArray(AnonArrayValue::new(vec![inner.clone()]));
        drop(outer);
        assert_eq!(inner.to_string(), "[ 1, 1 ]");
    }
}
