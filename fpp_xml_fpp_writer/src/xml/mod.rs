//! Reading F Prime XML as the reference tool does through `scala.xml`.

mod chars;
mod charsets;
mod declaration;
mod decode;
mod entity;
mod entity_11;
mod iscii91;
mod iso2022cn;
mod jis_auto_detect;
mod jvm_reader;
mod multibyte;
pub mod native_charset;
pub mod node;
#[cfg(any(test, feature = "probe"))]
#[path = "../../probe/probe.rs"]
pub mod probe;
pub mod reader;
mod readers;
mod stream;

pub use node::{Elem, Node};
pub use reader::{ReadError, read};
