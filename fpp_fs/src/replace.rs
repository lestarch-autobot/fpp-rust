//! Replacing the text of a file as a whole: the old text or the new, never a part.

use std::fs::{self, File, OpenOptions};
use std::io::{self, Write};
use std::path::{Path, PathBuf};

/// Give the file at `path` the text `text`. The text is written to a new
/// file beside it, which then takes its name, so that after an error the file
/// is as it was. A symbolic link stays one: the file it names is replaced.
/// The permissions stay, and the owner where the user may set it.
///
/// # Errors
///
/// If the file may not be written, or its directory takes no new file.
pub fn replace_text(path: &Path, text: &str) -> io::Result<()> {
    let target = fs::canonicalize(path)?;
    // The rename would replace a file that is read-only
    let metadata = OpenOptions::new().write(true).open(&target)?.metadata()?;
    if !metadata.is_file() {
        return fs::write(&target, text);
    }
    let (new_path, mut new_file) = new_file_beside(&target)?;
    let result = new_file
        .write_all(text.as_bytes())
        .and_then(|()| keep_owner_and_permissions(&new_file, &metadata))
        // An error of a delayed write shows here
        .and_then(|()| new_file.sync_all());
    drop(new_file);
    let result = result.and_then(|()| fs::rename(&new_path, &target));
    if result.is_err() {
        let _ = fs::remove_file(&new_path);
    }
    result
}

/// A new, empty file in the directory of `target`, whose name no reader of
/// models looks for
fn new_file_beside(target: &Path) -> io::Result<(PathBuf, File)> {
    let mut number = 0;
    loop {
        let name = format!(".fpp-{}-{number}.tmp", std::process::id());
        let path = target.with_file_name(name);
        match OpenOptions::new().write(true).create_new(true).open(&path) {
            Ok(file) => return Ok((path, file)),
            Err(error) if error.kind() == io::ErrorKind::AlreadyExists => number += 1,
            Err(error) => {
                let kind = error.kind();
                let directory = target.parent().unwrap_or(target).display();
                let text = format!("cannot make a temporary file in {directory}: {error}");
                return Err(io::Error::new(kind, text));
            }
        }
    }
}

fn keep_owner_and_permissions(new_file: &File, old: &fs::Metadata) -> io::Result<()> {
    #[cfg(unix)]
    {
        use std::os::unix::fs::{MetadataExt, fchown};
        let new = new_file.metadata()?;
        if (new.uid(), new.gid()) != (old.uid(), old.gid()) {
            // Only the administrator may give a file to another user
            let _ = fchown(new_file, Some(old.uid()), Some(old.gid()))
                .or_else(|_| fchown(new_file, None, Some(old.gid())));
        }
    }
    new_file.set_permissions(old.permissions())
}
