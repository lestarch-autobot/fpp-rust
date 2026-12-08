// This file is derived from Apache Xerces-J as distributed with the JDK
// (package com.sun.org.apache.xerces.internal of the module java.xml).
//
// Copyright (c) The Apache Software Foundation.
// Copyright (c) Oracle and/or its affiliates. All rights reserved.
//
// Licensed to the Apache Software Foundation (ASF) under one or more
// contributor license agreements. See the NOTICE file distributed with this
// work for additional information regarding copyright ownership. The ASF
// licenses this file to You under the Apache License, Version 2.0 (the
// "License"); you may not use this file except in compliance with the
// License. You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
// WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
// License for the specific language governing permissions and limitations
// under the License.
//
// Modifications: ported from Java to Rust by the fpp-rust contributors.

//! The character classes of XML names, as Xerces defines them.
//!
//! The tables are those of `XMLChar` (XML 1.0, second edition) and
//! `XML11Char` (XML 1.1) of the JDK, listed as inclusive ranges in order.

mod names;
use names::{NAME, NAME_11, NAME_START, NAME_START_11};

/// Whether `c` is in one of the sorted, disjoint `ranges`.
fn contains(ranges: &[(u32, u32)], c: char) -> bool {
    let c = u32::from(c);
    ranges
        .binary_search_by(|&(first, last)| {
            if last < c {
                std::cmp::Ordering::Less
            } else if first > c {
                std::cmp::Ordering::Greater
            } else {
                std::cmp::Ordering::Equal
            }
        })
        .is_ok()
}

/// Whether `c` may start a name; `xml11` selects the rules of XML 1.1.
pub fn is_name_start(c: char, xml11: bool) -> bool {
    if c.is_ascii() {
        return c == ':' || c == '_' || c.is_ascii_alphabetic();
    }
    contains(if xml11 { NAME_START_11 } else { NAME_START }, c)
}

/// Whether `c` may continue a name; `xml11` selects the rules of XML 1.1.
pub fn is_name(c: char, xml11: bool) -> bool {
    if c.is_ascii() {
        return matches!(c, ':' | '_' | '-' | '.') || c.is_ascii_alphanumeric();
    }
    contains(if xml11 { NAME_11 } else { NAME }, c)
}

/// Whether `c` is a character of XML 1.0 (`!XMLChar.isInvalid`).
pub fn is_valid(c: u16) -> bool {
    matches!(c, 0x9 | 0xA | 0xD | 0x20..=0xD7FF | 0xE000..=0xFFFD)
}

/// Whether `c` is white space of XML 1.0 (`XMLChar.isSpace`).
pub fn is_space(c: u16) -> bool {
    matches!(c, 0x20 | 0x9 | 0xA | 0xD)
}

/// Whether `c` is character data of XML 1.0 that the scanner passes on
/// without a look (`XMLChar.isContent`): not a line end, `<`, `&` or `]`.
pub fn is_content(c: u16) -> bool {
    is_valid(c) && !matches!(c, 0xA | 0xD | 0x26 | 0x3C | 0x5D)
}

/// Whether `c` starts a name (`XMLChar.isNameStart`, `XML11Char.isXML11NameStart`).
pub fn is_name_start_unit(c: u16, xml11: bool) -> bool {
    char::from_u32(u32::from(c)).is_some_and(|c| is_name_start(c, xml11))
}

/// Whether `c` continues a name (`XMLChar.isName`, `XML11Char.isXML11Name`).
pub fn is_name_unit(c: u16, xml11: bool) -> bool {
    char::from_u32(u32::from(c)).is_some_and(|c| is_name(c, xml11))
}

/// Whether `c` is a control character of XML 1.1, which a document may only
/// hold as a character reference.
fn is_control_11(c: u16) -> bool {
    matches!(c, 0x1..=0x8 | 0xB | 0xC | 0xE..=0x1F | 0x7F..=0x84 | 0x86..=0x9F)
}

/// Whether a character reference of XML 1.1 may name `c`
/// (`XML11Char.isXML11Valid`).
pub fn is_valid_11(c: u16) -> bool {
    matches!(c, 0x1..=0xD7FF | 0xE000..=0xFFFD)
}

/// Whether `c` may appear literally in a document of XML 1.1
/// (`XML11Char.isXML11ValidLiteral`).
pub fn is_valid_literal_11(c: u16) -> bool {
    is_valid_11(c) && !is_control_11(c)
}

/// Whether `c` is white space of XML 1.1 (`XML11Char.isXML11Space`).
pub fn is_space_11(c: u16) -> bool {
    is_space(c) || c == 0x85 || c == 0x2028
}

/// Whether `c` is character data of XML 1.1 that the scanner passes on
/// without a look (`XML11Char.isXML11Content`). U+0085 and U+2028 are in
/// this class; the scanner looks for them itself.
pub fn is_content_11(c: u16) -> bool {
    is_valid_literal_11(c) && !matches!(c, 0xA | 0xD | 0x26 | 0x3C | 0x5D)
}

/// Whether `c` is a high surrogate of a character that may be in a name of
/// XML 1.1 (`XML11Char.isXML11NameHighSurrogate`).
pub fn is_name_high_surrogate_11(c: u16) -> bool {
    (0xD800..=0xDB7F).contains(&c)
}

/// Whether `c` is a high surrogate.
pub fn is_high_surrogate(c: u16) -> bool {
    (0xD800..=0xDBFF).contains(&c)
}

/// Whether `c` is a low surrogate.
pub fn is_low_surrogate(c: u16) -> bool {
    (0xDC00..=0xDFFF).contains(&c)
}

/// The code point of a surrogate pair (`XMLChar.supplemental`).
pub fn supplemental(high: u16, low: u16) -> u32 {
    0x10000 + ((u32::from(high) - 0xD800) << 10) + (u32::from(low) - 0xDC00)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn tables_are_sorted_and_disjoint() {
        for table in [NAME_START, NAME, NAME_START_11, NAME_11] {
            assert!(table.iter().all(|&(first, last)| first <= last));
            assert!(table.windows(2).all(|pair| pair[0].1 < pair[1].0));
        }
    }

    #[test]
    fn names() {
        assert!(is_name_start('a', false) && is_name_start(':', false));
        assert!(!is_name_start('-', false) && is_name('-', false));
        assert!(is_name_start('\u{E9}', false) && !is_name_start('\u{D7}', false));
        assert!(!is_name_start('\u{1F600}', false) && is_name_start('\u{1F600}', true));
        assert!(is_name('\u{B7}', true) && !is_name_start('\u{B7}', true));
    }
}
