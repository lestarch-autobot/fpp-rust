//! The topology layout generator behind `fpp-to-layout`.
//!
//! For every topology defined in the input files, the generator writes the
//! directory `<qualified name>Layout` with one text file per connection
//! graph. A file lists the connections of the graph, seven lines each: the
//! instance, the port and the port number of the source, the same for the
//! target, and a blank line.

mod layout;

pub use layout::{LayoutError, write_layouts};
