//! Reading a source file as the reference tools read it.
//!
//! The reference reads a file or standard input to its end into one array
//! of UTF-16 code units (`File.openRead`: `Source.toArray`), whatever the
//! file is: a regular file, a FIFO, a device. A Java array holds at most
//! [`MAX_CODE_UNITS`], and the reference reports a longer input, such as
//! `/dev/zero`, as a file that it cannot open. So do the compiler tools,
//! which therefore read no more than that of any input.

use std::io::{self, Read};

/// The longest input that the reference reads, in UTF-16 code units: the
/// longest array of the Java runtime (`Integer.MAX_VALUE - 8` elements),
/// which the array builder of Scala does not grow beyond. Measured with the
/// native image of the reference on inputs of line feeds: one of this
/// length is parsed, one of one more cannot be opened.
pub const MAX_CODE_UNITS: u64 = 2_147_483_639;

/// The text that `input` gives up to its end, if it is UTF-8 of at most
/// [`MAX_CODE_UNITS`].
pub fn read_text(input: impl Read) -> io::Result<String> {
    read_text_up_to(input, MAX_CODE_UNITS)
}

fn read_text_up_to(mut input: impl Read, limit: u64) -> io::Result<String> {
    let mut bytes = Vec::new();
    let mut code_units = 0;
    loop {
        let read_before = bytes.len();
        // A code unit is at least one byte, so this reads at most one
        // byte beyond the limit
        let room = limit + 1 - code_units;
        if input.by_ref().take(room).read_to_end(&mut bytes)? == 0 {
            break;
        }
        code_units += bytes[read_before..]
            .iter()
            .map(|byte| code_units_started_by(*byte))
            .sum::<u64>();
        if code_units > limit {
            return Err(io::Error::new(
                io::ErrorKind::InvalidData,
                format!("the input is longer than {limit} UTF-16 code units"),
            ));
        }
    }
    String::from_utf8(bytes).map_err(|error| io::Error::new(io::ErrorKind::InvalidData, error))
}

/// How many UTF-16 code units the character has whose UTF-8 encoding
/// `byte` starts: none if `byte` continues an encoding, two if the
/// character is outside the Basic Multilingual Plane.
fn code_units_started_by(byte: u8) -> u64 {
    match byte {
        0x80..=0xBF => 0,
        0xF0..=0xFF => 2,
        _ => 1,
    }
}

#[cfg(test)]
mod tests {
    use super::{MAX_CODE_UNITS, read_text, read_text_up_to};
    use std::io::{ErrorKind, Read};

    #[test]
    fn text_up_to_the_limit_is_read() {
        assert_eq!(read_text_up_to("abc".as_bytes(), 3).unwrap(), "abc");
        assert_eq!(read_text_up_to("".as_bytes(), 0).unwrap(), "");
    }

    #[test]
    fn the_limit_counts_utf16_code_units() {
        // Three bytes, one code unit; four bytes, two code units
        assert_eq!(
            read_text_up_to("\u{20ac}".as_bytes(), 1).unwrap(),
            "\u{20ac}"
        );
        assert_eq!(
            read_text_up_to("\u{1f600}".as_bytes(), 2).unwrap(),
            "\u{1f600}"
        );
        let error = read_text_up_to("\u{1f600}".as_bytes(), 1).unwrap_err();
        assert_eq!(error.kind(), ErrorKind::InvalidData);
    }

    #[test]
    fn an_endless_input_is_not_read_beyond_the_limit() {
        let mut zeros = std::io::repeat(0).take(1 << 40);
        let error = read_text_up_to(&mut zeros, 1000).unwrap_err();
        assert_eq!(error.kind(), ErrorKind::InvalidData);
        assert_eq!(zeros.limit(), (1 << 40) - 1001);
    }

    /// The limit of the tools is the longest array of the Java runtime, not
    /// a smaller round number (sixth review of unit A, finding 3).
    #[test]
    fn the_limit_is_the_longest_java_array() {
        assert_eq!(MAX_CODE_UNITS, i32::MAX as u64 - 8);
        // One code unit more than 16 MiB
        let lines = std::io::repeat(b'\n').take((16 << 20) + 1);
        assert_eq!(read_text(lines).unwrap().len(), (16 << 20) + 1);
    }

    #[test]
    fn text_that_is_not_utf8_is_an_error() {
        let error = read_text_up_to(&[0xff_u8][..], 10).unwrap_err();
        assert_eq!(error.kind(), ErrorKind::InvalidData);
    }
}
