use std::fmt;
use std::fmt::{Display, Formatter};

/// A generic error to represent an API request that cannot be fulfilled.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct Error(pub(crate) String);

impl From<&str> for Error {
    fn from(value: &str) -> Self {
        Self(value.into())
    }
}

impl From<String> for Error {
    fn from(value: String) -> Self {
        Self(value)
    }
}

impl Display for Error {
    fn fmt(&self, f: &mut Formatter<'_>) -> fmt::Result {
        Display::fmt(&self.0, f)
    }
}

impl From<std::io::Error> for Error {
    fn from(value: std::io::Error) -> Self {
        Error(value.to_string())
    }
}

impl std::error::Error for Error {}

/// A place where the reference ends with an uncaught exception after its
/// analysis has succeeded (in a generator), so that no diagnostic carries
/// it: the class and message of the exception.
///
/// The functions of the analysis that find such a place return it as the
/// error of a `Result`. A compiler tool ends with it ([`ReferenceCrash::raise`]):
/// it prints `Exception in thread "main" <exception>` and exits with status
/// 1, as the reference does. A developer tool reports it as an error of the
/// model.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ReferenceCrash(pub String);

impl ReferenceCrash {
    /// End the compiler tool that calls this with the uncaught exception of
    /// the reference. For the generators of the compiler tools only, which
    /// write files up to the place where the reference ends: nothing that a
    /// developer tool calls may raise (`scripts/check-no-raise.py`).
    pub fn raise(self) -> ! {
        std::panic::panic_any(self)
    }
}

impl fmt::Display for ReferenceCrash {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}
