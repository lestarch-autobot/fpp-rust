//! The serialized size of a type.

use super::{AliasType, ArrayType, EnumType, StringSize, StructType, Type};
use crate::semantics::{SymbolInterface, TypeVisitor};
use fpp_ast::{FloatKind, IntegerKind};
use num_traits::ToPrimitive;
use std::cell::RefCell;
use std::collections::HashMap;
use std::fmt::Debug;
use std::sync::Arc;

/// Why [`Type::serialized_size`] could not produce a size
#[derive(Debug, Copy, Clone, PartialEq, Eq)]
pub enum SerializedSizeError {
    /// The size depends on information that is not there: a framework definition
    /// that is not defined, a type that is not finalized, or a type with no
    /// serialized representation at all (`Integer`, an abstract type).
    Unavailable,
    /// The size does not fit in an `i128`, the representation of a size, so it
    /// is reported rather than silently wrapped.
    TooLarge,
}

/// Computes the serialized size of a type
///
/// Only displayable types have a serialized size; any other type has the error
/// [`SerializedSizeError::Unavailable`]. Assumes that `FinalizeTypeDefs` has
/// been run on the analysis: the size of a string uses the framework
/// definitions `FwSizeStoreType` and `FW_FIXED_LENGTH_STRING_SIZE`, and the
/// size of an array or struct uses the sizes that `FinalizeTypeDefs` computes.
///
/// The size is a product over the nesting depth of the type, so it grows faster
/// than any single array size: 128 levels of `array A = [2] B` reach 2^128
/// bytes. Sizes are `i128` values, so a size that does not fit is reported as
/// [`SerializedSizeError::TooLarge`] rather than wrapped.
///
/// A type may use one member type many times (`struct S0 { a: S1, b: S1 }`,
/// and so on down a chain of n structs): the size of each definition is
/// computed once, not once for each of its 2^n uses.
pub(crate) struct SerializedSize {
    /// The sizes of the alias, array and struct types visited, by the
    /// address of the type, which the type being visited keeps alive
    sizes: RefCell<HashMap<usize, Result<i128, SerializedSizeError>>>,
}

impl SerializedSize {
    /// A visitor that has computed no size yet
    pub(crate) fn new() -> Self {
        SerializedSize {
            sizes: RefCell::new(HashMap::new()),
        }
    }

    /// `n * size`, or [`SerializedSizeError::TooLarge`]
    /// The size of the definition at `key`, computed by `size` the first time
    fn once(
        &self,
        key: usize,
        size: impl FnOnce() -> Result<i128, SerializedSizeError>,
    ) -> Result<i128, SerializedSizeError> {
        if let Some(size) = self.sizes.borrow().get(&key) {
            return *size;
        }
        let size = size();
        self.sizes.borrow_mut().insert(key, size);
        size
    }

    fn scale(n: usize, size: i128) -> Result<i128, SerializedSizeError> {
        (n as i128)
            .checked_mul(size)
            .ok_or(SerializedSizeError::TooLarge)
    }
}

impl TypeVisitor for SerializedSize {
    type In<'a> = &'a crate::Analysis;

    type Out = Result<i128, SerializedSizeError>;

    fn default(&self, _: &crate::Analysis, _: &Type) -> Self::Out {
        Err(SerializedSizeError::Unavailable)
    }

    fn alias_type(&self, a: &crate::Analysis, t: &AliasType) -> Self::Out {
        self.once(std::ptr::from_ref(t) as usize, || {
            self.ty(a, &Type::underlying_type(&t.alias_type))
        })
    }

    fn array(&self, a: &crate::Analysis, t: &Arc<ArrayType>) -> Self::Out {
        self.once(Arc::as_ptr(t) as usize, || {
            let n = t.anon_array.size.ok_or(SerializedSizeError::Unavailable)?;
            SerializedSize::scale(n, self.ty(a, &t.anon_array.elt_type)?)
        })
    }

    fn boolean(&self, _: &crate::Analysis) -> Self::Out {
        Ok(1)
    }

    fn enumeration(&self, a: &crate::Analysis, t: &Arc<EnumType>) -> Self::Out {
        self.primitive_int(a, t.rep_type)
    }

    fn float(&self, _: &crate::Analysis, kind: FloatKind) -> Self::Out {
        match kind {
            FloatKind::F32 => Ok(4),
            FloatKind::F64 => Ok(8),
        }
    }

    fn primitive_int(&self, _: &crate::Analysis, kind: IntegerKind) -> Self::Out {
        match kind {
            IntegerKind::I8 | IntegerKind::U8 => Ok(1),
            IntegerKind::I16 | IntegerKind::U16 => Ok(2),
            IntegerKind::I32 | IntegerKind::U32 => Ok(4),
            IntegerKind::I64 | IntegerKind::U64 => Ok(8),
        }
    }

    fn string(&self, a: &crate::Analysis, size: &Option<StringSize>) -> Self::Out {
        let size = size.as_ref().map(|size| size.size);
        use SerializedSizeError::Unavailable;
        let length_size = {
            let fw_store_size_symbol = a
                .framework_definitions
                .type_map
                .get("FwSizeStoreType")
                .ok_or(Unavailable)?;
            let store_size_type = a
                .type_map
                .get(&fw_store_size_symbol.node())
                .ok_or(Unavailable)?;
            self.ty(a, store_size_type)?
        };
        let data_size = match size {
            Some(v) => v,
            None => {
                let default_string_size_symbol = a
                    .framework_definitions
                    .constant_map
                    .get("FW_FIXED_LENGTH_STRING_SIZE")
                    .ok_or(Unavailable)?;
                a.get_big_int_value(default_string_size_symbol.node())
                    .ok_or(Unavailable)?
                    .to_i128()
                    .ok_or(SerializedSizeError::TooLarge)?
            }
        };
        length_size
            .checked_add(data_size)
            .ok_or(SerializedSizeError::TooLarge)
    }

    fn struct_(&self, a: &crate::Analysis, t: &Arc<StructType>) -> Self::Out {
        self.once(Arc::as_ptr(t) as usize, || {
            let mut size = 0i128;
            for (m, t1) in &t.anon_struct.members {
                let member_size = self.ty(a, t1)?;
                let n = t.sizes.get(m).copied().unwrap_or(1);
                size = size
                    .checked_add(SerializedSize::scale(n as usize, member_size)?)
                    .ok_or(SerializedSizeError::TooLarge)?;
            }
            Ok(size)
        })
    }
}
