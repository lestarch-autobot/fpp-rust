mod file;
pub use file::*;
pub(crate) use fpp_fs::read_text;

use fpp_core::{Error, LineIndex, SourceFile};
use lsp_types::{
    DidChangeTextDocumentParams, DidCloseTextDocumentParams, DidOpenTextDocumentParams, Uri,
};
use rustc_hash::FxHashMap;
use std::str::FromStr;
use std::sync::{Arc, PoisonError, RwLock};

use crate::lsp::capabilities::PositionEncoding;

#[derive(Clone)]
pub struct Vfs {
    files: Arc<RwLock<FxHashMap<String, File>>>,
}

impl Default for Vfs {
    fn default() -> Self {
        Self::new()
    }
}

impl Vfs {
    pub fn new() -> Vfs {
        Vfs {
            files: Default::default(),
        }
    }

    pub(crate) fn get_lines(&self, path: &str) -> anyhow::Result<Arc<LineIndex>> {
        match self
            .files
            .read()
            .unwrap_or_else(PoisonError::into_inner)
            .get(path)
        {
            None => Err(std::io::Error::new(
                std::io::ErrorKind::NotFound,
                format!("file not in vfs: {}", path),
            )
            .into()),
            Some(file) => Ok(file.lines.clone()),
        }
    }

    pub(crate) fn read_sync(&self, path: &str) -> anyhow::Result<String> {
        match self
            .files
            .read()
            .unwrap_or_else(PoisonError::into_inner)
            .get(path)
        {
            None => Err(std::io::Error::new(
                std::io::ErrorKind::NotFound,
                format!("file not in vfs: {}", path),
            )
            .into()),
            Some(file) => Ok(file.content.text().to_string()),
        }
    }

    pub(crate) fn read(&self, path: &str) -> anyhow::Result<String> {
        match self
            .files
            .read()
            .unwrap_or_else(PoisonError::into_inner)
            .get(path)
        {
            None => {}
            Some(file) => return Ok(file.content.text().to_string()),
        }

        let path_uri = Uri::from_str(path)?;
        match read_text(&crate::uri::disk_path(&path_uri)) {
            Ok(text) => {
                self.files
                    .write()
                    .unwrap_or_else(PoisonError::into_inner)
                    .insert(
                        path.to_string(),
                        File::new(FileContent::Fs(FsFile {
                            path: path.to_string(),
                            text: text.clone(),
                        })),
                    );
                Ok(text)
            }
            Err(e) => Err(e.into()),
        }
    }

    pub(crate) fn update_fs(&self, path: &str) -> anyhow::Result<bool> {
        match self
            .files
            .read()
            .unwrap_or_else(PoisonError::into_inner)
            .get(path)
        {
            None => {}
            Some(file) => {
                if let FileContent::Lsp(_) = file.content {
                    return Ok(false);
                }
            }
        }

        let path_uri = Uri::from_str(path)?;
        match read_text(&crate::uri::disk_path(&path_uri)) {
            Ok(text) => {
                self.files
                    .write()
                    .unwrap_or_else(PoisonError::into_inner)
                    .insert(
                        path.to_string(),
                        File::new(FileContent::Fs(FsFile {
                            path: path.to_string(),
                            text,
                        })),
                    );
                Ok(true)
            }
            Err(e) => Err(e.into()),
        }
    }

    /// Drop the text of `path` that was read from disk, if any.
    pub(crate) fn forget_fs(&self, path: &str) {
        let mut files = self.files.write().unwrap_or_else(PoisonError::into_inner);
        if matches!(files.get(path), Some(file) if matches!(file.content, FileContent::Fs(_))) {
            files.remove(path);
        }
    }

    /// Forget every text read from disk; the documents that are open in
    /// the editor keep the text of the editor.
    pub(crate) fn forget_every_fs(&self) {
        let mut files = self.files.write().unwrap_or_else(PoisonError::into_inner);
        files.retain(|_, file| !matches!(file.content, FileContent::Fs(_)));
    }

    /// The name of the client for the document that is kept under `known`
    /// is another file now, the one of `now` (empty: the document is open
    /// under that already). The text of `known` is forgotten; a document
    /// that was open stays open. One whose text is the text of the file
    /// of `known` (nothing in it is unsaved) has the text of the file of
    /// `now`, and is no longer open when that cannot be read; one with
    /// another text (a change that is not saved, or the file of `known`
    /// cannot be read) keeps the text of the client.
    pub(crate) fn moved(&self, known: &str, now: &str) {
        let mut files = self.files.write().unwrap_or_else(PoisonError::into_inner);
        let Some(File {
            content: FileContent::Lsp(open),
            ..
        }) = files.remove(known)
        else {
            return;
        };
        if now.is_empty()
            || matches!(files.get(now), Some(file) if matches!(file.content, FileContent::Lsp(_)))
        {
            return;
        }
        let on_disk = |uri: &str| {
            Uri::from_str(uri)
                .map_err(drop)
                .and_then(|uri| read_text(&crate::uri::disk_path(&uri)).map_err(drop))
        };
        // The text of an open document belongs to the client: only a
        // document without a change that is not saved (its text is that
        // of the file it was) takes the text of the file it is now
        let text = if on_disk(known).is_ok_and(|saved| saved == open.text) {
            let Ok(text) = on_disk(now) else {
                return;
            };
            text
        } else {
            open.text
        };
        files.insert(
            now.to_string(),
            File::new(FileContent::Lsp(LspFile {
                version: open.version,
                text,
            })),
        );
    }

    /// True if `path` is open in the editor.
    pub(crate) fn is_open(&self, path: &str) -> bool {
        matches!(self.files.read().unwrap_or_else(PoisonError::into_inner).get(path), Some(file) if matches!(file.content, FileContent::Lsp(_)))
    }

    /// The documents that the editor has open, in the order of their URIs.
    pub(crate) fn open_uris(&self) -> Vec<String> {
        let files = self.files.read().unwrap_or_else(PoisonError::into_inner);
        let mut open: Vec<String> = files
            .iter()
            .filter(|(_, file)| matches!(file.content, FileContent::Lsp(_)))
            .map(|(uri, _)| uri.clone())
            .collect();
        open.sort();
        open
    }

    pub fn clear(&self) {
        let _ = self
            .files
            .write()
            .unwrap_or_else(PoisonError::into_inner)
            .extract_if(|_, f| match &f.content {
                FileContent::Fs(_) => true,
                FileContent::Lsp(_) => false,
            });
    }

    pub fn did_open(&mut self, open: DidOpenTextDocumentParams) {
        let key = open.text_document.uri.as_str().to_string();
        let mut files = self.files.write().unwrap_or_else(PoisonError::into_inner);
        let new_file = match files.remove(&key) {
            None => File::open_new(open),
            Some(old) => old.open_over(open),
        };

        files.insert(key, new_file);
    }

    pub fn did_change(&mut self, change: DidChangeTextDocumentParams, encoding: PositionEncoding) {
        let key = change.text_document.uri.as_str().to_string();
        let mut files = self.files.write().unwrap_or_else(PoisonError::into_inner);

        let new_file = match files.remove(&key) {
            None => {
                tracing::warn!(
                    uri = key,
                    version = change.text_document.version,
                    "received didChange event for a file that hasn't been opened yet"
                );
                return;
            }
            Some(old) => old.update(change, encoding),
        };

        files.insert(key, new_file);
    }

    pub fn did_close(&mut self, close: DidCloseTextDocumentParams) {
        let uri = close.text_document.uri.clone();
        let key = close.text_document.uri.as_str().to_string();

        let file = {
            let mut files = self.files.write().unwrap_or_else(PoisonError::into_inner);
            files.remove(&key)
        };

        match file {
            None => {
                tracing::warn!(
                    uri = key,
                    "received didClose event for a file that hasn't been opened yet"
                );
            }
            Some(file) => match file.content {
                FileContent::Fs(fs_file) => {
                    tracing::warn!(
                        uri = close.text_document.uri.to_string(),
                        "received a close event to a file not being traced by the LSP, dropping event"
                    );

                    self.files
                        .write()
                        .unwrap_or_else(PoisonError::into_inner)
                        .insert(
                            key,
                            File {
                                content: FileContent::Fs(fs_file),
                                lines: file.lines,
                            },
                        );
                }
                FileContent::Lsp(_) => {
                    tracing::info!(
                        uri = key,
                        "received didClose on LSP file, falling back to filesystem tracking"
                    );

                    // Read the file asynchronously
                    match self.read(uri.as_str()) {
                        Ok(_) => {}
                        Err(err) => {
                            tracing::error!(
                                uri = key,
                                err = %err,
                                "failed to read file {} into vfs",
                                uri.path().to_string(),
                            );
                        }
                    }
                }
            },
        };
    }

    /// The URI of the file that the specifier `relative` of an `include`
    /// or of a location names in `base_file`, resolved by the file system
    /// ([`crate::uri::join_relative`]).
    pub fn resolve_uri_relative_path(
        &self,
        base_file: &str,
        relative: &str,
    ) -> Result<String, Error> {
        crate::uri::join_relative(base_file, relative)
            .ok_or_else(|| format!("Failed to resolve `{relative}` relative to {base_file}").into())
    }
}

impl fpp_core::FileReader for &Vfs {
    fn resolve(&self, current: SourceFile, include: &str) -> Result<String, Error> {
        self.resolve_uri_relative_path(&current.uri(), include)
    }

    fn read(&self, path: &str) -> Result<String, Error> {
        let this = (*self).clone();
        match Vfs::read(&this, path) {
            Ok(text) => Ok(text),
            Err(e) => Err(e.to_string().into()),
        }
    }
}
