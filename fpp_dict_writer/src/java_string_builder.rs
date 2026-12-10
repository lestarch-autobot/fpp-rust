//! The capacity of the `java.lang.StringBuilder` that the reference prints a
//! dictionary into, and the errors it ends with.
//!
//! The reference prints a dictionary into one string before it writes it
//! (`Printer.spaces2` of circe, which appends to a `StringBuilder`). A
//! dictionary that is too long for that ends the reference with an
//! `OutOfMemoryError` that no amount of memory avoids. Whether it does, and
//! with which message, depends on the capacity of the builder at the append
//! that fails, not only on the length of the text: the capacity grows in
//! steps, and a step may ask for more than a Java array can hold when the
//! text itself would have fit.
//!
//! The rules below are measurements, not a port: the public methods
//! `capacity()`, `length()` and `append` of `StringBuilder` were observed on
//! a Java runtime (JDK 25.0.5 of GraalVM, heap of 26 GB) for capacities and
//! lengths on both sides of every limit, and the tool of the reference was
//! run at the limits, as the jar on that runtime and as the native image of
//! the pinned commit that this tool replaces
//! (`scripts/build-reference-native.sh`, GraalVM for JDK 25.0.5). The two
//! differ in one rule, the largest array of bytes: 2^31 - 2 in the native
//! image, 2^31 - 3 on the Java runtime, which ends with `Requested array
//! size exceeds VM limit` for an array of 2^31 - 2. The rules here are those
//! of the native image.
//!
//! The message depends on the release of the JDK: up to 25.0.4 (Temurin, and
//! the native image of `fprime-fpp` 4.0.0a2) a builder that is to grow by
//! more than one byte beyond the largest array ends with `Required array
//! length <old> + <growth> is too large`; 25.0.5 has `Required length exceeds
//! implementation limit` for all of them, which is what this module has. The
//! limits are the same in both. On a smaller heap the reference fails
//! earlier with `Java heap space`, which is a property of the machine and is
//! not reproduced.

/// The error of the Java runtime of the reference for a dictionary that is
/// too large: the text after `Exception in thread "main" `.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OutOfMemoryError(pub String);

/// The capacity of a new builder.
const INITIAL_CAPACITY: u64 = 16;

/// The length that an array grows to when twice its length is too much but
/// this is enough.
const SOFT_MAX_ARRAY_LENGTH: u64 = (1 << 31) - 9;

/// The largest array of bytes.
const MAX_ARRAY_LENGTH: u64 = (1 << 31) - 2;

/// The capacity from which a builder cannot switch to two bytes per code
/// unit.
const UTF16_CAPACITY_LIMIT: u64 = (1 << 30) - 1;

/// The room that the builder makes before it appends a `double`.
pub const DOUBLE_ROOM: u64 = 24;

/// The length, capacity and coding of a `java.lang.StringBuilder`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct JavaStringBuilder {
    /// The number of UTF-16 code units appended.
    length: u64,
    /// The number of code units that the array of the builder holds.
    capacity: u64,
    /// Whether a character outside of Latin-1 was appended, from which point
    /// the builder holds two bytes for each code unit.
    utf16: bool,
}

impl Default for JavaStringBuilder {
    fn default() -> Self {
        JavaStringBuilder {
            length: 0,
            capacity: INITIAL_CAPACITY,
            utf16: false,
        }
    }
}

impl JavaStringBuilder {
    /// The number of UTF-16 code units appended.
    pub fn length(&self) -> u64 {
        self.length
    }

    /// The number of code units that fit before the builder grows.
    pub fn room(&self) -> u64 {
        self.capacity - self.length
    }

    /// How many texts of `units` code units, appended before, can be
    /// appended without a change of the capacity, with the room that a
    /// number asks for to spare.
    pub fn copies_that_fit(&self, units: u64) -> u64 {
        match units {
            0 => u64::MAX,
            _ => self.room().saturating_sub(DOUBLE_ROOM) / units,
        }
    }

    /// Append the characters of `text` in one call.
    pub fn append(&mut self, text: &str) -> Result<(), OutOfMemoryError> {
        let units = text.chars().map(|c| c.len_utf16() as u64).sum();
        let beyond_latin1 = text.chars().any(|c| c > '\u{ff}');
        self.append_units(units, units, beyond_latin1)
    }

    /// Append the digits of a `double`, for which the builder makes more
    /// room than they take.
    pub fn append_double(&mut self, digits: &str) -> Result<(), OutOfMemoryError> {
        self.append_units(digits.len() as u64, DOUBLE_ROOM, false)
    }

    /// Append `units` code units that are known to fit ([`Self::room`]) and
    /// are in the coding of the builder.
    pub fn append_within_capacity(&mut self, units: u64) {
        debug_assert!(units <= self.room());
        self.length += units;
    }

    fn append_units(
        &mut self,
        units: u64,
        room: u64,
        beyond_latin1: bool,
    ) -> Result<(), OutOfMemoryError> {
        self.ensure_capacity(self.length + room)?;
        if beyond_latin1 && !self.utf16 {
            if self.capacity >= UTF16_CAPACITY_LIMIT {
                return Err(error(format!(
                    "UTF16 String size is {}, should be less than {UTF16_CAPACITY_LIMIT}",
                    self.capacity
                )));
            }
            self.utf16 = true;
        }
        self.length += units;
        Ok(())
    }

    /// Grow the array so that it holds `minimum` code units: to twice its
    /// length and two more units, or to what is needed if that is more; near
    /// the largest array, to as little as possible.
    fn ensure_capacity(&mut self, minimum: u64) -> Result<(), OutOfMemoryError> {
        if minimum <= self.capacity {
            return Ok(());
        }
        // The lengths of the array, in bytes
        let width = if self.utf16 { 2 } else { 1 };
        let old = self.capacity * width;
        let needed = minimum * width;
        let preferred = needed.max(2 * old + 2 * width);
        let new = if preferred <= SOFT_MAX_ARRAY_LENGTH {
            preferred
        } else if needed <= SOFT_MAX_ARRAY_LENGTH {
            SOFT_MAX_ARRAY_LENGTH
        } else if needed <= MAX_ARRAY_LENGTH {
            needed
        } else {
            return Err(error("Required length exceeds implementation limit".into()));
        };
        self.capacity = new / width;
        Ok(())
    }
}

fn error(message: String) -> OutOfMemoryError {
    OutOfMemoryError(format!("java.lang.OutOfMemoryError: {message}"))
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A builder of the given capacity and length.
    fn builder(capacity: u64, length: u64, utf16: bool) -> JavaStringBuilder {
        JavaStringBuilder {
            length,
            capacity,
            utf16,
        }
    }

    /// The capacity after appending `units` characters, or the message of
    /// the error.
    fn appended(mut builder: JavaStringBuilder, units: u64, beyond: bool) -> Result<u64, String> {
        match builder.append_units(units, units, beyond) {
            Ok(()) => Ok(builder.capacity),
            Err(OutOfMemoryError(message)) => Err(message
                .strip_prefix("java.lang.OutOfMemoryError: ")
                .expect("the error is an OutOfMemoryError")
                .to_string()),
        }
    }

    // The expectations of these tests are the output of a Java program that
    // builds a `StringBuilder` of the capacity (`new StringBuilder(n)`) and
    // length (`setLength`), appends, and prints `capacity()` or the error
    // (JDK 25.0.5 of GraalVM, -Xmx26g), but for the rows marked "native image":
    // there the Java runtime ends with `Requested array size exceeds VM
    // limit` for an array of 2^31 - 2 bytes, which the native image of the
    // reference has (scripts/differential-oversized.sh).

    #[test]
    fn a_builder_grows_to_twice_its_capacity_and_two() {
        let mut b = JavaStringBuilder::default();
        assert_eq!(b.capacity, 16);
        for (text, capacity) in [("x".repeat(17), 34), ("x".repeat(100), 117)] {
            b.append(&text).unwrap();
            assert_eq!(b.capacity, capacity, "{}", text.len());
        }
        assert_eq!(b.length(), 117);
        // A double asks for room for 24 characters, whatever its digits
        for (room, capacity) in [(23, 202), (24, 100)] {
            for utf16 in [false, true] {
                let mut b = builder(100, 100 - room, utf16);
                b.append_double("1.5").unwrap();
                assert_eq!((b.capacity, b.length), (capacity, 103 - room));
            }
        }
        assert_eq!(appended(builder(100, 98, false), 3, true), Ok(202));
        assert_eq!(appended(builder(100, 100, false), 3000, true), Ok(3100));
    }

    #[test]
    fn latin1_text_ends_at_the_largest_array() {
        const SOFT: u64 = 2_147_483_639;
        for (capacity, length, units, result) in [
            (1 << 30, 1 << 30, 1, Ok(SOFT)),
            (1_073_741_819, 1_073_741_819, 1, Ok(SOFT)),
            (1_500_000_000, 1_400_000_000, 100_000_001, Ok(SOFT)),
            (1_500_000_000, 1_400_000_000, 747_483_639, Ok(SOFT)),
            (1_500_000_000, 1_400_000_000, 747_483_640, Ok(SOFT + 1)),
            (1_500_000_000, 1_400_000_000, 747_483_645, Ok(SOFT + 6)),
            // Native image
            (1_500_000_000, 1_400_000_000, 747_483_646, Ok(SOFT + 7)),
            (
                1_500_000_000,
                1_400_000_000,
                747_483_647,
                Err("Required length exceeds implementation limit"),
            ),
            (
                1_500_000_000,
                1_400_000_000,
                747_483_648,
                Err("Required length exceeds implementation limit"),
            ),
            (SOFT - 1, SOFT - 1, 1, Ok(SOFT)),
            (SOFT - 1, SOFT - 1, 7, Ok(SOFT + 6)),
            // Native image
            (SOFT - 1, SOFT - 1, 8, Ok(SOFT + 7)),
            (
                SOFT - 1,
                SOFT - 1,
                10,
                Err("Required length exceeds implementation limit"),
            ),
            (SOFT, SOFT, 6, Ok(SOFT + 6)),
            (
                SOFT,
                SOFT,
                8,
                Err("Required length exceeds implementation limit"),
            ),
        ] {
            assert_eq!(
                appended(builder(capacity, length, false), units, false),
                result.map_err(str::to_string),
                "{capacity} {length} {units}"
            );
        }
    }

    #[test]
    fn utf16_text_ends_at_half_the_largest_array() {
        const SOFT: u64 = 1_073_741_819;
        for (capacity, length, units, result) in [
            (536_870_910, 536_870_910, 1, Ok(SOFT)),
            (536_870_912, 536_870_912, 3, Ok(SOFT)),
            (800_000_000, 700_000_000, 100_000_001, Ok(SOFT)),
            // Native image
            (800_000_000, 700_000_000, 373_741_823, Ok(SOFT + 4)),
            (
                800_000_000,
                700_000_000,
                373_741_824,
                Err("Required length exceeds implementation limit"),
            ),
            // Native image
            (1_073_741_822, 1_073_741_822, 1, Ok(SOFT + 4)),
            (
                1_073_741_822,
                1_073_741_822,
                2,
                Err("Required length exceeds implementation limit"),
            ),
        ] {
            assert_eq!(
                appended(builder(capacity, length, true), units, false),
                result.map_err(str::to_string),
                "{capacity} {length} {units}"
            );
        }
    }

    #[test]
    fn the_first_character_outside_latin1_needs_a_small_capacity() {
        let size = |capacity| {
            Err(format!(
                "UTF16 String size is {capacity}, should be less than 1073741823"
            ))
        };
        for (capacity, length, units, result) in [
            (1_073_741_822, 10, 1, Ok(1_073_741_822)),
            (1_073_741_823, 10, 1, size(1_073_741_823)),
            (2_000_000_000, 10, 3, size(2_000_000_000)),
            // The builder first grows as for Latin-1
            (500_000_000, 500_000_000, 3, Ok(1_000_000_002)),
            (536_870_910, 536_870_910, 1, Ok(1_073_741_822)),
            (536_870_909, 536_870_908, 3, Ok(1_073_741_820)),
            (600_000_000, 600_000_000, 1, size(1_200_000_002)),
            (1_073_741_822, 1_073_741_822, 1, size(2_147_483_639)),
            (2_147_483_639, 2_147_483_639, 1, size(2_147_483_640)),
            // Native image
            (2_147_483_639, 2_147_483_639, 7, size(2_147_483_646)),
        ] {
            assert_eq!(
                appended(builder(capacity, length, false), units, true),
                result,
                "{capacity} {length} {units}"
            );
        }
    }
}
