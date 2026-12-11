//! The text of `repr()` and `str()`, bounded.
//!
//! The analysis shares a value that is used twice; its `Display` writes the
//! value out each time. A struct of two members of one type, thirty levels
//! deep, is a kilobyte of source and 2^30 values of text. So no text of the
//! package is formatted without a bound: the formatting stops when the
//! bound is reached, in time and memory proportional to the bound.

use fpp_analysis::semantics::{AnonArrayValue, AnonStructValue, Text, Type, Value};
use pyo3::PyResult;
use pyo3::exceptions::PyValueError;
use std::fmt::{self, Write};
use std::sync::Arc;

/// The most bytes of a `repr()` or `str()`, the mark of the cut not counted
pub const MAX_TEXT_BYTES: usize = 4096;

/// What a text that was cut ends with
const CUT: &str = "...";

/// A text that takes no more than [`MAX_TEXT_BYTES`]
struct Bounded(String);

impl Write for Bounded {
    fn write_str(&mut self, text: &str) -> fmt::Result {
        let room = MAX_TEXT_BYTES - self.0.len();
        if text.len() <= room {
            self.0.push_str(text);
            return Ok(());
        }
        // The error ends the formatting: nothing is rendered beyond the cut
        let end = (0..=room).rev().find(|at| text.is_char_boundary(*at));
        self.0.push_str(&text[..end.unwrap_or(0)]);
        Err(fmt::Error)
    }
}

/// `format!`, cut after [`MAX_TEXT_BYTES`] and marked `...` there
pub fn bounded(arguments: fmt::Arguments<'_>) -> String {
    let mut text = Bounded(String::new());
    if text.write_fmt(arguments).is_err() {
        text.0.push_str(CUT);
    }
    text.0
}

/// The most values of a value that is written out, and the most bits of an
/// integer among them (4096 decimal digits)
const MAX_VALUES: usize = 4096;
const MAX_INTEGER_BITS: u64 = 13_606;

/// What is formatted for `this`: `this` itself, unless it is a value of the
/// analysis that is not written out. An integer is formatted whole before
/// the first byte of it is written, in time quadratic in its length, and
/// `constant b = a * a` thirty times over is an integer of 2^30 bits; a
/// value of more than [`MAX_VALUES`] values is not walked to its end either.
/// Such a value is `...`.
pub fn shown<T: fmt::Display + 'static>(this: &T) -> Shown<'_, T> {
    let value = (this as &dyn std::any::Any).downcast_ref::<Value>();
    let cut = value.is_some_and(|value| !written_out(value, &mut { MAX_VALUES }));
    Shown { this, cut }
}

/// See [`shown`]
pub struct Shown<'a, T> {
    this: &'a T,
    cut: bool,
}

impl<T: fmt::Display> fmt::Display for Shown<'_, T> {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self.cut {
            true => f.write_str(CUT),
            false => self.this.fmt(f),
        }
    }
}

/// Whether `value` has at most `room` values, none of them an integer of
/// more than [`MAX_INTEGER_BITS`]. Visits no more than `room` values.
fn written_out(value: &Value, room: &mut usize) -> bool {
    fpp_core::stack::grow(|| parts_written_out(value, room))
}

fn parts_written_out(value: &Value, room: &mut usize) -> bool {
    if *room == 0 {
        return false;
    }
    *room -= 1;
    match value {
        Value::Integer(integer) => integer.0.bits() <= MAX_INTEGER_BITS,
        Value::PrimitiveInteger(integer) => integer.value.bits() <= MAX_INTEGER_BITS,
        Value::AnonArray(array) => array_written_out(array, room),
        Value::Array(array) => array_written_out(&array.anon_array, room),
        Value::AnonStruct(members) => struct_written_out(members, room),
        Value::Struct(members) => struct_written_out(&members.anon_struct, room),
        // The text of a long concatenation exists only once it is asked for
        Value::String(string) => string.0.len() <= MAX_TEXT_BYTES,
        Value::AbsType(_) | Value::Float(_) | Value::Boolean(_) | Value::EnumConstant(_) => true,
    }
}

fn array_written_out(array: &AnonArrayValue, room: &mut usize) -> bool {
    match &array.scalar {
        // Written once, whatever the size of the array
        Some(element) => written_out(element, room),
        None => array.iter().all(|element| written_out(element, room)),
    }
}

fn struct_written_out(members: &AnonStructValue, room: &mut usize) -> bool {
    members
        .members
        .values()
        .all(|member| written_out(member, room))
}

/// The most parts of a value or type that a method of the analysis is called
/// on or takes: its values or types, and the bytes of its integers
pub const MAX_PARTS: usize = 1 << 16;

/// Refuses a method call on a value or a type of more than [`MAX_PARTS`]
/// parts, counted as a tree.
///
/// A value or type is shared where the model names it twice
/// (`constant b = { x = a, y = a }`), and the methods of the analysis visit
/// it once per use: thirty such constants are 2^30 visits, and a method
/// that builds a result of them (`get_type`, `default_value`) ends the
/// interpreter when the memory is used up, which cannot be caught. The
/// count stops at the bound, so it costs no more than that.
pub fn within_reach<T: 'static>(this: &T) -> PyResult<()> {
    let this = this as &dyn std::any::Any;
    DEEPEST.set(0);
    let mut room = MAX_PARTS;
    let within = if let Some(value) = this.downcast_ref::<Value>() {
        value_within(value, &mut room)
    } else if let Some(value) = this.downcast_ref::<Arc<Value>>() {
        value_within(value, &mut room)
    } else if let Some(ty) = this.downcast_ref::<Type>() {
        type_within(ty, &mut room)
    } else if let Some(ty) = this.downcast_ref::<Arc<Type>>() {
        type_within(ty, &mut room)
    } else {
        true
    };
    DEEPEST.set(MAX_PARTS - room);
    match within {
        true => Ok(()),
        false => Err(PyValueError::new_err(format!(
            "more than {MAX_PARTS} parts: not computed"
        ))),
    }
}

thread_local! {
    /// The parts of the receiver of the method that is about to be called,
    /// counted up to the bound: no nesting in it is deeper
    static DEEPEST: std::cell::Cell<usize> = const { std::cell::Cell::new(0) };
}

/// The parts up to which a method runs on the stack of the caller
const SHALLOW_PARTS: usize = 64;

/// The stack that a method gets for each part beyond [`SHALLOW_PARTS`]. The
/// deepest recursion of the analysis (`common_type` on structs) takes a
/// quarter of it per level.
const STACK_BYTES_PER_PART: usize = 8 << 10;

/// Calls a method of the analysis after [`within_reach`] has counted what it
/// is called on, with stack for a recursion as deep as that count, or as
/// deep as the largest argument that is not refused (`deep_argument`).
///
/// The methods of the analysis recurse over a type or value, and the thread
/// of the interpreter has a stack of 8 MiB or less: `common_type` on structs
/// nested 4,000 deep ends the interpreter with a segmentation fault. The
/// stack is address space until it is used.
pub fn with_stack<T>(deep_argument: bool, call: impl FnOnce() -> T) -> T {
    let parts = match deep_argument {
        true => MAX_PARTS,
        false => DEEPEST.get(),
    };
    match parts <= SHALLOW_PARTS {
        true => call(),
        false => stacker::grow(parts * STACK_BYTES_PER_PART, call),
    }
}

/// [`within_reach`] for a type or value that is passed to a method
pub fn argument_within_reach(argument: impl Reach) -> PyResult<()> {
    match argument.within(&mut { MAX_PARTS }) {
        true => Ok(()),
        false => Err(PyValueError::new_err(format!(
            "an argument of more than {MAX_PARTS} parts: not computed"
        ))),
    }
}

/// A type or value whose parts can be counted
pub trait Reach {
    /// Whether this has at most `room` parts; visits no more than that
    fn within(&self, room: &mut usize) -> bool;
}

impl Reach for Value {
    fn within(&self, room: &mut usize) -> bool {
        value_within(self, room)
    }
}

impl Reach for Type {
    fn within(&self, room: &mut usize) -> bool {
        type_within(self, room)
    }
}

impl<T: Reach> Reach for Arc<T> {
    fn within(&self, room: &mut usize) -> bool {
        (**self).within(room)
    }
}

impl<T: Reach> Reach for Option<T> {
    fn within(&self, room: &mut usize) -> bool {
        self.as_ref().is_none_or(|this| this.within(room))
    }
}

impl<T: Reach> Reach for &T {
    fn within(&self, room: &mut usize) -> bool {
        (**self).within(room)
    }
}

/// Refuses the text of a string value of more than [`MAX_PARTS`] bytes:
/// `constant b = a + a` thirty times over is a string of a gigabyte that the
/// analysis keeps as its operands, and the text stays in memory with the
/// model once it is written out.
pub fn within_reach_as_text<T: 'static>(this: &T) -> PyResult<()> {
    let text = (this as &dyn std::any::Any).downcast_ref::<Text>();
    match text.is_some_and(|text| text.len() > MAX_PARTS) {
        false => Ok(()),
        true => Err(PyValueError::new_err(format!(
            "more than {MAX_PARTS} bytes: not written out"
        ))),
    }
}

/// Refuses to list the elements of an array value of more than
/// [`MAX_PARTS`] elements: the default value of `array A = [2147483647] U8`
/// is stored as one element and a size, and a list of it is 16 GiB.
pub fn within_reach_as_list<T: 'static>(this: &T) -> PyResult<()> {
    let array = (this as &dyn std::any::Any).downcast_ref::<AnonArrayValue>();
    match array.is_some_and(|array| array.len() > MAX_PARTS) {
        false => Ok(()),
        true => Err(PyValueError::new_err(format!(
            "more than {MAX_PARTS} elements: not listed"
        ))),
    }
}

fn value_within(value: &Value, room: &mut usize) -> bool {
    fpp_core::stack::grow(|| value_parts_within(value, room))
}

fn value_parts_within(value: &Value, room: &mut usize) -> bool {
    if *room == 0 {
        return false;
    }
    *room -= 1;
    let array = |array: &AnonArrayValue, room: &mut usize| match &array.scalar {
        Some(element) => value_within(element, room),
        None => array.iter().all(|element| value_within(element, room)),
    };
    let members = |members: &AnonStructValue, room: &mut usize| {
        let mut members = members.members.values();
        members.all(|member| value_within(member, room))
    };
    match value {
        Value::AnonArray(value) => array(value, room),
        Value::Array(value) => array(&value.anon_array, room),
        Value::AnonStruct(value) => members(value, room),
        Value::Struct(value) => members(&value.anon_struct, room),
        // Arithmetic on integers costs up to the product of their lengths
        Value::Integer(integer) => integer_within(integer.0.bits(), room),
        Value::PrimitiveInteger(integer) => integer_within(integer.value.bits(), room),
        // A method that reads the text of a string writes all of it out
        Value::String(string) => bytes_within(string.0.len(), room),
        Value::AbsType(_) | Value::Float(_) | Value::Boolean(_) | Value::EnumConstant(_) => true,
    }
}

/// An integer is one part and one more for each byte of it
fn integer_within(bits: u64, room: &mut usize) -> bool {
    bytes_within(usize::try_from(bits / 8).unwrap_or(usize::MAX), room)
}

/// A string is one part and one more for each byte of it
fn bytes_within(bytes: usize, room: &mut usize) -> bool {
    let within = bytes <= *room;
    *room = room.saturating_sub(bytes);
    within
}

fn type_within(ty: &Type, room: &mut usize) -> bool {
    fpp_core::stack::grow(|| type_parts_within(ty, room))
}

fn type_parts_within(ty: &Type, room: &mut usize) -> bool {
    if *room == 0 {
        return false;
    }
    *room -= 1;
    let members = |members: &[(String, Arc<Type>)], room: &mut usize| {
        members.iter().all(|(_, member)| type_within(member, room))
    };
    match ty {
        Type::Alias(alias) => type_within(&alias.alias_type, room),
        Type::Array(array) => type_within(&array.anon_array.elt_type, room),
        Type::AnonArray(array) => type_within(&array.elt_type, room),
        Type::Struct(struct_) => members(&struct_.anon_struct.members, room),
        Type::AnonStruct(struct_) => members(&struct_.members, room),
        Type::PrimitiveInt(_)
        | Type::Float(_)
        | Type::String(_)
        | Type::Boolean
        | Type::Integer
        | Type::Abs(_)
        | Type::Enum(_) => true,
    }
}

#[cfg(test)]
mod tests {
    use super::{MAX_TEXT_BYTES, bounded};
    use std::fmt;

    /// Writes itself twice per level: 2^depth leaves
    struct Doubling(u32);

    impl fmt::Display for Doubling {
        fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
            match self.0 {
                0 => f.write_str("é"),
                depth => write!(f, "({} {})", Doubling(depth - 1), Doubling(depth - 1)),
            }
        }
    }

    #[test]
    fn short_text_is_whole() {
        assert_eq!(bounded(format_args!("<A {}>", Doubling(1))), "<A (é é)>");
    }

    #[test]
    fn long_text_is_cut_without_being_made() {
        // 2^200 leaves: made whole, this would not end
        let text = bounded(format_args!("<A {}>", Doubling(200)));
        assert!(text.ends_with("..."), "{text}");
        assert!(text.len() <= MAX_TEXT_BYTES + 3);
        assert!(text.len() >= MAX_TEXT_BYTES - 1);
    }
}
