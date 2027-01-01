//! Vector values: a sequence whose length is at most the maximum size of its
//! type.

use super::AnonArrayValue;
use crate::semantics::{AnonVectorType, Type, VectorType};
use std::sync::Arc;

/// Anonymous vector values
#[derive(Debug, Clone)]
pub struct AnonVectorValue {
    /// The elements, in order
    pub elements: AnonArrayValue,
    /// The element type of a value that has no elements to tell it, if the
    /// value has one: `< >` has none
    pub elt_type: Option<Arc<Type>>,
}

/// Vector values
#[derive(Debug, Clone)]
pub struct VectorValue {
    /// The elements, in order
    pub elements: AnonArrayValue,
    /// The type of the value
    pub ty: Arc<VectorType>,
}

/// Convert the elements of a vector value to an anonymous vector type
pub(super) fn convert_to_anon_vector(
    elements: &AnonArrayValue,
    ty: &AnonVectorType,
) -> Option<AnonVectorValue> {
    Some(AnonVectorValue {
        elements: match &ty.elt_type {
            Some(elt_type) => elements.convert_elements(elt_type)?,
            None if elements.is_empty() => elements.clone(),
            None => return None,
        },
        elt_type: ty.elt_type.clone(),
    })
}

/// Convert the elements of a vector value to a vector type. A maximum size that
/// is not known yet allows any number of elements: the value is converted again
/// when the type is finalized.
pub(super) fn convert_to_vector(
    elements: &AnonArrayValue,
    ty: &Arc<VectorType>,
) -> Option<VectorValue> {
    if ty.max_size.is_some_and(|size| elements.len() > size) {
        return None;
    }
    Some(VectorValue {
        elements: elements.convert_elements(ty.elt_type())?,
        ty: ty.clone(),
    })
}

impl AnonVectorValue {
    /// An anonymous vector value whose elements have the type `elt_type`
    pub fn new(elements: Vec<super::Value>, elt_type: Option<Arc<Type>>) -> AnonVectorValue {
        AnonVectorValue {
            elements: AnonArrayValue::new(elements),
            elt_type,
        }
    }

    /// The type of the value
    pub fn get_type(&self) -> AnonVectorType {
        AnonVectorType {
            elt_type: match self.elements.get(0) {
                Some(element) => Some(element.get_type()),
                None => self.elt_type.clone(),
            },
        }
    }
}
