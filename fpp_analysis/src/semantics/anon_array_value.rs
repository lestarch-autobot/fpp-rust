//! Anonymous array values. A repeated default is stored as one element and a count.

use super::value::anon_array_of_element;
use super::value::shared::SharedConversions;
use super::{ArrayValue, Value};
use crate::semantics::{AnonArrayType, ArrayType, Type};
use std::sync::Arc;

/// Anonymous array values
#[derive(Debug, Clone)]
pub struct AnonArrayValue {
    /// The elements, in order
    pub(super) elements: Elements,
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
pub(super) enum Elements {
    /// One value per element. Shared, as the values of the reference are: an
    /// array expression whose elements name one constant holds references to
    /// its value, so a chain of constants that are each `[c, c]` of the next
    /// one is a graph of as many lists as there are constants, not a tree
    /// of 2^n.
    List(Arc<Vec<Value>>),
    /// `size` copies of one element
    Repeated { element: Arc<Value>, size: usize },
}

impl AnonArrayValue {
    /// An anonymous array value with the given elements
    pub fn new(elements: Vec<Value>) -> AnonArrayValue {
        AnonArrayValue {
            elements: Elements::List(Arc::new(elements)),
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
            elements: Elements::List(Arc::new(Vec::new())),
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

    /// Whether this value and `other` are one value: the same elements in
    /// storage, not merely equal ones
    pub fn same_elements(&self, other: &AnonArrayValue) -> bool {
        let same_scalar = match (&self.scalar, &other.scalar) {
            (Some(a), Some(b)) => Arc::ptr_eq(a, b),
            (None, None) => true,
            _ => false,
        };
        same_scalar
            && match (&self.elements, &other.elements) {
                (Elements::List(a), Elements::List(b)) => Arc::ptr_eq(a, b),
                (
                    Elements::Repeated {
                        element: a,
                        size: m,
                    },
                    Elements::Repeated {
                        element: b,
                        size: n,
                    },
                ) => m == n && Arc::ptr_eq(a, b),
                _ => false,
            }
    }

    /// The address of the elements, which identifies them among the values
    /// that are alive. `None` for an array that has none, is one repeated
    /// element or was promoted from a scalar.
    pub fn storage(&self) -> Option<usize> {
        match &self.elements {
            _ if self.scalar.is_some() => None,
            Elements::List(elements) if elements.is_empty() => None,
            Elements::List(elements) => Some(elements.as_ptr() as usize),
            // One element and a size: cheap to convert, and the element does
            // not identify the array
            Elements::Repeated { .. } => None,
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
                    self.convert_elements(elt_type)
                } else {
                    None
                }
            }
        }
    }

    /// Convert each element to `elt_type`, as `convertElements` of the
    /// reference does: to the underlying type of the element type
    pub(super) fn convert_elements(&self, elt_type: &Arc<Type>) -> Option<AnonArrayValue> {
        let elt_type = Type::underlying_type(elt_type);
        let mut shared = SharedConversions::default();
        Some(AnonArrayValue {
            elements: self.try_map_elements(|e| shared.convert(e, &elt_type))?,
            scalar: None,
        })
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
            Elements::List(elements) => Elements::List(Arc::new(
                elements.iter().map(f).collect::<Option<Vec<Value>>>()?,
            )),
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
