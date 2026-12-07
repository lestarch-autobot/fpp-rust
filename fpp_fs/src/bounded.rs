//! Reading a file that a client, a model or a configuration file names.
//!
//! Such a path may be anything: a FIFO that never delivers, `/dev/zero`, a
//! directory. The developer tools read regular files only, and no more than
//! [`MAX_FILE_BYTES`] of one, so that no path can block them or exhaust
//! their memory.

use std::fs::File;
use std::io::{self, Read};
use std::path::Path;

/// The largest file the developer tools read. The models of F Prime are three orders
/// of magnitude smaller.
pub const MAX_FILE_BYTES: u64 = 16 * 1024 * 1024;

/// The text of the regular file at `path` (symbolic links are followed).
pub fn read_text(path: &Path) -> io::Result<String> {
    read_text_up_to(path, MAX_FILE_BYTES)
}

fn read_text_up_to(path: &Path, limit: u64) -> io::Result<String> {
    // Before the file is opened: opening a FIFO waits for a writer.
    if !std::fs::metadata(path)?.is_file() {
        return Err(not_regular(path));
    }
    let file = File::open(path)?;
    // The path may name something else by now
    if !file.metadata()?.is_file() {
        return Err(not_regular(path));
    }
    let mut bytes = Vec::new();
    file.take(limit + 1).read_to_end(&mut bytes)?;
    if bytes.len() as u64 > limit {
        return Err(io::Error::new(
            io::ErrorKind::InvalidData,
            format!("{} is larger than {limit} bytes: not read", path.display()),
        ));
    }
    String::from_utf8(bytes).map_err(|error| io::Error::new(io::ErrorKind::InvalidData, error))
}

fn not_regular(path: &Path) -> io::Error {
    io::Error::new(
        io::ErrorKind::InvalidInput,
        format!("{} is not a regular file: not read", path.display()),
    )
}

#[cfg(test)]
mod tests {
    use super::{read_text, read_text_up_to};
    use std::io::ErrorKind;

    fn scratch(name: &str) -> std::path::PathBuf {
        let dir = std::env::temp_dir().join(format!("fpp-disk-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).expect("scratch directory");
        dir
    }

    #[test]
    fn regular_files_are_read_through_links() {
        let dir = scratch("regular");
        std::fs::write(dir.join("a.fpp"), "constant a = 1\n").expect("write");
        assert_eq!(
            read_text(&dir.join("a.fpp")).expect("read"),
            "constant a = 1\n"
        );
        #[cfg(unix)]
        {
            std::os::unix::fs::symlink(dir.join("a.fpp"), dir.join("l.fpp")).expect("link");
            assert_eq!(
                read_text(&dir.join("l.fpp")).expect("read"),
                "constant a = 1\n"
            );
        }
        assert_eq!(
            read_text(&dir.join("none.fpp"))
                .expect_err("missing")
                .kind(),
            ErrorKind::NotFound
        );
    }

    #[test]
    fn a_file_over_the_limit_is_refused() {
        let dir = scratch("limit");
        std::fs::write(dir.join("a.fpp"), "0123456789").expect("write");
        assert!(read_text_up_to(&dir.join("a.fpp"), 10).is_ok());
        let error = read_text_up_to(&dir.join("a.fpp"), 9).expect_err("too large");
        assert!(
            error
                .to_string()
                .ends_with("is larger than 9 bytes: not read")
        );
    }

    /// A directory, an endless device and a FIFO without a writer are refused
    /// at once.
    #[cfg(unix)]
    #[test]
    fn special_files_are_refused_without_reading() {
        let dir = scratch("special");
        let fifo = dir.join("f.fpp");
        let made = std::process::Command::new("mkfifo").arg(&fifo).status();
        assert!(made.is_ok_and(|status| status.success()), "mkfifo");
        std::os::unix::fs::symlink("/dev/zero", dir.join("z.fpp")).expect("link");
        for path in [dir.clone(), "/dev/zero".into(), dir.join("z.fpp"), fifo] {
            let error = read_text(&path).expect_err("special file");
            assert_eq!(error.kind(), ErrorKind::InvalidInput, "{}", path.display());
        }
    }
}
