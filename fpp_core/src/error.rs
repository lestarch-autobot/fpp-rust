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

/// The payload of a panic at a place where the reference ends with an
/// uncaught exception after its analysis has succeeded (in a generator), so
/// that no diagnostic can carry it: the class and message of the exception.
/// The compiler tools print `Exception in thread "main" <exception>` for it
/// and exit with status 1, as the reference does.
#[derive(Debug)]
pub struct ReferenceCrash(pub String);

/// End with the uncaught exception `exception` of the reference. See
/// [`ReferenceCrash`].
pub fn reference_crash(exception: impl Into<String>) -> ! {
    std::panic::panic_any(ReferenceCrash(exception.into()))
}
