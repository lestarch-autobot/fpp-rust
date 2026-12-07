//! The probes of `scripts/jdk-probe`, run on this crate in the place of the
//! Java runtime: each function here prints what the probe of the same name
//! prints. The tests compare them with recorded runs of the probes
//! (`tests/reader-probe`), and `scripts/check-jdk-probes.sh` with a Java
//! runtime, on many more cases.

use super::decode::Encoding;
use super::jvm_reader::{BufferedReader, ByteStream};
use super::native_charset::NativeCharset;
use super::readers::CharReader;
use std::cell::RefCell;
use std::fmt::Write;

/// The stream of `ReaderProbe.java`: it hands out its bytes in blocks of
/// the given sizes, and logs its calls.
struct Chunked {
    bytes: Vec<u8>,
    chunks: Vec<usize>,
    real: bool,
    at: usize,
    turn: usize,
    log: String,
}

impl ByteStream for Chunked {
    fn read(&mut self, buffer: &mut [u8]) -> Option<usize> {
        let rest = &self.bytes[self.at..];
        if rest.is_empty() {
            writeln!(self.log, "S {} -1", buffer.len()).unwrap();
            return None;
        }
        let chunk = self.chunks[self.turn % self.chunks.len()];
        self.turn += 1;
        let got = buffer.len().min(chunk).min(rest.len());
        buffer[..got].copy_from_slice(&rest[..got]);
        self.at += got;
        writeln!(self.log, "S {} {got}", buffer.len()).unwrap();
        Some(got)
    }

    fn is_available(&mut self) -> bool {
        self.log.push_str("A\n");
        self.real && self.at < self.bytes.len()
    }
}

fn bytes(hex: &str) -> Vec<u8> {
    (0..hex.len() / 2)
        .map(|at| u8::from_str_radix(&hex[2 * at..2 * at + 2], 16).unwrap())
        .collect()
}

/// The decoder of the character set that the Java runtime has under `name`,
/// its canonical name or an alias. A declaration of the name in a document
/// may get another (`Encoding::from_name`): Xerces reads UTF-16BE as the
/// UTF-16 of the runtime, which takes a byte order mark.
fn of_runtime(name: &str) -> Option<Encoding> {
    Encoding::of_charset(name).or_else(|| Encoding::from_name(name))
}

/// What `scripts/jdk-probe/DecodeProbe.java` prints for a case, a line
/// `charset hex-bytes`: the case and the code units that a reader of the
/// character set reads; `?` in their place for a character set that
/// fpp-from-xml does not have, `!` for one that a reader of Xerces reads.
pub fn decode(case: &str) -> String {
    let (name, hex) = case.split_once(' ').expect("a name and bytes");
    thread_local! {
        static LAST: RefCell<(String, Option<Encoding>)> = const { RefCell::new((String::new(), None)) };
    }
    let encoding = LAST.with_borrow_mut(|(last, encoding)| {
        if last != name {
            *last = name.to_string();
            *encoding = of_runtime(name);
        }
        *encoding
    });
    let Some(encoding) = encoding else {
        return format!("{case} ?\n");
    };
    let CharReader::Java(mut reader) = encoding.reader() else {
        return format!("{case} !\n");
    };
    let mut stream = Chunked {
        bytes: bytes(hex),
        chunks: vec![usize::MAX],
        real: false,
        at: 0,
        turn: 0,
        log: String::new(),
    };
    let mut answer = format!("{case} ");
    let mut units = [0; 256];
    while let Some(got) = reader.read(&mut stream, &mut units) {
        for unit in &units[..got] {
            write!(answer, "{unit:04X}").unwrap();
        }
    }
    answer + "\n"
}

fn lengths(list: &str) -> Vec<usize> {
    list.split(',')
        .map(|length| length.parse().unwrap())
        .collect()
}

/// What `scripts/jdk-probe/ReaderProbe.java` prints for a case, a line
/// `charset plain|buffered hex-bytes chunks zero|real reads`, if the readers
/// here are in the place of those of the runtime.
pub fn reader_trace(case: &str) -> String {
    let fields: Vec<&str> = case.split(' ').collect();
    let hex = if fields[2] == "-" { "" } else { fields[2] };
    let mut stream = Chunked {
        bytes: bytes(hex),
        chunks: lengths(fields[3]),
        real: fields[4] == "real",
        at: 0,
        turn: 0,
        log: String::new(),
    };
    let encoding = of_runtime(fields[0]).expect("a character set of the Java runtime");
    let CharReader::Java(mut plain) = encoding.reader() else {
        panic!("{} is not left to the Java runtime", fields[0]);
    };
    let mut buffered = None;
    if fields[1] == "buffered" {
        let CharReader::Java(reader) = encoding.reader() else {
            unreachable!()
        };
        buffered = Some(BufferedReader::new(reader));
    }
    let reads = lengths(fields[5]);
    let mut units = vec![0; 65536];
    let (mut turn, mut ends) = (0, 0);
    while ends < 2 {
        let asked = reads[turn % reads.len()];
        turn += 1;
        let got = match &mut buffered {
            Some(reader) => reader.read(&mut stream, &mut units[..asked]),
            None => plain.read(&mut stream, &mut units[..asked]),
        };
        let Some(got) = got else {
            ends += 1;
            writeln!(stream.log, "R {asked} -1 ").unwrap();
            continue;
        };
        write!(stream.log, "R {asked} {got} ").unwrap();
        if got > 16 {
            let hash = units[..got].iter().fold(0u32, |hash, &unit| {
                hash.wrapping_mul(31).wrapping_add(unit.into())
            });
            write!(stream.log, "#{hash:08X}").unwrap();
        } else {
            for unit in &units[..got] {
                write!(stream.log, "{unit:04X}").unwrap();
            }
        }
        stream.log.push('\n');
    }
    stream.log + ".\n"
}

/// What `scripts/jdk-probe/NativeProbe.java` prints for a case, a line
/// `charset first-code-point last-code-point` or `charset hex-bytes`: a hash
/// of the bytes of each character of the range, a file name (`-` if the
/// character set does not have it) and then written to a stream; or the
/// code units of the bytes, decoded as an argument of the process.
/// `FPP_PROBE_ROWS` prints the lines too, and `FPP_PROBE_INVERTED` leaves
/// out `native_deltas.txt` (`scripts/check-native-encodings.sh --update`).
pub fn native(case: &str) -> String {
    let fields: Vec<&str> = case.split(' ').collect();
    thread_local! {
        static LAST: RefCell<(String, Option<NativeCharset>)> = const { RefCell::new((String::new(), None)) };
    }
    LAST.with_borrow_mut(|(last, charset)| {
        if last != fields[0] {
            *last = fields[0].to_string();
            *charset = match std::env::var_os("FPP_PROBE_INVERTED") {
                Some(_) => NativeCharset::inverted(fields[0]),
                None => NativeCharset::of_name(fields[0]),
            };
        }
        match charset {
            Some(charset) => native_case(charset, case, &fields),
            None => format!("{case} ?\n"),
        }
    })
}

fn native_case(charset: &NativeCharset, case: &str, fields: &[&str]) -> String {
    let hex = |bytes: &[u8]| {
        bytes
            .iter()
            .map(|byte| format!("{byte:02X}"))
            .collect::<String>()
    };
    if let [_, text] = fields[..] {
        let units = charset
            .decode(&bytes(text))
            .encode_utf16()
            .collect::<Vec<u16>>();
        let units: String = units.iter().map(|unit| format!("{unit:04X}")).collect();
        return format!("{case} {units}\n");
    }
    let point = |text| u32::from_str_radix(text, 16).expect("a code point");
    let mut hash = 0u32;
    let rows = std::env::var_os("FPP_PROBE_ROWS").is_some();
    let mut answer = String::new();
    for character in (point(fields[1])..=point(fields[2])).filter_map(char::from_u32) {
        let text = character.to_string();
        let name = charset
            .encode(&text)
            .map_or("-".to_string(), |bytes| hex(&bytes));
        let line = format!(
            "{:X} {name} {}",
            character as u32,
            hex(&charset.encode_lossy(&text))
        );
        if rows {
            writeln!(answer, "{line}").unwrap();
        }
        for byte in line.bytes() {
            hash = hash.wrapping_mul(31).wrapping_add(byte.into());
        }
    }
    writeln!(answer, "{case} {hash:08X}").unwrap();
    answer
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The readers do what those of a Java runtime did on the recorded
    /// cases: the same reads of the stream, and the same characters read by
    /// read.
    #[test]
    fn readers_replay_the_recorded_runs_of_the_runtime() {
        let cases = include_str!("../tests/reader-probe/cases.txt");
        let recorded = include_str!("../tests/reader-probe/trace.txt");
        let mut recorded = recorded.split_inclusive(".\n");
        let mut failures = Vec::new();
        for case in cases.lines() {
            let expected = recorded.next().expect("a trace for every case");
            let actual = reader_trace(case);
            if actual != expected {
                failures.push(format!("{case}\n--- runtime\n{expected}--- here\n{actual}"));
            }
        }
        assert!(recorded.next().is_none());
        let shown: Vec<&str> = failures.iter().take(3).map(String::as_str).collect();
        assert!(
            failures.is_empty(),
            "{} cases differ:\n{}",
            failures.len(),
            shown.join("\n")
        );
    }
}
