use fpp_core::{Diagnostic, Level, Span};

/// An include error
#[derive(Debug)]
pub(crate) enum IncludeError {
    /// Include cycle, through the files in `paths`: each one includes the
    /// next, and the last is the first
    Cycle { loc: Span, paths: Vec<String> },
}

/// A file error
#[derive(Debug)]
pub(crate) enum FileError {
    /// Cannot open file
    CannotOpen { loc: Span, name: String },
    /// Cannot resolve path
    CannotResolvePath { loc: Span, name: String },
}

impl From<IncludeError> for Diagnostic {
    fn from(value: IncludeError) -> Diagnostic {
        match value {
            IncludeError::Cycle { loc, paths } => {
                let last = paths.len() - 1;
                paths.into_iter().enumerate().fold(
                    Diagnostic::new(loc, Level::Error, "include cycle:"),
                    |diag, (i, path)| match i == last {
                        true => diag.reference_line(format!("  {path}")).editor_note(path),
                        false => diag
                            .reference_line(format!("  {path} includes"))
                            .editor_note(format!("{path} includes")),
                    },
                )
            }
        }
    }
}

impl From<FileError> for Diagnostic {
    fn from(value: FileError) -> Diagnostic {
        match value {
            FileError::CannotOpen { loc, name } => {
                Diagnostic::new(loc, Level::Error, format!("cannot open file {name}"))
            }
            FileError::CannotResolvePath { loc, name } => {
                Diagnostic::new(loc, Level::Error, format!("cannot resolve path {name}"))
            }
        }
    }
}
