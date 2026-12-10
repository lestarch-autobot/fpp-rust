//! The archive of locales of the GNU C library
//! (`/usr/lib/locale/locale-archive`), read for one question: whether a
//! locale is in it and what its file `LC_CTYPE` is.
//!
//! The archive starts with a header of 32-bit words in the byte order of
//! the machine. The header gives the offset and the size of a table of
//! names: entries of three words, a hash of the name (0: the entry is
//! free), the offset of the name (a C string) and the offset of the record
//! of the locale. The record is a count of references, then for each of the
//! 13 categories (in the order of their numbers in `locale.h`; number 6,
//! `LC_ALL`, is unused) the offset and the length of its file. A locale in
//! the archive has every category.
//!
//! Provenance: the layout is that of the documented public header
//! `locale/locarchive.h` of the GNU C library (LGPL; layout facts only),
//! checked against the archives that `localedef` writes.

/// The magic number of the archive.
const MAGIC: u32 = 0xde02_0109;
/// The index of the words of the header for the table of names
const NAMES_OFFSET: usize = 2;
const NAMES_SIZE: usize = 4;
/// The words of an entry of the table of names
const ENTRY_WORDS: usize = 3;
/// The number of `LC_CTYPE` among the categories
const CTYPE: usize = 0;

/// The file `LC_CTYPE` of the locale that the archive `archive` has under
/// one of `names`, if it has one.
pub fn ctype<'a>(archive: &'a [u8], names: &[&[u8]]) -> Option<&'a [u8]> {
    let word = |offset: usize| {
        let bytes = archive.get(offset..offset.checked_add(4)?)?;
        Some(u32::from_ne_bytes(bytes.try_into().ok()?) as usize)
    };
    if word(0)? != MAGIC as usize {
        return None;
    }
    let table = word(4 * NAMES_OFFSET)?;
    let size = word(4 * NAMES_SIZE)?;
    (0..size).find_map(|index| {
        let entry = table.checked_add(index.checked_mul(4 * ENTRY_WORDS)?)?;
        if word(entry)? == 0 {
            return None;
        }
        let name = archive.get(word(entry + 4)?..)?;
        let name = &name[..name.iter().position(|byte| *byte == 0)?];
        if !names.contains(&name) {
            return None;
        }
        // the record: a count, then offset and length of each category
        let record = word(entry + 8)?.checked_add(4 + 8 * CTYPE)?;
        let start = word(record)?;
        archive.get(start..start.checked_add(word(record + 4)?)?)
    })
}

/// An archive with the locales `locales` (name and file `LC_CTYPE`), for
/// the tests.
#[cfg(test)]
pub fn archive_of(locales: &[(&str, &[u8])]) -> Vec<u8> {
    const HEADER: usize = 14 * 4;
    // one free entry before and after each used one
    let size = 2 * locales.len() + 1;
    let mut table = vec![0_u8; size * 4 * ENTRY_WORDS];
    let mut data = Vec::new();
    for (index, (name, ctype)) in locales.iter().enumerate() {
        let base = HEADER + table.len() + data.len();
        let name_offset = base;
        data.extend(name.as_bytes());
        data.push(0);
        let ctype_offset = HEADER + table.len() + data.len();
        data.extend(*ctype);
        let record_offset = HEADER + table.len() + data.len();
        data.extend(1_u32.to_ne_bytes());
        for category in 0..13 {
            let (offset, length) = if category == CTYPE {
                (ctype_offset, ctype.len())
            } else {
                (0, 0)
            };
            data.extend((offset as u32).to_ne_bytes());
            data.extend((length as u32).to_ne_bytes());
        }
        let entry = (2 * index + 1) * 4 * ENTRY_WORDS;
        for (at, value) in [(0, 7), (4, name_offset), (8, record_offset)] {
            table[entry + at..entry + at + 4].copy_from_slice(&(value as u32).to_ne_bytes());
        }
    }
    let mut archive = Vec::new();
    let mut header = [0_u32; 14];
    header[0] = MAGIC;
    header[NAMES_OFFSET] = HEADER as u32;
    header[NAMES_OFFSET + 1] = locales.len() as u32;
    header[NAMES_SIZE] = size as u32;
    for word in header {
        archive.extend(word.to_ne_bytes());
    }
    archive.extend(table);
    archive.extend(data);
    archive
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_locale_is_found_by_any_of_its_names() {
        let archive = archive_of(&[("en_US.utf8", b"first"), ("de_DE", b"second")]);
        let found = |names: &[&[u8]]| ctype(&archive, names);
        assert_eq!(found(&[b"en_US.UTF-8", b"en_US.utf8"]), Some(&b"first"[..]));
        assert_eq!(found(&[b"de_DE"]), Some(&b"second"[..]));
        assert_eq!(found(&[b"en_US.UTF-8"]), None);
        assert_eq!(found(&[b"en_US"]), None);
        assert_eq!(found(&[]), None);
    }

    #[test]
    fn what_is_not_an_archive_has_no_locale() {
        let archive = archive_of(&[("en_US.utf8", b"first")]);
        let names: &[&[u8]] = &[b"en_US.utf8"];
        assert_eq!(ctype(b"", names), None);
        assert_eq!(ctype(&archive[4..], names), None);
        // cut anywhere, it is read without a panic
        for length in 0..archive.len() {
            let found = ctype(&archive[..length], names);
            assert!(found.is_none_or(|file| file == b"first"), "{length}");
        }
        // offsets that point outside the file
        let mut outside = archive.clone();
        outside[4 * NAMES_OFFSET..4 * NAMES_OFFSET + 4].copy_from_slice(&u32::MAX.to_ne_bytes());
        assert_eq!(ctype(&outside, names), None);
        let mut huge = archive;
        huge[4 * NAMES_SIZE..4 * NAMES_SIZE + 4].copy_from_slice(&u32::MAX.to_ne_bytes());
        assert_eq!(ctype(&huge, names).map(<[u8]>::len), Some(5));
    }
}
