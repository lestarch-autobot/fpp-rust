//! The archive of locales of the GNU C library
//! (`/usr/lib/locale/locale-archive`), read for one question: whether a
//! locale is in it and where the file of a category of it is.
//!
//! The archive starts with a header of 32-bit words in the byte order of
//! the machine. The header gives the offset and the size of a table of
//! names: entries of three words, the hash of the name (0: the entry is
//! free; the hash starts as the length of the name, and for each byte is
//! rotated left by 9 bits and has the byte added), the offset of the name (a C string) and the offset of the record
//! of the locale. The record is a count of references, then for each of the
//! 13 categories (in the order of their numbers in `locale.h`; number 6,
//! `LC_ALL`, is unused) the offset and the length of its file. A locale in
//! the archive has every category.
//!
//! Provenance: the layout is that of the documented public header
//! `locale/locarchive.h` of the GNU C library (LGPL; layout facts only),
//! checked against the archives that `localedef` writes.

use std::io::{Read, Seek, SeekFrom};

/// The name of the archive in the directory of locales of the system.
pub const FILE: &str = "locale-archive";

/// The magic number of the archive.
const MAGIC: u32 = 0xde02_0109;
/// The index of the words of the header for the table of names
const NAMES_OFFSET: usize = 2;
const NAMES_SIZE: usize = 4;
/// The words of the header that are read
const HEADER_WORDS: usize = 5;
/// The words of an entry of the table of names
const ENTRY_WORDS: usize = 3;
/// More entries than an archive of every locale has: a table that claims
/// more is not read.
const MAX_ENTRIES: usize = 1 << 20;
/// The categories of a record, the unused `LC_ALL` among them
const CATEGORIES: u32 = 13;

/// The hash of `name` in the table of names.
fn hash(name: &[u8]) -> u32 {
    let hash = name.iter().fold(name.len() as u32, |hash, byte| {
        hash.rotate_left(9).wrapping_add(u32::from(*byte))
    });
    if hash == 0 { u32::MAX } else { hash }
}

/// Where the file of the category of the number `category` of the locale
/// `name` is in `archive`, if the archive has the locale: its offset and
/// its size. Only the header, the table of names and the entry of the
/// locale are read: an archive of every locale has hundreds of megabytes.
pub fn category<R: Read + Seek>(archive: &mut R, name: &str, category: u32) -> Option<(u64, u64)> {
    let mut read = |offset: usize, length: usize| -> Option<Vec<u8>> {
        archive.seek(SeekFrom::Start(offset as u64)).ok()?;
        let mut bytes = vec![0; length];
        archive.read_exact(&mut bytes).ok()?;
        Some(bytes)
    };
    let word = |bytes: &[u8], index: usize| {
        let word = bytes.get(4 * index..4 * index + 4)?;
        Some(u32::from_ne_bytes(word.try_into().ok()?) as usize)
    };
    let header = read(0, 4 * HEADER_WORDS)?;
    if word(&header, 0)? != MAGIC as usize || category >= CATEGORIES {
        return None;
    }
    let size = word(&header, NAMES_SIZE)?;
    if size > MAX_ENTRIES {
        return None;
    }
    let table = read(word(&header, NAMES_OFFSET)?, size * 4 * ENTRY_WORDS)?;
    let hash = hash(name.as_bytes()) as usize;
    (0..size).find_map(|index| {
        let entry = ENTRY_WORDS * index;
        if word(&table, entry)? != hash {
            return None;
        }
        let found = read(word(&table, entry + 1)?, name.len() + 1)?;
        if found.strip_suffix(&[0])? != name.as_bytes() {
            return None;
        }
        // the record: a count, then offset and length of each category
        let record = read(
            word(&table, entry + 2)?.checked_add(4 + 8 * category as usize)?,
            8,
        )?;
        Some((word(&record, 0)? as u64, word(&record, 1)? as u64))
    })
}

/// The files of the categories of a locale, by their numbers.
#[cfg(test)]
pub type Files = Vec<(u32, Vec<u8>)>;

/// An archive with the locales `locales`: the name of each and the files
/// of its categories, by their numbers.
#[cfg(test)]
pub fn archive_of(locales: &[(&str, Files)]) -> Vec<u8> {
    const HEADER: usize = 14 * 4;
    // more entries than locales, so that some are free
    let size = 2 * locales.len() + 1;
    let mut table = vec![0_u8; size * 4 * ENTRY_WORDS];
    let table_size = table.len();
    let mut data = Vec::new();
    for (name, files) in locales {
        let offset = |data: &Vec<u8>| HEADER + table_size + data.len();
        let name_offset = offset(&data);
        data.extend(name.as_bytes());
        data.push(0);
        let mut record = vec![1_u32];
        for category in 0..CATEGORIES {
            let file = files.iter().find(|(number, _)| *number == category);
            let file = file.map_or(&[][..], |(_, file)| file);
            record.extend([offset(&data) as u32, file.len() as u32]);
            data.extend(file);
        }
        let record_offset = offset(&data);
        data.extend(record.into_iter().flat_map(u32::to_ne_bytes));
        // the entry of the hash, or the next free one
        let mut index = hash(name.as_bytes()) as usize % size;
        while table[index * 4 * ENTRY_WORDS..][..4] != [0; 4] {
            index = (index + 1) % size;
        }
        let entry = index * 4 * ENTRY_WORDS;
        let words = [hash(name.as_bytes()) as usize, name_offset, record_offset];
        for (at, value) in words.into_iter().enumerate() {
            table[entry + 4 * at..][..4].copy_from_slice(&(value as u32).to_ne_bytes());
        }
    }
    let mut header = [0_u32; 14];
    header[0] = MAGIC;
    header[NAMES_OFFSET] = HEADER as u32;
    header[NAMES_OFFSET + 1] = locales.len() as u32;
    header[NAMES_SIZE] = size as u32;
    let mut archive: Vec<u8> = header.into_iter().flat_map(u32::to_ne_bytes).collect();
    archive.extend(table);
    archive.extend(data);
    archive
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Cursor;

    /// The file of the category `number` of `name` in `archive`.
    fn file(archive: &[u8], name: &str, number: u32) -> Option<Vec<u8>> {
        let (start, size) = category(&mut Cursor::new(archive), name, number)?;
        let file = archive.get(start as usize..)?.get(..size as usize)?;
        Some(file.to_vec())
    }

    fn two_locales() -> Vec<u8> {
        archive_of(&[
            (
                "en_US.utf8",
                vec![(0, b"first".to_vec()), (5, b"messages".to_vec())],
            ),
            ("de_DE", vec![(0, b"second".to_vec())]),
        ])
    }

    #[test]
    fn a_locale_is_found_by_its_name() {
        let archive = two_locales();
        assert_eq!(
            file(&archive, "en_US.utf8", 0).as_deref(),
            Some(&b"first"[..])
        );
        assert_eq!(
            file(&archive, "en_US.utf8", 5).as_deref(),
            Some(&b"messages"[..])
        );
        assert_eq!(file(&archive, "en_US.utf8", 1).as_deref(), Some(&b""[..]));
        assert_eq!(file(&archive, "de_DE", 0).as_deref(), Some(&b"second"[..]));
        assert_eq!(file(&archive, "en_US.UTF-8", 0), None);
        assert_eq!(file(&archive, "en_US", 0), None);
        assert_eq!(file(&archive, "", 0), None);
        // no such category
        assert_eq!(file(&archive, "de_DE", 13), None);
    }

    #[test]
    fn the_hash_is_that_of_the_archives_of_localedef() {
        // read from an archive that `localedef` wrote
        assert_eq!(hash(b"tr_TR"), 0x917d_4f95);
        assert_eq!(hash(b"tr_TR.utf8"), 0x67c3_814b);
        assert_eq!(hash(b"de_DE.iso88591"), 0xfab2_d6e3);
    }

    #[test]
    fn what_is_not_an_archive_has_no_locale() {
        let archive = two_locales();
        assert_eq!(file(b"", "en_US.utf8", 0), None);
        assert_eq!(file(&archive[4..], "en_US.utf8", 0), None);
        // cut anywhere, it is read without a panic
        for length in 0..archive.len() {
            let found = file(&archive[..length], "en_US.utf8", 0);
            assert!(found.is_none_or(|file| file == b"first"), "{length}");
        }
        // offsets that point outside the file, a table too large to be one
        let mut outside = archive.clone();
        outside[4 * NAMES_OFFSET..][..4].copy_from_slice(&u32::MAX.to_ne_bytes());
        assert_eq!(file(&outside, "en_US.utf8", 0), None);
        let mut huge = archive;
        huge[4 * NAMES_SIZE..][..4].copy_from_slice(&u32::MAX.to_ne_bytes());
        assert_eq!(file(&huge, "en_US.utf8", 0), None);
    }
}
