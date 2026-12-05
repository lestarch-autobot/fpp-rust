//! Reading F Prime XML as the reference tool does through `scala.xml`.

mod chars;
mod charsets;
mod declaration;
mod decode;
pub mod node;
pub mod reader;
mod scanner;

pub use node::{Elem, Node};
pub use reader::{ReadError, read};
