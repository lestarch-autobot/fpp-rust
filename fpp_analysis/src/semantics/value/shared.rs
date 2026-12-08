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
