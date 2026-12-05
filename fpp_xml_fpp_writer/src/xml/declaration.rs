//! The XML declaration (`XMLScanner.scanXMLDeclOrTextDecl`) and the change of
//! encoding that it asks for.

use super::charsets::MISSING;
use super::decode::Encoding;
use super::reader::{ReadError, Result};
use super::scanner::{Reader, is_space};

/// The number of characters of a version that Xerces reads when it looks for
/// the version of the document.
const DETECTED_VERSION_LENGTH: usize = 3;

/// The pseudo attribute that the XML declaration expects next.
#[derive(Clone, Copy)]
enum DeclState {
    Version,
    Encoding,
    Standalone,
    Done,
}

impl Reader<'_> {
    /// Scan the XML declaration, if the document starts with one.
    pub(super) fn xml_declaration(&mut self) -> Result<()> {
        if !self.skip_string("<?xml")? {
            return Ok(());
        }
        self.top_level = false;
        self.detecting_version = true;
        if !self.peek()?.is_some_and(is_space) {
            self.detecting_version = false;
            // Xerces scans the text again as a processing instruction and
            // keeps the column it has reached
            self.pos = 0;
            return Ok(());
        }
        let mut state = DeclState::Version;
        let mut saw_space = self.skip_spaces()?;
        let mut encoding = None;
        let mut seen_any = false;
        while self.peek_inside()? != '?' {
            seen_any = true;
            let (name, value) = self.pseudo_attribute()?;
            self.detecting_version = false;
            match (state, name.as_str()) {
                (DeclState::Version, "version") => {
                    if !saw_space {
                        return self.error("White space is required before the version pseudo attribute in the XML declaration.");
                    }
                    self.xml11 = value == "1.1";
                    if value != "1.0" && !self.xml11 {
                        return self.error(format!(
                            "XML version \"{value}\" is not supported, only XML 1.0 is supported."
                        ));
                    }
                    state = DeclState::Encoding;
                }
                (DeclState::Version, _) => {
                    return self.error("The version is required in the XML declaration.");
                }
                (DeclState::Encoding, "encoding") => {
                    if !saw_space {
                        return self.error("White space is required before the encoding pseudo attribute in the XML declaration.");
                    }
                    encoding = Some(value);
                    state = DeclState::Standalone;
                }
                (DeclState::Encoding | DeclState::Standalone, "standalone") => {
                    if !saw_space {
                        return self.error("White space is required before the encoding pseudo attribute in the XML declaration.");
                    }
                    if value != "yes" && value != "no" {
                        return self.error(format!("The standalone document declaration value must be \"yes\" or \"no\", not \"{value}\"."));
                    }
                    state = DeclState::Done;
                }
                (DeclState::Encoding, _) => {
                    return self
                        .error("The encoding declaration is required in the text declaration.");
                }
                (DeclState::Standalone, _) => {
                    return self.error("The standalone name in XML declaration may be misspelled.");
                }
                (DeclState::Done, _) => {
                    return self.error("No more pseudo attributes are allowed.");
                }
            }
            saw_space = self.skip_spaces()?;
        }
        self.detecting_version = false;
        if !seen_any {
            return self.error("The version is required in the XML declaration.");
        }
        if !self.skip_char('?')? || !self.skip_char('>')? {
            return self.error("The XML declaration must end with \"?>\".");
        }
        match encoding {
            Some(name) => self.set_encoding(&name),
            None => Ok(()),
        }
    }

    /// Scan `name = "value"` in the XML declaration.
    pub(super) fn pseudo_attribute(&mut self) -> Result<(String, String)> {
        let mut name = "";
        if self.detecting_version && self.skip_string("version")? {
            name = "version";
        }
        for known in ["version", "encoding", "standalone"] {
            if name.is_empty() && self.peek()? == known.chars().next() && self.skip_string(known)? {
                name = known;
            }
        }
        if name.is_empty() {
            return self.error("A pseudo attribute name is expected.");
        }
        let name = name.to_string();
        self.skip_spaces()?;
        if !self.skip_char('=')? {
            return self.error(format!(
                "The ' = ' character must follow \"{name}\" in the XML declaration."
            ));
        }
        self.skip_spaces()?;
        let quote = self.peek_inside()?;
        if quote != '\'' && quote != '"' {
            if self.detecting_version {
                // Xerces scans the start of the declaration again, in the
                // canonical form `<?xml version=`
                self.column = 15;
            }
            return self.error(format!(
                "The value following \"{name}\" in the XML declaration must be a quoted string."
            ));
        }
        self.bump()?;
        let mut value = String::new();
        loop {
            if self.detecting_version {
                let length = value.chars().count();
                self.xml11 = length == DETECTED_VERSION_LENGTH && value == "1.1";
                self.detecting_version = length <= DETECTED_VERSION_LENGTH;
            }
            let c = self.peek_inside()?;
            if c == quote {
                self.bump()?;
                if self.detecting_version {
                    self.decoder_error()?;
                }
                return Ok((name, value));
            }
            if !self.is_literal(c) {
                return self.invalid_character(c, "the XML declaration");
            }
            value.extend(self.bump()?);
        }
    }

    /// Switch to the encoding named in the XML declaration for the rest of
    /// the document.
    pub(super) fn set_encoding(&mut self, name: &str) -> Result<()> {
        let valid_name = name.chars().next().is_some_and(|c| c.is_ascii_alphabetic())
            && name
                .chars()
                .all(|c| c.is_ascii_alphanumeric() || matches!(c, '.' | '_' | '-'));
        if !valid_name {
            return self.error(format!("Invalid encoding name \"{name}\"."));
        }
        let upper = name.to_ascii_uppercase();
        let is_ucs = matches!(upper.as_str(), "ISO-10646-UCS-2" | "ISO-10646-UCS-4");
        let encoding = match self.encoding {
            // Xerces keeps its reader for the name it detected
            Encoding::Utf16 { big_endian } => match upper.as_str() {
                "UTF-16" => return Ok(()),
                "UTF-16BE" if big_endian && name == upper => return Ok(()),
                "UTF-16LE" if !big_endian && name == upper => return Ok(()),
                "ISO-10646-UCS-2" => Some(Encoding::Ucs2 { big_endian }),
                "ISO-10646-UCS-4" => Some(Encoding::Ucs4 { big_endian }),
                _ => Encoding::from_name(name),
            },
            Encoding::Ucs4 { .. } if name == "ISO-10646-UCS-4" => return Ok(()),
            _ if is_ucs => {
                return self.error(format!(
                    "Given byte order for encoding \"{name}\" is not supported."
                ));
            }
            _ => Encoding::from_name(name),
        };
        let Some(encoding) = encoding else {
            // the Java runtime reports the name that Xerces asks it for
            let name = MISSING
                .iter()
                .find(|(mapped, _)| *mapped == upper)
                .map_or(name, |(_, java)| java);
            return Err(ReadError::UnsupportedEncoding(name.to_string()));
        };
        let consumed = &self.input.chars[..self.pos];
        self.offset += match self.encoding {
            Encoding::Utf16 { .. } => 2 * consumed.iter().map(|c| c.len_utf16()).sum::<usize>(),
            Encoding::Ucs4 { .. } => 4 * consumed.iter().map(|c| c.len_utf16()).sum::<usize>(),
            Encoding::SingleByte(_) => consumed.len(),
            _ => consumed.iter().map(|c| c.len_utf8()).sum::<usize>(),
        };
        let mut rest = &self.bytes[self.offset..];
        let mut encoding = encoding;
        if matches!(encoding, Encoding::Utf16Lossy { .. }) && !upper.ends_with('E') {
            // The Java runtime looks for a byte order mark
            if let (Encoding::Utf16 { big_endian }, 2) = Encoding::detect(rest) {
                encoding = Encoding::Utf16Lossy { big_endian };
                rest = &rest[2..];
            }
        }
        self.pos = 0;
        self.encoding = encoding;
        self.input = encoding.decode(rest, 0);
        Ok(())
    }
}
