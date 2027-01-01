//! Conversions of values that share their storage.

use super::Value;
use crate::semantics::Type;
use std::collections::HashMap;
use std::sync::Arc;

impl Value {
    /// What identifies the shared storage of an aggregate value: two values
    /// with the same key are the same value. `None` for a value that shares
    /// nothing.
    pub(super) fn storage_key(&self) -> Option<(usize, usize)> {
        match self {
            Value::AnonArray(array) => Some((array.storage()?, 0)),
            Value::Array(array) => {
                Some((array.anon_array.storage()?, Arc::as_ptr(&array.ty) as usize))
            }
            Value::AnonStruct(value) => Some((Arc::as_ptr(&value.members) as usize, 0)),
            Value::Struct(value) => Some((
                Arc::as_ptr(&value.anon_struct.members) as usize,
                Arc::as_ptr(&value.ty) as usize,
            )),
            Value::AnonVector(vector) => Some((vector.elements.storage()?, 1)),
            Value::Vector(vector) => {
                Some((vector.elements.storage()?, Arc::as_ptr(&vector.ty) as usize))
            }
            _ => None,
        }
    }
}

/// The conversions of the members of one aggregate value
///
/// The members of an aggregate may be one shared value (`[c, c]`, where `c`
/// is itself such an array, and so on): converting each use on its own takes
/// 2^n conversions for a chain of n constants. A shared value is converted
/// once for each type it is converted to.
#[derive(Default)]
pub(crate) struct SharedConversions(HashMap<(usize, usize, usize), Option<Value>>);

impl SharedConversions {
    /// `value.convert(ty)`, computed once for a value that shares its storage.
    /// The values converted through `self` must outlive it.
    pub(crate) fn convert(&mut self, value: &Value, ty: &Arc<Type>) -> Option<Value> {
        let Some((storage, def)) = value.storage_key() else {
            return value.convert(ty);
        };
        self.0
            .entry((storage, def, Arc::as_ptr(ty) as usize))
            .or_insert_with(|| value.convert(ty))
            .clone()
    }
}

pub use typed::TypedValues;

/// The aggregate values found to have a type already, while a
/// [`TypedValues`] lives.
///
/// An array expression converts each element to the element type, which
/// first asks whether the element has that type, down to its leaves: an
/// expression nested n deep asks n^2 / 2 times without this. The table
/// holds each value and type it names, so no address in it is used for
/// another object; it is emptied when the last `TypedValues` is dropped.
pub(super) mod typed {
    use super::{Arc, HashMap, Type, Value};
    use std::cell::RefCell;

    #[derive(Default)]
    struct Table {
        holders: usize,
        known: HashMap<(usize, usize, usize), (Value, Arc<Type>)>,
    }

    thread_local! {
        static TABLE: RefCell<Table> = RefCell::default();
    }

    /// While it lives, a value found to have a type is not looked at again
    pub struct TypedValues(());

    impl TypedValues {
        pub fn begin() -> TypedValues {
            TABLE.with_borrow_mut(|table| table.holders += 1);
            TypedValues(())
        }
    }

    impl Drop for TypedValues {
        fn drop(&mut self) {
            let known = TABLE.with_borrow_mut(|table| {
                table.holders -= 1;
                match table.holders {
                    0 => std::mem::take(&mut table.known),
                    _ => HashMap::new(),
                }
            });
            // The values are as deep as the model nests them
            fpp_core::stack::grow(|| drop(known));
        }
    }

    pub(in super::super) fn known(key: (usize, usize, usize)) -> bool {
        TABLE.with_borrow(|table| table.known.contains_key(&key))
    }

    pub(in super::super) fn learn(key: (usize, usize, usize), value: &Value, ty: &Arc<Type>) {
        TABLE.with_borrow_mut(|table| {
            if table.holders > 0 {
                table.known.insert(key, (value.clone(), ty.clone()));
            }
        });
    }
}
