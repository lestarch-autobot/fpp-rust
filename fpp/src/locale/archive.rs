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

use std::cell::{OnceCell, RefCell, RefMut};
use std::io::{Read, Seek, SeekFrom};

/// The name of the archive in the directory of locales of the system.
pub const FILE: &str = "locale-archive";

/// The magic number of the archive, which the C library does not look at.
#[cfg(test)]
const MAGIC: u32 = 0xde02_0109;
/// The index of the words of the header: the offset of the table of names
/// and the number of its entries, the offset of the strings and the bytes
/// of them that are in use, the offset of the records and the number of
/// them that are in use
const NAMES_OFFSET: usize = 2;
const NAMES_SIZE: usize = 4;
const STRINGS_OFFSET: usize = 5;
const STRINGS_USED: usize = 6;
const RECORDS_OFFSET: usize = 8;
const RECORDS_USED: usize = 9;
/// The words of the header that are read
const HEADER_WORDS: usize = 10;
/// The words of an entry of the table of names
const ENTRY_WORDS: usize = 3;
/// More entries than an archive of every locale has: a table that claims
/// more is not read.
const MAX_ENTRIES: usize = 1 << 20;
/// The categories of a record, the unused `LC_ALL` among them
const CATEGORIES: u32 = 13;
/// The number of the category `LC_ALL`, which has no file
const ALL: u32 = 6;
/// The bytes of a record: a count, then offset and length of each category
const RECORD: usize = 4 + 8 * CATEGORIES as usize;

/// The hash of `name` in the table of names.
fn hash(name: &[u8]) -> u32 {
    let hash = name.iter().fold(name.len() as u32, |hash, byte| {
        hash.rotate_left(9).wrapping_add(u32::from(*byte))
    });
    if hash == 0 { u32::MAX } else { hash }
}

/// The word of the index `index` of `bytes`.
fn word(bytes: &[u8], index: usize) -> Option<usize> {
    let word = bytes.get(4 * index..4 * index + 4)?;
    Some(u32::from_ne_bytes(word.try_into().ok()?) as usize)
}

/// An archive in the file `file`. Only the header, the table of names and
/// the records of the locales asked for are read, each once: an archive of
/// every locale has hundreds of megabytes.
///
/// A damaged archive is read as the C library reads it (measured with its
/// utility `locale` on archives with changed words and cut short,
/// `scripts/differential-locale-lookup.py`):
/// - the magic number is not looked at;
/// - the table of names, the strings in use (their offset and length
///   added as 32-bit numbers) and the records in use must lie inside the
///   file, else the archive has no locale;
/// - a locale is in the archive only if the file of every category of its
///   record lies inside the file, not only the one that is asked for; a
///   file of no bytes that starts at or before the end does.
pub struct Archive<R> {
    file: RefCell<R>,
    /// The size of the file and the table of names; `None`: no archive
    names: OnceCell<Option<(u64, Vec<u8>)>>,
    /// The names asked for, each with its record if the archive has it
    records: RefCell<Vec<(String, Option<Vec<u8>>)>>,
}

impl<R: Read + Seek> Archive<R> {
    pub fn new(file: R) -> Archive<R> {
        Archive {
            file: RefCell::new(file),
            names: OnceCell::new(),
            records: RefCell::new(Vec::new()),
        }
    }

    /// The file of the archive, to read the file of a category in it.
    pub fn file(&self) -> RefMut<'_, R> {
        self.file.borrow_mut()
    }

    fn read(&self, offset: usize, length: usize) -> Option<Vec<u8>> {
        let mut file = self.file.borrow_mut();
        file.seek(SeekFrom::Start(offset as u64)).ok()?;
        let mut bytes = vec![0; length];
        file.read_exact(&mut bytes).ok()?;
        Some(bytes)
    }

    /// The size of the file and the table of names, if the header is one
    /// that the C library accepts.
    fn names(&self) -> Option<(u64, &[u8])> {
        let names = self.names.get_or_init(|| {
            let size = self.file.borrow_mut().seek(SeekFrom::End(0)).ok()?;
            let header = self.read(0, 4 * HEADER_WORDS)?;
            let entries = word(&header, NAMES_SIZE)?;
            if entries > MAX_ENTRIES {
                return None;
            }
            let strings = word(&header, STRINGS_OFFSET)? as u32;
            let strings = strings.wrapping_add(word(&header, STRINGS_USED)? as u32);
            let records = word(&header, RECORDS_USED)? as u64 * RECORD as u64;
            let records = word(&header, RECORDS_OFFSET)? as u64 + records;
            if u64::from(strings) > size || records > size {
                return None;
            }
            let table = self.read(word(&header, NAMES_OFFSET)?, entries * 4 * ENTRY_WORDS)?;
            Some((size, table))
        });
        names.as_ref().map(|(size, table)| (*size, &table[..]))
    }

    /// The record of the locale `name`: the table of names is a hash
    /// table, searched from the entry of the hash in steps that the hash
    /// gives, up to a free entry (measured: with one entry more or fewer
    /// in the header the C library does not find the locale).
    fn record(&self, name: &str, names: &[u8]) -> Option<Vec<u8>> {
        let entries = names.len() / (4 * ENTRY_WORDS);
        let hash = hash(name.as_bytes()) as usize;
        let step = 1 + hash % entries.checked_sub(2).filter(|rest| *rest > 0)?;
        let mut index = hash % entries;
        for _ in 0..entries {
            let entry = &names[index * 4 * ENTRY_WORDS..][..4 * ENTRY_WORDS];
            match word(entry, 0)? {
                0 => return None,
                found if found == hash => {
                    let found = self.read(word(entry, 1)?, name.len() + 1);
                    if found.is_some_and(|found| found.strip_suffix(&[0]) == Some(name.as_bytes()))
                    {
                        return self.read(word(entry, 2)?, RECORD);
                    }
                }
                _ => {}
            }
            index = (index + step) % entries;
        }
        None
    }

    /// Where the file of the category of the number `category` of the
    /// locale `name` is in the archive, if the archive has the locale: its
    /// offset and its size.
    pub fn category(&self, name: &str, category: u32) -> Option<(u64, u64)> {
        if category >= CATEGORIES || category == ALL {
            return None;
        }
        let (size, names) = self.names()?;
        // every category of a locale is asked for in turn, under each
        // spelling of its name: the records are kept
        let mut records = self.records.borrow_mut();
        if !records.iter().any(|(of, _)| of == name) {
            records.push((name.to_string(), self.record(name, names)));
        }
        let record = records.iter().find(|(of, _)| of == name)?.1.as_ref()?;
        let file = |category: u32| {
            let at = 1 + 2 * category as usize;
            Some((word(record, at)? as u64, word(record, at + 1)? as u64))
        };
        let is_inside = |category: u32| {
            category == ALL || file(category).is_some_and(|(start, length)| start + length <= size)
        };
        if !(0..CATEGORIES).all(is_inside) {
            return None;
        }
        file(category)
    }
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
    let size = 2 * locales.len() + 3;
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
        // the entry of the hash, or the next free one in its steps
        let hash_of_name = hash(name.as_bytes()) as usize;
        let mut index = hash_of_name % size;
        while table[index * 4 * ENTRY_WORDS..][..4] != [0; 4] {
            index = (index + 1 + hash_of_name % (size - 2)) % size;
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
        let (start, size) = Archive::new(Cursor::new(archive)).category(name, number)?;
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
        assert_eq!(file(&archive, "en_US.utf8", ALL), None);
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

    /// `archive` with the word `index` of its header set to `value`.
    fn with_header(archive: &[u8], index: usize, value: u32) -> Vec<u8> {
        let mut archive = archive.to_vec();
        archive[4 * index..][..4].copy_from_slice(&value.to_ne_bytes());
        archive
    }

    /// `archive` with the word `index` of the record of `en_US.utf8` set
    /// to `value`.
    fn with_record(archive: &[u8], index: usize, value: u32) -> Vec<u8> {
        let names = Archive::new(Cursor::new(archive));
        let (_, table) = names.names().unwrap();
        let record = table
            .as_chunks::<{ 4 * ENTRY_WORDS }>()
            .0
            .iter()
            .find(|entry| word(*entry, 0) == Some(hash(b"en_US.utf8") as usize))
            .and_then(|entry| word(entry, 2))
            .unwrap();
        let mut archive = archive.to_vec();
        archive[record + 4 * index..][..4].copy_from_slice(&value.to_ne_bytes());
        archive
    }

    #[test]
    fn the_magic_number_is_not_looked_at() {
        let archive = with_header(&two_locales(), 0, 0);
        assert_eq!(
            file(&archive, "en_US.utf8", 0).as_deref(),
            Some(&b"first"[..])
        );
    }

    #[test]
    fn a_locale_with_a_category_outside_the_archive_is_not_in_it() {
        let archive = two_locales();
        let size = archive.len() as u32;
        for category in (0..CATEGORIES).filter(|category| *category != ALL) {
            let (offset, length) = (1 + 2 * category as usize, 2 + 2 * category as usize);
            // whichever category is asked for
            for asked in [0, 5] {
                let outside = with_record(&archive, offset, size + 1);
                assert_eq!(file(&outside, "en_US.utf8", asked), None, "{category}");
                let long = with_record(&archive, length, size + 1);
                assert_eq!(file(&long, "en_US.utf8", asked), None, "{category}");
                // the other locale is still there
                assert!(file(&outside, "de_DE", 0).is_some());
            }
        }
        // a file of no bytes at the end is inside, one after it is not
        let empty = with_record(&with_record(&archive, 3, size), 4, 0);
        assert!(file(&empty, "en_US.utf8", 0).is_some());
        let after = with_record(&with_record(&archive, 3, size + 1), 4, 0);
        assert_eq!(file(&after, "en_US.utf8", 0), None);
        // the unused category is not looked at
        let all = with_record(&archive, 1 + 2 * ALL as usize, u32::MAX);
        assert!(file(&all, "en_US.utf8", 0).is_some());
    }

    #[test]
    fn strings_or_records_outside_the_archive_make_it_none() {
        let archive = two_locales();
        let size = archive.len() as u32;
        let found = |archive: &[u8]| file(archive, "en_US.utf8", 0).is_some();
        assert!(found(&with_header(&archive, STRINGS_OFFSET, size)));
        assert!(!found(&with_header(&archive, STRINGS_OFFSET, size + 1)));
        assert!(!found(&with_header(&archive, STRINGS_USED, size + 1)));
        // added as 32-bit numbers
        let wrapped = with_header(&archive, STRINGS_OFFSET, u32::MAX);
        assert!(found(&with_header(&wrapped, STRINGS_USED, 2)));
        assert!(found(&with_header(&archive, RECORDS_OFFSET, size)));
        assert!(!found(&with_header(&archive, RECORDS_OFFSET, size + 1)));
        assert!(!found(&with_header(&archive, RECORDS_OFFSET, u32::MAX)));
        let used = with_header(&archive, RECORDS_OFFSET, 0);
        assert!(found(&with_header(
            &used,
            RECORDS_USED,
            size / RECORD as u32
        )));
        assert!(!found(&with_header(
            &used,
            RECORDS_USED,
            size / RECORD as u32 + 1
        )));
        assert!(!found(&with_header(&used, RECORDS_USED, u32::MAX)));
    }

    #[test]
    fn the_table_of_names_is_searched_as_a_hash_table() {
        let archive = two_locales();
        let entries = word(&archive, NAMES_SIZE).unwrap() as u32;
        // with another number of entries the locale is in another place
        let fewer = with_header(&archive, NAMES_SIZE, entries - 1);
        assert_eq!(file(&fewer, "en_US.utf8", 0), None);
        for entries in 0..3 {
            let few = with_header(&archive, NAMES_SIZE, entries);
            assert_eq!(file(&few, "en_US.utf8", 0), None);
        }
    }
}
