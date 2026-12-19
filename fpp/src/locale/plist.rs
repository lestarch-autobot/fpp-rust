//! The preferred languages of the user in a preferences file of macOS (a
//! property list, binary or XML): the value of the key `AppleLanguages` of
//! its top dictionary. Nothing else of the file is read, and nothing is
//! built from it: the cost is that of the keys of one dictionary, and no
//! text of the file makes the reader recurse or allocate more than one
//! short string.
//!
//! # The XML that is read
//!
//! The XML form is scanned, not parsed: it is read as far as the system
//! writes it (`plutil -convert xml1`; the daemon of the preferences
//! writes the binary form), and a file of anything else is either not
//! readable, so that the caller asks `/usr/bin/defaults` (right, at the
//! cost of a process), or read as said here. Exactly:
//!
//! - The file is UTF-8 (a byte order mark may start it). UTF-16: not
//!   readable.
//! - What is before the first `<plist` is skipped, and so is each comment
//!   `<!-- -->`. A tag is what is between `<` and the next `>`, without
//!   the white space around it: a processing instruction is a tag that
//!   means nothing.
//! - The first tag after `<plist ...>` must be `dict`; in it the key is
//!   looked for among the tags `key` that are in no inner `dict` or
//!   `array`. Its text must be `AppleLanguages` exactly: with white space
//!   around it, a character reference or a CDATA section it is another
//!   key. The first such key counts. No such key before the end of the
//!   dictionary: the file has no setting. The closing tags are counted,
//!   not matched with the opening ones.
//! - The value: `<array>` then `</array>`, or `<array/>`: no language.
//!   `<array>` then `<string>`, text, `</string>`: the text is the
//!   language as it stands, white space included, and may be empty. Any
//!   other tag after `<array>` (`<string/>` too): not readable. A value
//!   that is no array: no language.
//! - Not readable as well: a tag with attributes or in capital letters
//!   where `dict`, `array` or `string` must be; a language with `&` (any
//!   reference), with a tag or a CDATA section in it, or of more than 255
//!   bytes.
//!
//! Declared, not compared with the Java runtime (no system writes them):
//! an empty language or one with white space around it (taken as it is,
//! which is no language of another case: the root rules) and, in the
//! binary form, a language with a NUL character (taken as it is). The
//! files of `tests/plist` hold each of these with what is read of it.
//!
//! Provenance: written from the description that Apple publishes of the
//! formats (the manual page plist(5) and the DTD `PropertyList-1.0.dtd`
//! for XML; the comment on the binary format in `CFBinaryPList.c` of the
//! open-source CoreFoundation: header `bplist00`, objects with a marker
//! byte, a table of offsets, a trailer of 32 bytes).

/// What a preferences file says of the preferred languages.
#[derive(Debug, PartialEq, Eq, Clone)]
pub enum Preferred {
    /// The first of the list
    Language(String),
    /// The list is empty
    None,
    /// The setting is no list (a text): what the system makes of it is not
    /// in the file. Measured on macOS 26.6.2: it has no such setting then,
    /// for the runtime and for the utility `defaults`
    NoList,
}

/// The key of the setting.
const KEY: &str = "AppleLanguages";

/// What the preferences file `bytes` says of the preferred languages:
/// `Some(None)` if it has no such setting, `None` if it cannot be read
/// (it is no property list, or the setting is a list of what is no text).
pub fn preferred(bytes: &[u8]) -> Option<Option<Preferred>> {
    match bytes.strip_prefix(b"bplist00") {
        Some(_) => Binary::new(bytes)?.preferred(),
        None => xml(std::str::from_utf8(bytes).ok()?),
    }
}

/// A binary property list.
struct Binary<'a> {
    bytes: &'a [u8],
    /// The size of an offset in the table
    offset_size: usize,
    /// The size of a reference to an object
    reference_size: usize,
    /// The number of objects
    count: usize,
    /// The top object
    top: usize,
    /// Where the table of offsets is
    table: usize,
}

/// The kinds of objects, the upper half of the marker byte.
const INTEGER: u8 = 1;
const ASCII: u8 = 5;
const UTF16: u8 = 6;
const ARRAY: u8 = 10;
const DICTIONARY: u8 = 13;

impl<'a> Binary<'a> {
    fn new(bytes: &'a [u8]) -> Option<Self> {
        let trailer = bytes.get(bytes.len().checked_sub(32)?..)?;
        let number = |at: usize| integer(trailer.get(at..at + 8)?);
        let binary = Binary {
            bytes,
            offset_size: trailer[6].into(),
            reference_size: trailer[7].into(),
            count: number(8)?,
            top: number(16)?,
            table: number(24)?,
        };
        let sizes = 1..=8;
        let valid = sizes.contains(&binary.offset_size) && sizes.contains(&binary.reference_size);
        valid.then_some(binary)
    }

    /// Where the object `index` is.
    fn object(&self, index: usize) -> Option<usize> {
        if index >= self.count {
            return None;
        }
        let at = self
            .table
            .checked_add(index.checked_mul(self.offset_size)?)?;
        let offset = integer(self.bytes.get(at..at.checked_add(self.offset_size)?)?)?;
        (offset < self.table).then_some(offset)
    }

    /// The kind of the object at `at`, its length and where its content is.
    fn head(&self, at: usize) -> Option<(u8, usize, usize)> {
        let marker = *self.bytes.get(at)?;
        let (kind, length) = (marker >> 4, usize::from(marker & 15));
        if length < 15 {
            return Some((kind, length, at + 1));
        }
        // the length is an integer object that follows
        let marker = *self.bytes.get(at + 1)?;
        let size = 1usize << (marker & 15).min(4);
        if marker >> 4 != INTEGER || size > 8 {
            return None;
        }
        let length = integer(self.bytes.get(at + 2..at + 2 + size)?)?;
        Some((kind, length, at + 2 + size))
    }

    /// The object that the reference `index` of those at `at` names.
    fn reference(&self, at: usize, index: usize) -> Option<usize> {
        let at = at.checked_add(index.checked_mul(self.reference_size)?)?;
        self.object(integer(
            self.bytes.get(at..at.checked_add(self.reference_size)?)?,
        )?)
    }

    /// The text at `at`, if it is one of no more than `limit` characters.
    fn text(&self, at: usize, limit: usize) -> Option<String> {
        let (kind, length, at) = self.head(at)?;
        if length > limit {
            return None;
        }
        match kind {
            ASCII => {
                let text = self.bytes.get(at..at.checked_add(length)?)?;
                text.is_ascii()
                    .then(|| String::from_utf8_lossy(text).into_owned())
            }
            UTF16 => {
                let text = self
                    .bytes
                    .get(at..at.checked_add(length.checked_mul(2)?)?)?;
                let units = text
                    .chunks(2)
                    .map(|unit| u16::from_be_bytes([unit[0], unit[1]]));
                String::from_utf16(&units.collect::<Vec<_>>()).ok()
            }
            _ => None,
        }
    }

    fn preferred(&self) -> Option<Option<Preferred>> {
        let (kind, length, keys) = self.head(self.object(self.top)?)?;
        if kind != DICTIONARY {
            return None;
        }
        // the references to the keys, then those to the values
        let values = keys.checked_add(length.checked_mul(self.reference_size)?)?;
        if values.checked_add(length.checked_mul(self.reference_size)?)? > self.bytes.len() {
            return None;
        }
        for index in 0..length {
            let key = self.reference(keys, index)?;
            if self.text(key, KEY.len()).as_deref() != Some(KEY) {
                continue;
            }
            let (kind, length, first) = self.head(self.reference(values, index)?)?;
            return Some(Some(match (kind, length) {
                (ARRAY, 0) => Preferred::None,
                (ARRAY, _) => Preferred::Language(self.text(self.reference(first, 0)?, LIMIT)?),
                _ => Preferred::NoList,
            }));
        }
        Some(None)
    }
}

/// The longest name of a language that is read.
const LIMIT: usize = 255;

/// The big-endian integer of the up to eight `bytes`, if it is an offset.
fn integer(bytes: &[u8]) -> Option<usize> {
    let value = bytes
        .iter()
        .fold(0u64, |value, byte| value << 8 | u64::from(*byte));
    (bytes.len() <= 8)
        .then_some(value)
        .and_then(|value| value.try_into().ok())
}

/// [`preferred`] of a property list in XML.
fn xml(text: &str) -> Option<Option<Preferred>> {
    let mut rest = text.split_once("<plist")?.1.split_once('>')?.1;
    // the next tag (`dict`, `/dict`, `true/`) and the text before it
    let mut next = || loop {
        let (before, after) = rest.split_once('<')?;
        if let Some(after) = after.strip_prefix("!--") {
            rest = after.split_once("-->")?.1;
            continue;
        }
        let (tag, after) = after.split_once('>')?;
        rest = after;
        return Some((before, tag.trim()));
    };
    if next()?.1 != "dict" {
        return None;
    }
    let mut depth = 0usize;
    loop {
        let (_, tag) = next()?;
        match tag {
            "dict" | "array" => depth += 1,
            "/dict" | "/array" if depth > 0 => depth -= 1,
            "/dict" => return Some(None),
            "key" if depth == 0 && next()? == (KEY, "/key") => break,
            _ => {}
        }
    }
    Some(Some(match next()?.1 {
        "array/" => Preferred::None,
        "array" => match next()?.1 {
            "/array" => Preferred::None,
            "string" => match next()? {
                (name, "/string") if name.len() <= LIMIT && !name.contains('&') => {
                    Preferred::Language(name.to_string())
                }
                _ => return None,
            },
            _ => return None,
        },
        _ => Preferred::NoList,
    }))
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A binary property list of a dictionary: each value is a list of
    /// texts, or a text (`Err`).
    pub fn binary(settings: &[(&str, Result<&[&str], &str>)]) -> Vec<u8> {
        fn text(text: &str) -> Vec<u8> {
            let (kind, units): (u8, Vec<u8>) = match text.is_ascii() {
                true => (ASCII, text.bytes().collect()),
                false => (
                    UTF16,
                    text.encode_utf16().flat_map(u16::to_be_bytes).collect(),
                ),
            };
            let length = units.len() / if kind == UTF16 { 2 } else { 1 };
            let mut object = head(kind, length);
            object.extend(units);
            object
        }
        fn head(kind: u8, length: usize) -> Vec<u8> {
            match length {
                0..15 => vec![kind << 4 | length as u8],
                _ => vec![
                    kind << 4 | 15,
                    INTEGER << 4 | 1,
                    (length >> 8) as u8,
                    length as u8,
                ],
            }
        }
        // object 0 is the dictionary; then the keys, then the values
        let mut objects = vec![head(DICTIONARY, settings.len())];
        let mut later = Vec::new();
        for (key, _) in settings {
            objects.push(text(key));
        }
        let mut number = 1 + 2 * settings.len();
        for (_, value) in settings {
            match value {
                Err(value) => objects.push(text(value)),
                Ok(list) => {
                    let mut array = head(ARRAY, list.len());
                    for item in *list {
                        array.push(number as u8);
                        later.push(text(item));
                        number += 1;
                    }
                    objects.push(array);
                }
            }
        }
        let count = settings.len() as u8;
        objects[0].extend((1..=count).chain(count + 1..=2 * count));
        objects.extend(later);
        let mut bytes = b"bplist00".to_vec();
        let mut offsets = Vec::new();
        for object in &objects {
            offsets.extend((bytes.len() as u16).to_be_bytes());
            bytes.extend(object);
        }
        let table = bytes.len() as u64;
        bytes.extend(offsets);
        bytes.extend([0, 0, 0, 0, 0, 0, 2, 1]);
        bytes.extend((objects.len() as u64).to_be_bytes());
        bytes.extend(0u64.to_be_bytes());
        bytes.extend(table.to_be_bytes());
        bytes
    }

    fn language(name: &str) -> Option<Option<Preferred>> {
        Some(Some(Preferred::Language(name.to_string())))
    }

    #[test]
    fn a_binary_file_has_the_first_language_of_the_list() {
        let other: Result<&[&str], _> = Ok(&["a", "b"]);
        let of = |value| {
            preferred(&binary(&[
                ("AppleLocale", Err("en_US")),
                ("Other", other),
                value,
            ]))
        };
        assert_eq!(of((KEY, Ok(&["tr-TR", "en"]))), language("tr-TR"));
        assert_eq!(of((KEY, Ok(&["az"]))), language("az"));
        assert_eq!(of((KEY, Ok(&["türkçe"]))), language("türkçe"));
        assert_eq!(of((KEY, Ok(&[]))), Some(Some(Preferred::None)));
        assert_eq!(of((KEY, Err("tr-TR"))), Some(Some(Preferred::NoList)));
        assert_eq!(of(("AppleLanguage", Ok(&["tr"]))), Some(None));
        assert_eq!(of(("AppleLanguagesToo", Ok(&["tr"]))), Some(None));
        // a dictionary of many settings, and a long name
        let many: Vec<String> = (0..40).map(|n| format!("Setting{n}")).collect();
        type Setting<'a> = (&'a str, Result<&'a [&'a str], &'a str>);
        let mut settings: Vec<Setting> = many.iter().map(|key| (key.as_str(), Err("x"))).collect();
        let long = "x".repeat(200);
        let list = [long.as_str()];
        settings.push((KEY, Ok(&list)));
        assert_eq!(preferred(&binary(&settings)), language(&long));
        // a list of a list
        let mut nested = binary(&[(KEY, Ok(&["tr"]))]);
        let item = nested
            .iter()
            .rposition(|byte| *byte == ASCII << 4 | 2)
            .unwrap();
        nested[item] = ARRAY << 4;
        assert_eq!(preferred(&nested), None);
        assert_eq!(preferred(b"bplist00"), None);
        assert_eq!(preferred(b""), None);
        assert_eq!(
            preferred(b"bplist01 and what follows of thirty-two bytes"),
            None
        );
    }

    #[test]
    fn an_xml_file_has_the_first_language_of_the_list() {
        let of = |settings: &str| {
            preferred(
                format!(
                    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \
                     \"-//Apple//DTD PLIST 1.0//EN\" \
                     \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist \
                     version=\"1.0\">\n<!-- settings -->\n<dict>\n{settings}</dict>\n</plist>\n"
                )
                .as_bytes(),
            )
        };
        let before = "<key>A</key>\n<dict>\n<key>AppleLanguages</key>\n<array>\n<string>lt\
                      </string>\n</array>\n</dict>\n<key>B</key>\n<array>\n<dict/>\n<true/>\n\
                      </array>\n<key>AppleLocale</key>\n<string>en_US</string>\n";
        let list = "<key>AppleLanguages</key>\n<array>\n\t<string>tr-TR</string>\n\t<string>en\
                    </string>\n</array>\n";
        assert_eq!(of(list), language("tr-TR"));
        assert_eq!(of(&format!("{before}{list}")), language("tr-TR"));
        assert_eq!(of(before), Some(None));
        assert_eq!(of(""), Some(None));
        let none = Some(Some(Preferred::None));
        assert_eq!(of("<key>AppleLanguages</key>\n<array>\n</array>\n"), none);
        assert_eq!(of("<key>AppleLanguages</key>\n<array/>\n"), none);
        assert_eq!(
            of("<key>AppleLanguages</key>\n<string>tr-TR</string>\n"),
            Some(Some(Preferred::NoList))
        );
        // what is no text, and what ends early
        assert_eq!(
            of("<key>AppleLanguages</key><array><integer>1</integer></array>"),
            None
        );
        assert_eq!(
            of("<key>AppleLanguages</key><array><string>a&amp;b</string></array>"),
            None
        );
        assert_eq!(
            of("<key>AppleLanguages</key><array><string>tr<b/></string></array>"),
            None
        );
        assert_eq!(
            preferred(b"<plist><dict><key>AppleLanguages</key><array>"),
            None
        );
        assert_eq!(preferred(b"<plist><dict><key>A</key><!-- no end"), None);
        assert_eq!(preferred(b"<plist><array/></plist>"), None);
        assert_eq!(preferred(b"<plist"), None);
        assert_eq!(preferred(b"no list"), None);
        assert_eq!(preferred(b"\xff\xfe"), None);
    }

    /// Mutated files: the reader ends, without a panic, and reads no more
    /// than a file of that size has.
    #[test]
    fn a_malformed_file_is_read_in_bounds() {
        let list: &[&str] = &["tr-TR", "en", "türkçe"];
        let long = "y".repeat(40);
        let files = [
            binary(&[
                ("AppleLocale", Err("en_US")),
                (KEY, Ok(list)),
                ("Z", Err(&long)),
            ]),
            binary(&[(KEY, Err("tr"))]),
            b"<plist version=\"1.0\"><dict><key>A</key><array><dict><key>B</key><true/></dict>\
              </array><!-- c --><key>AppleLanguages</key><array><string>tr-TR</string></array>\
              </dict></plist>"
                .to_vec(),
        ];
        let mut state = 0x9E37_79B9_7F4A_7C15_u64;
        let mut random = |below: usize| {
            state ^= state << 13;
            state ^= state >> 7;
            state ^= state << 17;
            (state % below as u64) as usize
        };
        let start = std::time::Instant::now();
        let mut read = 0;
        for round in 0..300_000 {
            let mut file = files[round % files.len()].clone();
            for _ in 0..1 + random(4) {
                let at = random(file.len());
                match random(5) {
                    0 => file[at] = random(256) as u8,
                    1 => file[at] ^= 1 << random(8),
                    2 => file.truncate(at),
                    3 => file.insert(at, [0, 0xff, b'<', b'>', 0xdf, 0xaf][random(6)]),
                    _ => {
                        let from = random(file.len());
                        file[at] = file[from];
                    }
                }
                if file.is_empty() {
                    break;
                }
            }
            if let Some(Some(Preferred::Language(name))) = preferred(&file) {
                assert!(name.len() <= 4 * LIMIT);
                read += 1;
            }
        }
        // most mutations leave the setting readable
        assert!(read > 10_000, "{read}");
        assert!(start.elapsed().as_secs() < 60);
    }

    /// The files of a review (`tests/plist`): what is read of each is what
    /// `outcomes.txt` says, so that the XML that is read and the XML that
    /// is left to the utility stay as the module says.
    #[test]
    fn the_files_of_the_review_are_read_as_listed() {
        let directory = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/plist");
        let listed = std::fs::read_to_string(directory.join("outcomes.txt")).unwrap();
        let mut found = Vec::new();
        for entry in std::fs::read_dir(&directory).unwrap() {
            let name = entry.unwrap().file_name().into_string().unwrap();
            if name == "outcomes.txt" {
                continue;
            }
            let outcome = match preferred(&std::fs::read(directory.join(&name)).unwrap()) {
                None => "unreadable".to_string(),
                Some(None) => "no setting".to_string(),
                Some(Some(Preferred::None)) => "no language".to_string(),
                Some(Some(Preferred::NoList)) => "no list".to_string(),
                Some(Some(Preferred::Language(language))) => format!("language {language:?}"),
            };
            found.push(format!("{name}\t{outcome}\n"));
        }
        found.sort();
        if std::env::var_os("FPP_PRINT_OUTCOMES").is_some() {
            print!("{}", found.concat());
        }
        let listed: Vec<&str> = listed
            .lines()
            .filter(|line| !line.starts_with('#'))
            .collect();
        let found: Vec<&str> = found.iter().map(|line| line.trim_end()).collect();
        assert_eq!(found, listed);
    }
}
