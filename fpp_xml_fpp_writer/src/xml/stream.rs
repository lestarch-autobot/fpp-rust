//! The bytes of a document as the readers of Xerces get them: a port of
//! `XMLEntityManager.RewindableInputStream` over the bytes of the file.
//!
//! Until the XML declaration is scanned, the stream hands out the bytes of
//! the document one at a time (after a first block), so that a reader for the
//! declared encoding can take over at the right byte. How many bytes a read
//! returns decides where the character buffer of the scanner ends, and with
//! it the line and column of some errors.

use super::jvm_reader::ByteStream;

/// The number of bytes of the first block that the stream reads from the
/// document (`Entity.ScannedEntity.DEFAULT_XMLDECL_BUFFER_SIZE`).
const XMLDECL_BUFFER_SIZE: usize = 28;

/// `RewindableInputStream` and the stream of the file below it.
pub(crate) struct RewindableInputStream<'a> {
    /// The bytes of the file that the stream has not read
    rest: &'a [u8],
    /// The bytes read one at a time, which a `reset` reads again (`fData`,
    /// `fLength`)
    data: Vec<u8>,
    /// The next byte of `data` to hand out (`fOffset`)
    offset: usize,
    /// The value of `offset` at which the document ends (`fEndOffset`)
    end_offset: Option<usize>,
    /// Whether a read may return more than one byte: set once the XML
    /// declaration is scanned (`ScannedEntity.mayReadChunks`)
    pub(super) may_read_chunks: bool,
    /// Whether the first block has been read (`ScannedEntity.xmlDeclChunkRead`)
    xml_decl_chunk_read: bool,
}

impl<'a> RewindableInputStream<'a> {
    pub(super) fn new(bytes: &'a [u8]) -> RewindableInputStream<'a> {
        RewindableInputStream {
            rest: bytes,
            data: Vec::new(),
            offset: 0,
            end_offset: None,
            may_read_chunks: false,
            xml_decl_chunk_read: false,
        }
    }

    /// Read up to `buffer.len()` bytes of the file; `None` at its end.
    fn read_file(&mut self, buffer: &mut [u8]) -> Option<usize> {
        if self.rest.is_empty() && !buffer.is_empty() {
            return None;
        }
        let length = buffer.len().min(self.rest.len());
        let (head, rest) = self.rest.split_at(length);
        buffer[..length].copy_from_slice(head);
        self.rest = rest;
        Some(length)
    }

    /// `readAndBuffer`: read one byte and keep it for a `reset`.
    pub(super) fn read_and_buffer(&mut self) -> Option<u8> {
        let Some((&byte, rest)) = self.rest.split_first() else {
            self.end_offset = Some(self.offset);
            return None;
        };
        self.rest = rest;
        self.data.push(byte);
        self.offset += 1;
        Some(byte)
    }

    /// `read()`: the next byte, `None` at the end of the document.
    pub(super) fn read_byte(&mut self) -> Option<u8> {
        if self.offset < self.data.len() {
            self.offset += 1;
            return Some(self.data[self.offset - 1]);
        }
        if Some(self.offset) == self.end_offset {
            return None;
        }
        if self.may_read_chunks {
            let mut byte = [0];
            return self.read_file(&mut byte).map(|_| byte[0]);
        }
        self.read_and_buffer()
    }

    /// `read(byte[], int, int)`: read into `buffer`, and return the number of
    /// bytes read, `None` at the end of the document.
    pub(super) fn read(&mut self, buffer: &mut [u8]) -> Option<usize> {
        let bytes_left = self.data.len() - self.offset;
        if bytes_left == 0 {
            if Some(self.offset) == self.end_offset {
                return None;
            }
            if self.may_read_chunks || !self.xml_decl_chunk_read {
                let mut length = buffer.len();
                if !self.xml_decl_chunk_read {
                    self.xml_decl_chunk_read = true;
                    length = length.min(XMLDECL_BUFFER_SIZE);
                }
                return self.read_file(&mut buffer[..length]);
            }
            return self.read_and_buffer().map(|byte| {
                buffer[0] = byte;
                1
            });
        }
        let length = buffer.len().min(bytes_left);
        buffer[..length].copy_from_slice(&self.data[self.offset..self.offset + length]);
        self.offset += length;
        Some(length)
    }

    /// `reset()` to the start of the document, where the mark is.
    pub(super) fn reset(&mut self) {
        self.offset = 0;
    }

    /// `skip(n)` over bytes that were read and kept.
    pub(super) fn skip(&mut self, count: usize) {
        self.offset += count.min(self.data.len() - self.offset);
    }

    /// `available() > 0`: whether a read would return bytes without waiting
    /// for the file.
    pub(super) fn is_available(&self) -> bool {
        let bytes_left = self.data.len() - self.offset;
        if bytes_left == 0 {
            return Some(self.offset) != self.end_offset
                && self.may_read_chunks
                && !self.rest.is_empty();
        }
        true
    }
}

impl ByteStream for RewindableInputStream<'_> {
    fn read(&mut self, buffer: &mut [u8]) -> Option<usize> {
        RewindableInputStream::read(self, buffer)
    }

    fn is_available(&mut self) -> bool {
        RewindableInputStream::is_available(self)
    }
}
