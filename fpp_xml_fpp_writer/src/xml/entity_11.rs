//! The methods of the scanner for a document of XML 1.1: a port of
//! `XML11EntityScanner` of Xerces. They differ from those of XML 1.0 in the
//! line ends (NEL and LINE SEPARATOR), in the characters of names, which
//! may be surrogate pairs, and in details of how they use the buffer.

use super::chars;
use super::entity::{LINE_SEPARATOR, NEL, NEWLINE, RETURN, Scan, Scanner, text};

/// Whether `c` ends a line of a document of XML 1.1.
fn is_line_end(c: u16) -> bool {
    matches!(c, NEWLINE | RETURN | NEL | LINE_SEPARATOR)
}

impl Scanner<'_> {
    pub(super) fn peek_char_11(&mut self) -> Scan<u16> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let c = self.at(self.position);
        Ok(if is_line_end(c) { NEWLINE } else { c })
    }

    pub(super) fn scan_char_11(&mut self) -> Scan<u16> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut c = self.at(self.position);
        self.position += 1;
        if is_line_end(c) {
            self.next_line();
            if self.position == self.count {
                self.ch[0] = c;
                self.load(1, true)?;
            }
            if c == RETURN && self.position < self.count {
                let next = self.ch[self.position];
                if next == NEWLINE || next == NEL {
                    self.position += 1;
                }
            }
            c = NEWLINE;
        }
        self.column += 1;
        Ok(c)
    }

    /// Advance over the first code unit of a name, or over its first two
    /// if they are a surrogate pair. Returns the new start of the name in
    /// the buffer, or the result of `scanName` if that is decided.
    fn name_start_11(&mut self) -> Scan<std::result::Result<usize, Option<String>>> {
        let mut offset = self.position;
        let c = self.at(offset);
        if chars::is_name_start_unit(c, true) {
            self.position += 1;
            if self.position == self.count {
                self.ch[0] = c;
                offset = 0;
                if self.load(1, false)? {
                    self.column += 1;
                    return Ok(Err(Some(text(&self.ch[..1]))));
                }
            }
        } else if chars::is_name_high_surrogate_11(c) {
            self.position += 1;
            if self.position == self.count {
                self.ch[0] = c;
                offset = 0;
                if self.load(1, false)? {
                    self.position -= 1;
                    return Ok(Err(None));
                }
            }
            let low = self.at(self.position);
            if !chars::is_low_surrogate(low) || !supplemental_is(c, low, chars::is_name_start) {
                self.position -= 1;
                return Ok(Err(None));
            }
            self.position += 1;
            if self.position == self.count {
                self.ch[0] = c;
                self.ch[1] = low;
                offset = 0;
                if self.load(2, false)? {
                    self.column += 2;
                    return Ok(Err(Some(text(&self.ch[..2]))));
                }
            }
        } else {
            return Ok(Err(None));
        }
        Ok(Ok(offset))
    }

    pub(super) fn scan_name_11(&mut self) -> Scan<Option<String>> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut offset = match self.name_start_11()? {
            Ok(offset) => offset,
            Err(name) => return Ok(name),
        };
        loop {
            let c = self.at(self.position);
            if chars::is_name_unit(c, true) {
                let length = self.check_before_load(offset)?;
                if length > 0 {
                    offset = 0;
                    if self.load(length, false)? {
                        break;
                    }
                }
            } else if chars::is_name_high_surrogate_11(c) {
                let length = self.check_before_load(offset)?;
                if length > 0 {
                    offset = 0;
                    if self.load(length, false)? {
                        self.position -= 1;
                        break;
                    }
                }
                let low = self.at(self.position);
                if !chars::is_low_surrogate(low) || !supplemental_is(c, low, chars::is_name) {
                    self.position -= 1;
                    break;
                }
                let length = self.check_before_load(offset)?;
                if length > 0 {
                    offset = 0;
                    if self.load(length, false)? {
                        break;
                    }
                }
            } else {
                break;
            }
        }
        self.finish_name(offset)
    }

    pub(super) fn scan_content_11(&mut self) -> Scan<Option<u16>> {
        self.load_for_run()?;
        // the places are never cleared: the reader only asks whether one exists
        if self.normalize_newlines(true, true, None)? {
            return Ok(None);
        }
        while self.position < self.count {
            let c = self.ch[self.position];
            if !chars::is_content_11(c) || c == NEL || c == LINE_SEPARATOR {
                break;
            }
            self.position += 1;
        }
        self.finish_run();
        if self.position == self.count {
            return Ok(None);
        }
        let c = self.ch[self.position];
        Ok(Some(if matches!(c, RETURN | NEL | LINE_SEPARATOR) {
            NEWLINE
        } else {
            c
        }))
    }

    pub(super) fn scan_literal_11(&mut self, quote: u16) -> Scan<Option<u16>> {
        self.load_for_run()?;
        // the places are never cleared: the reader only asks whether one exists
        if self.normalize_newlines(true, true, None)? {
            return Ok(None);
        }
        while self.position < self.count {
            let c = self.ch[self.position];
            if c == quote
                || c == u16::from(b'%')
                || !chars::is_content_11(c)
                || c == NEL
                || c == LINE_SEPARATOR
            {
                break;
            }
            self.position += 1;
        }
        self.finish_run();
        Ok((self.position != self.count).then(|| self.ch[self.position]))
    }

    pub(super) fn scan_data_11(&mut self, delimiter: &[u16], buffer: &mut Vec<u16>) -> Scan<bool> {
        loop {
            // one code unit more than the scanner of XML 1.0 asks for
            self.load_for_data(delimiter.len() + 1, buffer)?;
            if self.normalize_newlines(true, false, Some(buffer))? {
                return Ok(true);
            }
            let mut done = false;
            'scan: while self.position < self.count {
                let c = self.ch[self.position];
                self.position += 1;
                if c == delimiter[0] {
                    let start = self.position - 1;
                    for (i, &expected) in delimiter.iter().enumerate().skip(1) {
                        if self.position == self.count {
                            self.position -= i;
                            break 'scan;
                        }
                        self.position += 1;
                        if self.ch[self.position - 1] != expected {
                            // not back to the code unit after the first one
                            self.position -= 1;
                            break;
                        }
                    }
                    if self.position == start + delimiter.len() {
                        done = true;
                        break;
                    }
                } else if is_line_end(c) {
                    self.position -= 1;
                    break;
                } else if !chars::is_valid_literal_11(c) {
                    self.position -= 1;
                    self.finish_data(buffer, 0);
                    return Ok(true);
                }
            }
            self.finish_data(buffer, if done { delimiter.len() } else { 0 });
            if done {
                return Ok(false);
            }
        }
    }

    pub(super) fn skip_spaces_11(&mut self) -> Scan<bool> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut c = self.at(self.position);
        if !chars::is_space_11(c) {
            return Ok(false);
        }
        while chars::is_space_11(c) {
            if is_line_end(c) {
                self.next_line();
                if self.position + 1 == self.count {
                    self.ch[0] = c;
                    self.load(1, true)?;
                    self.position = 0;
                }
                if c == RETURN && matches!(self.at(self.position + 1), NEWLINE | NEL) {
                    self.position += 1;
                }
            } else {
                self.column += 1;
            }
            self.position += 1;
            if self.position == self.count {
                self.load(0, true)?;
            }
            c = self.at(self.position);
        }
        Ok(true)
    }

    pub(super) fn skip_string_11(&mut self, expected: &str) -> Scan<bool> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let length = expected.encode_utf16().count();
        for (i, unit) in expected.encode_utf16().enumerate() {
            let c = self.at(self.position);
            self.position += 1;
            if c != unit {
                self.position -= i + 1;
                return Ok(false);
            }
            if i + 1 < length && self.position == self.count {
                self.ch.copy_within(self.count - i - 1..self.count, 0);
                if self.load(i + 1, false)? {
                    self.position -= i + 1;
                    return Ok(false);
                }
            }
        }
        self.column += i32::try_from(length).unwrap_or(0);
        Ok(true)
    }
}

/// Whether the character of the surrogate pair is in a class of names of
/// XML 1.1.
fn supplemental_is(high: u16, low: u16, class: fn(char, bool) -> bool) -> bool {
    char::from_u32(chars::supplemental(high, low)).is_some_and(|c| class(c, true))
}
