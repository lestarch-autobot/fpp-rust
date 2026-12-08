//! Anonymous array values. A repeated default is stored as one element and a count.

use super::value::anon_array_of_element;
use super::{ArrayValue, Value};
use crate::semantics::{AnonArrayType, ArrayType};
use std::sync::Arc;

/// Anonymous array values
#[derive(Debug, Clone)]
pub struct AnonArrayValue {
    /// The elements, in order
    elements: Elements,
    /// The single element that this value was promoted from, when the array
    /// size was not known.
    pub scalar: Option<Arc<Value>>,
}

/// The elements of an anonymous array value
///
/// An array filled with one element (the default value of an array type, or a
/// scalar promoted to an array) stores the element once, whatever its size:
/// the size of an array may be as large as 2^31 - 1.
#[derive(Debug, Clone)]
enum Elements {
    /// One value per element; shared, so that a copy of a nested value
    /// does not copy what it contains
    List(Arc<[Value]>),
    /// `size` copies of one element
    Repeated { element: Arc<Value>, size: usize },
}

impl AnonArrayValue {
    /// An anonymous array value with the given elements
    pub fn new(elements: Vec<Value>) -> AnonArrayValue {
        AnonArrayValue {
            elements: Elements::List(elements.into()),
            scalar: None,
        }
    }

    /// An anonymous array value of `size` copies of one element
    pub fn repeated(elt: Value, size: usize) -> AnonArrayValue {
        AnonArrayValue {
            elements: Elements::Repeated {
                element: Arc::new(elt),
                size,
            },
            scalar: None,
        }
    }

    /// A single element promoted to an anonymous array value of unknown size:
    /// the element is recorded as the array's scalar and there are no elements
    pub fn promoted(elt: Value) -> AnonArrayValue {
        AnonArrayValue {
            elements: Elements::List(Arc::new([])),
            scalar: Some(Arc::new(elt)),
        }
    }

    /// The number of elements
    pub fn len(&self) -> usize {
        match &self.elements {
            Elements::List(elements) => elements.len(),
            Elements::Repeated { size, .. } => *size,
        }
    }

    /// Whether there are no elements
    pub fn is_empty(&self) -> bool {
        self.len() == 0
    }

    /// The elements, in order
    pub fn iter(&self) -> impl ExactSizeIterator<Item = &Value> {
        (0..self.len()).map(|index| self.element(index))
    }

    /// All the elements, in order, as a list of `len()` references. Prefer
    /// [`AnonArrayValue::iter`] and [`AnonArrayValue::repeated_element`],
    /// which do not allocate.
    pub fn elements(&self) -> Vec<&Value> {
        self.iter().collect()
    }

    /// The element at `index`, if any
    pub fn get(&self, index: usize) -> Option<&Value> {
        (index < self.len()).then(|| self.element(index))
    }

    /// The one element that fills the array, if it is stored once: see
    /// [`AnonArrayValue::repeated`]
    pub fn repeated_element(&self) -> Option<&Value> {
        match &self.elements {
            Elements::List(_) => None,
            Elements::Repeated { element, .. } => Some(element),
        }
    }

    /// The element at `index`, which is in bounds
    fn element(&self, index: usize) -> &Value {
        match &self.elements {
            Elements::List(elements) => &elements[index],
            Elements::Repeated { element, .. } => element,
        }
    }

    /// Convert this value to an anonymous array type
    pub(crate) fn convert_to_anon_array(
        &self,
        anon_array_type: &AnonArrayType,
    ) -> Option<AnonArrayValue> {
        let AnonArrayType { size, elt_type } = anon_array_type;
        match &self.scalar {
            // This value is a scalar promoted to an array of unknown size
            // Fill in the elements, if the size is now known
            Some(scalar_value) => Some(anon_array_of_element(
                scalar_value.convert(elt_type)?,
                *size,
            )),
            None => {
                if ArrayType::sizes_match(Some(self.len()), *size) {
                    // `convertElements` of the reference converts to the
                    // underlying type of the element type
                    let elt_type = crate::semantics::Type::underlying_type(elt_type);
                    Some(AnonArrayValue {
                        elements: self.try_map_elements(|e| e.convert(&elt_type))?,
                        scalar: None,
                    })
                } else {
                    None
                }
            }
        }
    }

    /// Convert this value to an array type
    pub(crate) fn convert_to_array(&self, array_type: &Arc<ArrayType>) -> Option<ArrayValue> {
        Some(ArrayValue {
            anon_array: self.convert_to_anon_array(&array_type.anon_array)?,
            ty: array_type.clone(),
        })
    }

    /// Applies `f` to each element; a repeated element is mapped once,
    /// whatever the array's size. Returns `None` as soon as `f` does.
    fn try_map_elements(&self, mut f: impl FnMut(&Value) -> Option<Value>) -> Option<Elements> {
        Some(match &self.elements {
            Elements::List(elements) => {
                Elements::List(elements.iter().map(f).collect::<Option<_>>()?)
            }
            Elements::Repeated { element, size } => Elements::Repeated {
                element: Arc::new(f(element)?),
                size: *size,
            },
        })
    }

    /// Truncates elementwise
    pub(super) fn truncate(&self) -> AnonArrayValue {
        AnonArrayValue {
            elements: self
                .try_map_elements(|e| Some(e.truncate()))
                .expect("an infallible mapping cannot fail"),
            scalar: self.scalar.as_ref().map(|s| Arc::new(s.truncate())),
        }
    }
}
