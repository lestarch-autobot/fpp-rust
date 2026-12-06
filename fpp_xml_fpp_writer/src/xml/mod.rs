//! Reading F Prime XML as the reference tool does through `scala.xml`.

mod chars;
mod charsets;
mod declaration;
mod decode;
mod entity;
mod entity_11;
mod iscii91;
mod iso2022cn;
mod java_io;
mod multibyte;
pub mod node;
mod ported;
pub mod reader;
mod readers;
mod stream;

pub use node::{Elem, Node};
pub use reader::{ReadError, read};
