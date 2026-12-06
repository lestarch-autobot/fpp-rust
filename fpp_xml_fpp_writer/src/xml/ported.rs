//! The data of the decoders of the Java runtime that are ported by hand
//! (`iscii91.rs`, `iso2022cn.rs`): their names, a table and samples for the
//! tests, generated from the runtime of the reference by `tools/Ported.java`
//! (`scripts/check-charsets.sh`), which describes the format.

/// One generated file.
pub(super) struct Data(pub(super) &'static [u8]);

impl Data {
    fn u16(&self, at: usize) -> u16 {
        u16::from_le_bytes([self.0[at], self.0[at + 1]])
    }

    /// The names in upper case, and where the table starts.
    fn names(&self) -> (Vec<&'static [u8]>, usize) {
        let mut at = 1;
        let names = (0..self.0[0])
            .map(|_| {
                let length = usize::from(self.0[at]);
                at += 1 + length;
                &self.0[at - length..at]
            })
            .collect();
        (names, at)
    }

    /// Whether `name`, in upper case, is a name of the character sets.
    pub(super) fn has_name(&self, name: &str) -> bool {
        self.names().0.contains(&name.as_bytes())
    }

    /// The table, and where the samples start.
    fn table_and_end(&self) -> (Vec<u16>, usize) {
        let start = self.names().1;
        let length = usize::from(self.u16(start)) | usize::from(self.u16(start + 2)) << 16;
        let table = (0..length).map(|place| self.u16(start + 4 + 2 * place));
        (table.collect(), start + 4 + 2 * length)
    }

    /// The table.
    pub(super) fn table(&self) -> Vec<u16> {
        self.table_and_end().0
    }

    /// The samples: a byte string and the code units that an
    /// `InputStreamReader` of the Java runtime reads from it.
    #[cfg(test)]
    pub(super) fn samples(&self) -> Vec<(&'static [u8], Vec<u16>)> {
        let mut at = self.table_and_end().1;
        let count = self.u16(at);
        at += 2;
        let samples = (0..count)
            .map(|_| {
                let length = usize::from(self.u16(at));
                let bytes = &self.0[at + 2..at + 2 + length];
                at += 2 + length;
                let units = usize::from(self.u16(at));
                let expected = (1..=units).map(|place| self.u16(at + 2 * place)).collect();
                at += 2 + 2 * units;
                (bytes, expected)
            })
            .collect();
        assert_eq!(at, self.0.len());
        samples
    }
}
