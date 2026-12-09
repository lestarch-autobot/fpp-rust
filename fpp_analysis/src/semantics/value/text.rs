//! The text of a string value.
//!
//! The reference keeps the result of every concatenation as a Java string,
//! so `constant c1 = c0 + c0`, repeated, doubles its memory at each step
//! until the length passes what a Java string can hold. Here a long
//! concatenation keeps its two operands instead and is written out only when
//! a tool prints it, so the memory of an analysis does not depend on the
//! lengths of the strings it computes, and the length is known without the
//! text.

use super::MathError;
use std::fmt;
use std::ops::Deref;
use std::sync::{Arc, OnceLock};

/// A concatenation at most this long in bytes is written out at once
const SHORT: usize = 256;

/// The limit of `java.lang.StringConcatHelper`: the UTF-16 code units of a
/// string are counted in an `int`
const MAX_LENGTH: u64 = i32::MAX as u64;

/// The text of a string value. Dereferences to `str`.
#[derive(Clone, Default)]
pub struct Text(Option<Arc<Node>>);

struct Node {
    /// The length in UTF-16 code units, which is the length of the Java string
    utf16_length: u64,
    /// The length in bytes of the UTF-8 text
    length: usize,
    /// Whether every character is below U+0100. The Java runtime stores such
    /// a string with one byte for each character and any other with two.
    is_latin1: bool,
    /// The operands of the concatenation, until the text is written out
    operands: Option<(Text, Text)>,
    text: OnceLock<Box<str>>,
}

impl Text {
    /// The text as a string slice. The first call for the result of a long
    /// concatenation writes the text out.
    pub fn as_str(&self) -> &str {
        match &self.0 {
            None => "",
            Some(node) => node.text.get_or_init(|| {
                let mut text = String::with_capacity(node.length);
                // The operands not written yet, the next one last
                let mut pending = vec![self];
                while let Some(Text(Some(node))) = pending.pop() {
                    match (node.text.get(), &node.operands) {
                        (Some(written), _) => text.push_str(written),
                        (None, Some((left, right))) => pending.extend([right, left]),
                        (None, None) => {}
                    }
                }
                text.into_boxed_str()
            }),
        }
    }

    /// The length in bytes of the UTF-8 text, which is not written out for it
    pub fn len(&self) -> usize {
        self.node().map_or(0, |node| node.length)
    }

    /// Whether the text has no character
    pub fn is_empty(&self) -> bool {
        self.0.is_none()
    }

    fn node(&self) -> Option<&Node> {
        self.0.as_deref()
    }

    /// The text of `self` followed by the text of `other`.
    ///
    /// Fails where the reference ends with `java.lang.OutOfMemoryError:
    /// Overflow: String length out of range`: when the result has more
    /// UTF-16 code units than an `int` counts, or more bytes than an `int`
    /// counts in the two-byte form.
    pub fn concat(&self, other: &Text) -> Result<Text, MathError> {
        let (Some(left), Some(right)) = (self.node(), other.node()) else {
            return Ok(if self.0.is_some() { self } else { other }.clone());
        };
        let utf16_length = left.utf16_length + right.utf16_length;
        let is_latin1 = left.is_latin1 && right.is_latin1;
        let bytes = if is_latin1 {
            utf16_length
        } else {
            2 * utf16_length
        };
        if bytes > MAX_LENGTH {
            return Err(MathError::StringOverflow);
        }
        let length = left.length + right.length;
        let node = Node {
            utf16_length,
            length,
            is_latin1,
            operands: Some((self.clone(), other.clone())),
            text: OnceLock::new(),
        };
        let text = Text(Some(Arc::new(node)));
        if length <= SHORT {
            text.as_str();
        }
        Ok(text)
    }
}

impl From<&str> for Text {
    fn from(text: &str) -> Text {
        if text.is_empty() {
            return Text(None);
        }
        Text(Some(Arc::new(Node {
            utf16_length: text.encode_utf16().count() as u64,
            length: text.len(),
            is_latin1: text.chars().all(|c| c < '\u{100}'),
            operands: None,
            text: OnceLock::from(Box::from(text)),
        })))
    }
}

impl Deref for Text {
    type Target = str;

    fn deref(&self) -> &str {
        self.as_str()
    }
}

impl PartialEq for Text {
    fn eq(&self, other: &Text) -> bool {
        match (self.node(), other.node()) {
            (Some(left), Some(right)) => {
                std::ptr::eq(left, right)
                    || (left.length == right.length && self.as_str() == other.as_str())
            }
            (left, right) => left.is_none() && right.is_none(),
        }
    }
}

impl fmt::Display for Text {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(self.as_str())
    }
}

impl fmt::Debug for Text {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        fmt::Debug::fmt(self.as_str(), f)
    }
}

/// A chain of concatenations is as deep as the model is long (`c1 = c0 + "a"`,
/// `c2 = c1 + "a"`, ...), so the operands are released in a loop, not by
/// recursion.
impl Drop for Node {
    fn drop(&mut self) {
        let mut pending: Vec<Text> = Vec::new();
        pending.extend(
            self.operands
                .take()
                .map(|(left, right)| [left, right])
                .into_iter()
                .flatten(),
        );
        while let Some(text) = pending.pop() {
            if let Some(mut node) = text.0.and_then(Arc::into_inner) {
                pending.extend(
                    node.operands
                        .take()
                        .map(|(left, right)| [left, right])
                        .into_iter()
                        .flatten(),
                );
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn doubled(text: &str, times: u32) -> Result<Text, MathError> {
        (0..times).try_fold(Text::from(text), |text, _| text.concat(&text))
    }

    #[test]
    fn concatenation_gives_the_text_of_both_operands() {
        let text = Text::from("ab").concat(&Text::from("c")).unwrap();
        assert_eq!(text.as_str(), "abc");
        let long = doubled("0123456789", 10).unwrap();
        assert_eq!(long.as_str(), "0123456789".repeat(1024));
        assert_eq!(long, Text::from("0123456789".repeat(1024).as_str()));
        assert_eq!(
            Text::default().concat(&Text::from("x")).unwrap().as_str(),
            "x"
        );
    }

    #[test]
    fn the_limit_is_that_of_a_java_string() {
        // One byte for each character below U+0100: 2^31 - 1 characters
        assert!(doubled("a", 30).is_ok());
        assert!(doubled("a", 31).is_err());
        assert!(doubled("\u{e9}", 30).is_ok());
        assert!(doubled("\u{e9}", 31).is_err());
        // Two bytes for each UTF-16 code unit otherwise: 2^30 - 1 code units
        assert!(doubled("\u{20ac}", 29).is_ok());
        assert!(doubled("\u{20ac}", 30).is_err());
        // A character outside the basic plane is two code units
        assert!(doubled("\u{1f600}", 28).is_ok());
        assert!(doubled("\u{1f600}", 29).is_err());
    }

    #[test]
    fn a_long_chain_is_released_without_recursion() {
        let long = "x".repeat(SHORT + 1);
        let text = (0..200_000).fold(Text::from(long.as_str()), |text, _| {
            text.concat(&Text::from("y")).unwrap()
        });
        assert_eq!(text.len(), SHORT + 1 + 200_000);
    }
}
