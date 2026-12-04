//! Writes an FPP annotation as C++ comment text (`AnnotationCppWriter.scala`).

use fpp_core::Annotated;

/// The annotation of a node as a newline-separated string; `None` without
/// annotation.
pub fn as_string_opt<T: Annotated>(node: &T) -> Option<String> {
    let mut lines = node.pre_annotation();
    lines.extend(node.post_annotation());
    if lines.is_empty() {
        None
    } else {
        Some(lines.join("\n"))
    }
}
